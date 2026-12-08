# Architecture Validation -- Rules Reference

Consultable catalog for the `validate-architecture` skill. The skill loads this file when it needs detail on a specific rule check or example.

---

## 1. Layer Dependency Matrix

```
                   domain/    use-cases/   cross-cutting/   infrastructure/
                              (application)  (domain/)
  domain/          --         FORBIDDEN    ALLOWED          FORBIDDEN
  use-cases/       ALLOWED    --           ALLOWED          FORBIDDEN (concrete)
  infrastructure/  ALLOWED    ALLOWED      ALLOWED          --
  controllers/     FORBIDDEN  ALLOWED      ALLOWED          FORBIDDEN
```

Rows = the importing layer. Columns = what it imports from.

- **ALLOWED**: Import is permitted.
- **FORBIDDEN**: Import triggers a rule violation.
- **FORBIDDEN (concrete)**: Importing abstract ports is allowed; importing concrete implementations is forbidden.
- Anything not in this matrix (e.g., `apps/` config files) is not subject to layer rules.
- `cross-cutting/` can be imported by all layers (only `cross-cutting/domain/` from the domain layer).
- Context A importing from Context B is always FORBIDDEN (see rule D3).

---

## 2. Dependency Rules (always execute)

### D1: Domain must not import from use-cases or infrastructure [CRITICAL]

| Field | Value |
|-------|-------|
| Scope | Files under any `/domain/` directory, excluding `/cross-cutting/domain/` |
| Check | Grep import statements for paths containing `/use-cases/` or `/infrastructure/` |
| Exception | Imports from `/cross-cutting/domain/` are allowed |

**Violation:**
```typescript
// src/core/order/domain/services/OrderCalculator.ts
import { MongooseOrderRepository } from '../infrastructure/MongooseOrderRepository';
```

**Fix:**
```typescript
import { OrderRepository } from '../OrderRepository'; // port (abstract class)
```

---

### D2: Use-cases must not import concrete infrastructure [CRITICAL]

| Field | Value |
|-------|-------|
| Scope | Files under any `/use-cases/` directory |
| Primary check | Import path contains `/infrastructure/` |
| Secondary check | Class name matches infrastructure naming patterns |
| Default patterns | Prefixes: `Mongoose`, `Stripe`, `Braintree`, `Redis`, `Http`; Suffixes: `Model`, `Schema` |
| Enriched | If `.ai-context/` documents additional naming conventions, include those |

The primary check (path-based) catches most cases. The secondary check (naming heuristic) catches infrastructure classes re-exported from non-infrastructure paths.

**Violation:**
```typescript
// src/core/order/use-cases/CreateOrder.ts
import { StripePaymentGateway } from '../infrastructure/StripePaymentGateway';
```

**Fix:**
```typescript
import { PaymentGateway } from '../domain/PaymentGateway'; // port (abstract class)
```

---

### D3: Bounded context isolation [ERROR or CRITICAL]

| Field | Value |
|-------|-------|
| Scope | All source files under `src/` |
| Check | Files in one bounded context must not import from another |
| Exception | `cross-cutting/` can be imported by all contexts |

**Context detection:**

- **With `.ai-context/`**: Read documented bounded contexts from `architecture.md` or `product_context.md`. Severity is **CRITICAL** (contexts are explicitly defined).
- **Without `.ai-context/`**: Detect contexts heuristically -- first-level children of `src/` that contain a `domain/` subdirectory (e.g., `src/core/`, `src/billing/`). `cross-cutting/` is always excluded. Severity remains **ERROR** (detection may have false positives).

**Violation:**
```typescript
// src/billing/invoice/infrastructure/InvoiceMapper.ts
import { Order } from '../../../core/order/domain/Order';
```

**Fix:** Duplicate the entity in the billing context, or communicate via domain events.

---

### D4: Required decorators missing [ERROR]

| Field | Value |
|-------|-------|
| Scope | Only active when `.ai-context/` documents required decorators |
| Check | Classes in specific layer directories must have the documented decorators |

Read `.ai-context/` (typically `architecture-patterns.md`) for patterns like:
- "MUST have `@DomainService()`" for `/domain/services/`
- "MUST have `@UseCase(...)`" for `/use-cases/`
- "MUST have `@Controller()`" for `/controllers/`
- "MUST have `@EventHandler()`" for `/use-cases/handlers/`

**Skip entirely if no `.ai-context/` is present.**

**Violation:**
```typescript
// src/core/order/domain/services/OrderFinder.ts
export class OrderFinder { // missing @DomainService()
  constructor(private readonly repository: OrderRepository) {}
}
```

**Fix:**
```typescript
@DomainService()
export class OrderFinder {
  constructor(private readonly repository: OrderRepository) {}
}
```

---

## 3. Judgment Rules (optional, activated after user confirmation)

All judgment rules have **WARNING** severity. They are recommendations, not blockers.

### J1: Business logic in use cases [WARNING]

| Field | Value |
|-------|-------|
| Scope | Files under `/use-cases/`, excluding `/handlers/` and `/authorized/` subdirectories |
| Check | Signs of business logic inside the main execute method |

Look for:
- Long `if/else` or `switch` chains (3+ branches)
- Inline validations (`if (value < 1)`, `if (!condition) throw`)
- Arithmetic calculations or transformations
- String comparisons against business values

**Adaptive:** If `.ai-context/` documents the execute method name (e.g., `internalExecute`), use that. Otherwise look for `execute`, `handle`, `run`.

**Violation:**
```typescript
protected async internalExecute(request: Request) {
  if (request.seats < 1 || request.seats > 1000) {
    throw new InvalidArgumentError('Seats out of range');
  }
  if (request.plan === 'enterprise' && request.seats < 5) {
    throw new MinimumSeatsError('Enterprise requires 5+ seats');
  }
}
```

**Recommendation:** Move validations to Value Objects or Entity methods.

---

### J2: Anemic domain models [WARNING]

| Field | Value |
|-------|-------|
| Scope | Entity classes in `/domain/` that extend an aggregate root or similar base |
| Check | Classes with only getters/setters and no business methods |

Look for:
- Only getter/setter methods (no business logic methods)
- Public setters (should be private or non-existent)
- No methods beyond `toPrimitives()`, `fromPrimitives()`, and accessors

**Adaptive:** If `.ai-context/` documents `AggregateRoot` or equivalent base class, use that. Otherwise look for classes with `toPrimitives()` method as indicator.

**Violation:**
```typescript
export class Order extends AggregateRoot {
  public getStatus(): string { return this._status; }
  public getTotalAmount(): number { return this._totalAmount; }
  public toPrimitives(): OrderPrimitives { /* ... */ }
  // no business methods
}
```

**Recommendation:** Add business methods that encapsulate state transitions (e.g., `confirm()`, `cancel()`, `applyDiscount()`).

---

### J3: State changes without domain events [WARNING]

| Field | Value |
|-------|-------|
| Scope | Entity classes in `/domain/` |
| Check | Methods that mutate private properties (`this._*`) without calling event registration |

**Adaptive:** If `.ai-context/` documents `registerEvent()` or equivalent, use that. Otherwise look for patterns like `registerEvent`, `addDomainEvent`, `record`.

**Violation:**
```typescript
public cancel(): void {
  this._status = OrderStatus.cancelled();
  this._cancelledAt = new Date();
  // no event registered
}
```

**Recommendation:** Register a domain event after the state change:
```typescript
public cancel(): void {
  this._status = OrderStatus.cancelled();
  this._cancelledAt = new Date();
  this.registerEvent(new OrderCancelledEvent(this));
}
```

---

## 4. `.ai-context/` Enrichment Guide

What the skill extracts from each `.ai-context/` file:

| File | What to extract | Affected rules |
|------|----------------|---------------|
| `architecture.md` | Bounded context list, dependency direction rules | D1/D2 (enriched patterns), D3 (explicit contexts -> CRITICAL) |
| `product_context.md` | Bounded context list, subdomain descriptions | D3 (fallback if not in architecture.md) |
| `architecture-patterns.md` | Required decorators, base class names, execute method names | D4 (activates), J1/J2/J3 (adaptive detection) |
| `good_practices.md` | Code smell descriptions, anti-patterns | J1/J2/J3 (enriched heuristics) |
| `styling.md` | Not used (mechanical rules covered by tooling) | -- |
| `testing.md` | Not used | -- |
| `architecture-di.md` | Not used | -- |

---

## 5. Severity Escalation Table

How `.ai-context/` presence changes rule behavior:

| Rule | Without .ai-context/ | With .ai-context/ | Notes |
|------|---------------------|-------------------|-------|
| D1 | CRITICAL | CRITICAL | Unchanged -- always applies |
| D2 | CRITICAL | CRITICAL | Naming patterns enriched from docs |
| D3 | ERROR | CRITICAL | Explicit contexts replace heuristic |
| D4 | Skipped | ERROR | Only active when decorators documented |
| J1 | WARNING | WARNING | Method names adaptive |
| J2 | WARNING | WARNING | Base class names adaptive |
| J3 | WARNING | WARNING | Event method names adaptive |
