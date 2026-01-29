# Glovo iOS Live Coding Interview – Task Checklist

**Duration:** 90 min · **Stack:** UIKit (not SwiftUI) · **Architecture:** MVVM

Use this as your working checklist. When you're done, the interviewer will verify each part.

---

## Part 1: Legacy App (Minutes 0–5)

You start with:

- **OrdersViewController** – ~150+ lines, networking in VC, no MVVM
- **Order** model – `id`, `customerName`, `status`, `priority`, `createdAt`
- App launches into Orders screen (legacy), which calls `https://api.glovoapp.com/orders` and shows errors until you refactor / mock

**Your job:** Understand the code, then refactor and extend it in the tasks below.

---

## Part 2: Core Tasks (Minutes 5–70)

### Task 1: Refactoring (40 min)

| Deliverable | Description | ✓ |
|-------------|-------------|---|
| **OrderServiceProtocol** | Protocol for fetching orders (e.g. `fetchOrders(completion:)`) | ☐ |
| **OrderService** | Concrete implementation using `URLSession` (or mock URL) | ☐ |
| **OrderViewModel** | Holds state: orders, filtered orders, loading, error; uses service via DI | ☐ |
| **@Published / binding** | ViewModel exposes loading, error, and order list for the view | ☐ |
| **Dependency injection** | ViewController (or coordinator) receives ViewModel and/or Service, not created inside | ☐ |
| **Loading state** | Indicator reflects ViewModel’s loading state | ☐ |
| **Error handling** | Errors surface from ViewModel to View (e.g. alert) | ☐ |
| **Testability** | ViewModel and Service are testable without real network | ☐ |

### Task 2: Testing (20 min)

| Deliverable | Description | ✓ |
|-------------|-------------|---|
| **MockOrderService** | Mock implementation of `OrderServiceProtocol` with configurable result | ☐ |
| **OrderViewModelTests** | Unit tests for `OrderViewModel` using `MockOrderService` | ☐ |
| **Success scenario** | Test: fetch succeeds → orders updated, loading off | ☐ |
| **Failure scenario** | Test: fetch fails → error state / message, loading off | ☐ |
| **Search/filter test** | Test: filtering by search text updates displayed orders correctly | ☐ |

Example structure:

```swift
class OrderViewModelTests: XCTestCase {
    var viewModel: OrderViewModel!
    var mockService: MockOrderService!

    override func setUp() {
        mockService = MockOrderService()
        viewModel = OrderViewModel(service: mockService)
    }

    func testFetchOrdersSuccess() { /* Given/When/Then */ }
    func testFetchOrdersFailure() { /* ... */ }
    func testSearchFiltering() { /* ... */ }
}
```

### Task 3: Algorithm (10 min)

| Deliverable | Description | ✓ |
|-------------|-------------|---|
| **sortOrders(_:)** | Implement `sortOrders(_ orders: [Order]) -> [Order]` in `OrderSorting.swift` | ☐ |
| **Sort rules** | 1) Priority 1 first; 2) Same priority → `createdAt` descending (newest first) | ☐ |
| **Discussion** | Time O(n log n), space O(n) if not in-place; edge cases: empty, single, all same priority | ☐ |

Stub lives in: `Glovo/Utilities/OrderSorting.swift`.

---

## Part 3: Architecture Discussion (Minutes 70–85)

Be ready to talk about:

- **Why MVVM** – testability, separation of concerns, binding
- **DI in a larger app** – container, Resolver, or protocol-based DI
- **Reusability** – reusable data source, generic network layer, shared UI/utilities
- **Scaling** – modules (SPM), feature flags, CI/CD, ownership
- **UIKit** – Storyboard vs programmatic, ViewModel class vs struct, Auto Layout / compression resistance

---

## Part 4: Verification (Interviewer Use)

After the candidate says they're done, check:

1. **Task 1**
   - [ ] `OrderServiceProtocol` and `OrderService` exist; networking is out of the ViewController
   - [ ] `OrderViewModel` has loading/error/orders (or equivalent), injectable service
   - [ ] ViewController uses ViewModel via DI and updates UI from ViewModel state
   - [ ] Loading and error are reflected in the UI

2. **Task 2**
   - [ ] `MockOrderService` implements the protocol and allows setting success/failure
   - [ ] At least: one success test, one failure test, one search/filter test for the ViewModel
   - [ ] Tests run with ⌘U and pass

3. **Task 3**
   - [ ] `sortOrders(_:)` is implemented (no `fatalError` in normal path)
   - [ ] Priority 1 first; within same priority, newest `createdAt` first
   - [ ] Handles empty array, single element, all same priority without crashing

4. **Code quality**
   - [ ] No networking or business logic left in the ViewController beyond binding to ViewModel
   - [ ] No hardcoded production secrets; structure is clear and consistent with MVVM

---

## Suggested Project Structure (Post-Refactor)

```
Glovo/
├── Models/
│   └── Order.swift
├── Services/
│   ├── OrderServiceProtocol.swift
│   └── OrderService.swift
├── ViewModels/
│   └── OrderViewModel.swift
├── Views/
│   ├── Controllers/
│   │   └── OrdersViewController.swift
│   └── Cells/                    (optional)
├── Utilities/
│   └── OrderSorting.swift
├── AppDelegate.swift
├── SceneDelegate.swift
└── ...
GlovoTests/
├── Mocks/
│   └── MockOrderService.swift
└── OrderViewModelTests.swift
```

Good luck.
