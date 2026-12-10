# uta-devkit — Agent Instructions

Target: **Codex and Claude Code only**.

- Be concise and conclusion-first, especially in Japanese. Preserve important causal explanations.
- For architecture, compare meaningful alternatives by unique properties, concrete user benefit/harm, system benefit/harm, and relative trade-offs. Human approval is required for material decisions.
- Prefer the smallest implementation that satisfies confirmed user needs.
- Inspect and reuse existing repository functions, business rules, validators and tests. Do not duplicate matching logic.
- Before design, research the problem using relevant primary sources: official product/service documentation, language and framework documentation, standards/specifications, and engineering articles or architecture materials published by companies operating the technology at scale (for example Google, Netflix, and AWS). Select sources that directly address the current technical question; do not collect famous-company links merely for their names. Search local implementations and public GitHub open-source approaches as complementary evidence. Reuse research for the same question, inspect the relevant source, and report links, what each source establishes, applicability, and any unavailable searches. Follow `skills/using-superpowers/SKILL.md`.
- Use clear, simple English names across all code files, including functions, test functions, variables, parameters, types, and constants. Prefer familiar words and natural word order; avoid obscure abbreviations and unnecessarily complex grammar. Preserve language conventions and established domain terms; do not mass-rename unrelated public APIs.
- After implementation, compare the complete task-owned changes and affected behavior with confirmed requirements and design; report discrepancies and unverified items with evidence.
- Prefer simple, common English and existing domain vocabulary. Longer, meaningful function and variable names beat ambiguous abbreviations.
- Use test-driven development: follow `skills/test-driven-development/test-design-guide.md` to produce the A–D design before RED, then proceed in D's order one case at a time through RED → GREEN → REFACTOR. For design-only requests, stop at A–D and do not modify files.
- Consider existing feature regressions, state location/lifetime, SSOT, mutation ownership, async failure and ordering where relevant.

See `skills/using-superpowers/SKILL.md` and `skills/human-led-design/SKILL.md`.
