#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
for file in skills/human-led-design/SKILL.md skills/human-led-design/constitution.md skills/human-led-design/templates/ADR.md skills/human-led-design/examples/search-state.md skills/human-led-design/examples/state-ssot.md skills/codebase-understanding/SKILL.md; do
  test -s "$root/$file"
done
grep -q 'REQUIRED SUB-SKILL: Use superpowers:human-led-design' "$root/skills/brainstorming/SKILL.md"
grep -q '## Response Style (All Replies)' "$root/skills/using-superpowers/SKILL.md"
grep -q 'SSOT' "$root/skills/human-led-design/SKILL.md"
grep -q '## 5. Decision Communication (example-first, concise)' "$root/skills/human-led-design/SKILL.md"
grep -q '具体例' "$root/skills/human-led-design/SKILL.md"
grep -q '## Readable Naming and Reuse' "$root/skills/test-driven-development/SKILL.md"
grep -q '## Naming and Existing-Logic Reuse' "$root/skills/writing-plans/SKILL.md"
grep -q 'Reuse a compatible existing implementation' "$root/skills/subagent-driven-development/implementer-prompt.md"
grep -q 'Human-owned decisions take precedence' "$root/skills/executing-plans/SKILL.md"
grep -q 'Human-owned decisions take precedence' "$root/skills/subagent-driven-development/SKILL.md"
grep -q '金額は整数の最小単位で持ち' "$root/skills/human-led-design/SKILL.md"
grep -q '外部呼び出しには冪等キーと上限' "$root/skills/human-led-design/SKILL.md"
grep -q '監査ログを設計に含める' "$root/skills/human-led-design/SKILL.md"
grep -q '専用のクライアント' "$root/skills/human-led-design/SKILL.md"
grep -q '数値が無い場合は要仕様確認' "$root/skills/human-led-design/SKILL.md"
grep -qF -- 'Mermaid の概念図' "$root/skills/human-led-design/SKILL.md" || { echo "FAIL: missing rule: Mermaid の概念図" >&2; exit 1; }
echo PASS
