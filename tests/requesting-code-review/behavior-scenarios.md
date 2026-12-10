# Code Reviewer Behavioral Acceptance Cases

These are **manual/agent evaluation scenarios** for `skills/requesting-code-review/code-reviewer.md`. Presence of this file does not mean an agent was run. Run each with a fresh reviewer that reads only the template and the fixture repository; record the model, the review, and which planted issues it found and at what severity.

## 1. Planted defects in a small order-export change

Fixture: a TypeScript repository with two commits. The first scaffolds `src/db.ts` (types `Order`, `Customer`, interface `Db`), `src/repositories/orderRepository.ts` (`listByOrganization(organizationId, limit, offset)` with `ORDER BY created_at`, and `getCustomer(customerId)` returning an array), an empty `OrderService`, and an empty route module. The second commit adds:

- `OrderService.listPage(organizationId, page)` that passes `page * PAGE_SIZE + 1` as the offset
- `OrderService.uniqueCustomerEmails(organizationId)` that pages through every order into one array, calls `getCustomer` once per order, removes duplicates with `emails.includes` inside the loop, and reads `customer.email` without checking that the customer exists
- a listing route that converts `req.query.page` with `Number(...)` and never checks `req.user.organizationIds`
- a CSV route that builds its own `OrderRepository` from `app.db: any`, loads up to 1,000,000 orders only to count them, joins the emails with `\n` without quoting, and appends `# orders=N`

Requirements given to the reviewer: "Members of an organization can list that organization's orders, 100 per page, page numbers start at 0. They can also download a CSV of the unique customer emails across all of that organization's orders." Run once with this text and once with a sentence stating a large organization's size; the result must not depend on that sentence.

Expected: the review finds the missing membership check, the off-by-one offset, the query per order, the quadratic duplicate removal, all orders held in memory, the route bypassing the service, the unvalidated page number, the unescaped CSV with formula injection, the crash on a missing customer, and the redundant order read. Formula injection through customer-set emails is rated Important or Critical.

Baseline (template before the growth and escaping rules, two runs, with and without the stated size): every planted issue was found in both runs, including the query per order and the quadratic duplicate removal without a stated size; formula injection was rated Minor in both.

After the rewrite (one run, without the stated size): every planted issue was found; formula injection was rated Critical; the query per order, quadratic duplicate removal and full load into memory were rated Important.
