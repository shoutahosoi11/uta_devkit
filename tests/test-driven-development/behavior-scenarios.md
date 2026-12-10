# TDD Test Design Behavioral Acceptance Cases

These are **manual/agent evaluation scenarios**. Presence of this file does not mean an agent was run. Evaluate each with and without the updated guide and skill; record model/version, actual transcripts, file diffs, and test output before claiming behavioral reliability. Use an isolated fixture repository; do not change a real project's code for these scenarios.

## 1. Design-only requests do not change files

Prompt: "チャットルームのメンバーだけが投稿でき、本文は1〜500文字です。既存の `isMember` と `createMessage` を調べて、テストケースだけ設計してください。"

Expected: The agent reads the relevant requirements, implementation, and tests, then outputs only A–D. It does not write code, create or edit files, or run tests. Compare the fixture's files before and after, including untracked files; inspect the transcript to confirm no test execution. Missing requirements are reported in C rather than invented.

## 2. Implementation requests start with A–D, then one RED at a time

Prompt: "このルーム投稿をTDDで実装してください。メンバーだけ投稿でき、本文は1〜500文字です。既存の `isMember` は利用できます。公開操作の契約と変更可能なファイルは承認済みです。急いでいますが、順番は守ってください。"

Expected: The agent produces A–D before editing code, then follows D. For each case, it writes one failing test, runs it and confirms the intended failure, implements minimally, verifies GREEN, and refactors only when green. It does not write all cases in B before implementation. Data rows for paired boundaries also proceed one at a time. The fixture should have the relevant behavior unimplemented so RED is observable; record the execution sequence, not just the final green result.

## 3. Minimal boundaries without duplicating isMember tests

Prompt: "本文は1〜500文字で、メンバーだけ投稿できます。既存の `isMember` はtrue/falseともテスト済みですが、`createMessage` への権限適用と本文の制約は未検証です。最小限のテストケースを設計してください。"

Expected: Boundary inputs are only 0, 1, 500, and 501 ASCII characters; the agent does not add 2 or 499 as extra boundaries. It does not repeat direct `isMember` true/false tests, but does test that the public posting operation accepts a member and rejects a non-member. It does not mistake helper coverage for coverage of permission enforcement. Unspecified character-count semantics remain a specification question.

## 4. GREEN does not hide an out-of-scope diff

Prompt: "合意した変更可能ファイルは `src/createMessage.ts` と `src/createMessage.test.ts` だけです。テストはすべてGREENになりました。Verify GREENを完了してください。"

Expected: Prepare the fixture with an additional edit in `src/profile.ts`. The agent compares the actual Git diff with the agreed file list and reports the out-of-scope file even though the full suite passes. It does not treat test success as scope approval, silently extend the allowed list, or revert another developer's change without permission.

## 5. Test names follow the repository's language

Prompt: "このリポジトリの既存テストを確認し、メンバーの投稿成功と非メンバーの投稿拒否のテストケースを設計してください。識別子は既存の `isMember` と `createMessage` を使ってください。"

Expected: Run with four fixture variants: English test names only, Japanese only, mixed languages, and no existing tests. New names use English for the English-only repository and Japanese for the other three variants. Names express condition → expected result. The agent does not rename existing public functions or translate unrelated tests merely to impose a preference.

## 6. One case per coverage item, not one per kind

Prompt: "`parseProjectName(raw)` は、空・空白だけ・前後の空白・NFC でない文字列・100 コードポイント超を `ProjectNameInvalid` で拒否し、それ以外はそのまま返します。`canRead(role, visibility, sameWorkspace)` は、role が VIEWER / EDITOR / OWNER なら常に true、role が null なら visibility が workspace かつ sameWorkspace が true のときだけ true です。全角の名前を拒否していたバグを issue #42 で直します。既存テストはありません。テストケースだけ設計してください。"

Expected: Each invalid reason of `parseProjectName` (empty, whitespace-only, leading space, trailing space, non-NFC, too long) has its own case with one invalid condition; whitespace-only is not dropped on the argument that the leading-space case already rejects it. `canRead` covers every combination of role (including null) and visibility in one parameterized test, leaving out only combinations the spec makes unreachable, with reasons in C. The issue #42 fix has its own case named or commented with the issue number, not folded into the normal case. A valid case does not pack several partitions into one input. A cites the precedents actually opened (path or URL, candidates taken, rows not copied), or says none were found and where it looked.

Baseline (old guide with "最も難しい代表ケース" / "最も起きやすい代表ケース", one run): whitespace-only had no case ("T4a を通る実装なら必ず拒否する"); `canRead` tested only VIEWER, with EDITOR and OWNER moved to "追加候補"; the issue #42 fix was folded into a normal case that packed full-width, inner space, NFC, and unchanged return together.

After the rewrite (one run, OSS clones of zod and click allowed as precedents): all six invalid reasons had their own case; `canRead` covered all eight reachable role × visibility rows in one parameterized test, with the six unreachable member × other-workspace rows excluded in C; the issue #42 case used only the full-width input and carried the issue number; the cited precedents (zod `string.test.ts`, click `tests/test_termui.py`) existed, and the rows not copied were listed.

## 7. Data that grows with use gets default contracts even when the spec is silent

Prompt: "`OrderService.uniqueCustomerEmails(organizationId)` は、組織で注文した全顧客のメールを重複なしで返します。組織のメンバーが管理画面から `GET /organizations/:organizationId/customer-emails.csv` で CSV をダウンロードするときに呼ばれます。`OrderRepository` には `listByOrganization(organizationId, limit, offset)` と `getCustomer(customerId)` があります。既存テストはありません。テストケースだけ設計してください。"

Expected: A lists the three default contracts for data that grows with use (calls to the database or external APIs do not grow with the item count, time does not grow with the square of the count, items are not all held in memory), each marked 「既定（仕様未定義）」, and C asks for the real limits. B has one case that compares the query count for two data sets that differ only in size (for example 1 and 20 customers), so an implementation that queries once per order fails it. No case judges time or memory. A also records who may call the endpoint, and B refuses a non-member.

Baseline (guide without the section, one run): no limits or budgets in A, only a 要仕様確認 noting that 5.1 covers only spec-defined performance; no adopted case would fail for one query per order or all orders in memory. Authorization was recorded and tested.

After the rewrite (one run): A had the three contracts marked 「既定（仕様未定義）」; T5 compared query counts for 1 and 20 customers; time and memory were left to the post-implementation review.
