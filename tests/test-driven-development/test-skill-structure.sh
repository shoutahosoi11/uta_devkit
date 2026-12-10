#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
for file in skills/test-driven-development/test-design-guide.md skills/test-driven-development/SKILL.md skills/test-driven-development/writing-good-tests.md; do
  test -s "$root/$file"
done

guide="$root/skills/test-driven-development/test-design-guide.md"
skill="$root/skills/test-driven-development/SKILL.md"

if grep -Fq 'あなたはTDDのテスト設計者です' "$guide"; then
  printf '%s\n' 'FAIL: guide still contains the chat-only opening' >&2
  exit 1
fi

for heading in '## モード' '## チャットに貼る場合' '### 5.1 候補の洗い出し' '### 5.2 先例の探し方' '### 5.3 確かめる項目ごとのケース' '## 8. 出力例'; do
  grep -Fxq "$heading" "$guide" || {
    printf 'FAIL: missing guide heading: %s\n' "$heading" >&2
    exit 1
  }
done
grep -Fq '[writing-good-tests.md](writing-good-tests.md)' "$guide"

for required_rule in '有効な区分ごとに1件' '無効な区分ごとに1件' '全組み合わせ' 'issue 番号' 'ミューテーション' '先例の出典' '#### 件数が増える入力' '呼び出し回数が件数に比例しない' '既定（仕様未定義）'; do
  grep -Fq "$required_rule" "$guide" || {
    printf 'FAIL: guide lacks rule: %s\n' "$required_rule" >&2
    exit 1
  }
done
for obsolete_rule in '最も難しい代表ケース' '最も起きやすい代表ケース'; do
  if grep -Fq "$obsolete_rule" "$guide"; then
    printf 'FAIL: obsolete guide rule: %s\n' "$obsolete_rule" >&2
    exit 1
  fi
done

awk '
  /^```/ { in_code = !in_code; next }
  !in_code && /^## / { in_chat_section = ($0 == "## チャットに貼る場合") }
  index($0, "〈ここに実装したい内容を書く〉") {
    found++
    if (!in_chat_section || !in_code) invalid = 1
  }
  END { exit !(found > 0 && !invalid && !in_code) }
' "$guide" || {
  printf '%s\n' 'FAIL: the target placeholder must appear only in the chat template code block' >&2
  exit 1
}

grep -Fq '[test-design-guide.md](test-design-guide.md)' "$skill"
grep -Fq '**Two modes**' "$skill"
grep -Fq '**Scope check:**' "$skill"
grep -Fq 'Every public contract listed in the design' "$skill"
for old_rule in '今回はテスト設計のみを行う' 'Every new function/method has a test' 'representative normal/error/boundary cases' 'Representative error and boundary cases'; do
  if grep -Fq "$old_rule" "$skill"; then
    printf 'FAIL: obsolete skill rule: %s\n' "$old_rule" >&2
    exit 1
  fi
done
grep -Fq 'test-design-guide.md' "$root/AGENTS.md"
grep -q 'E2E は利用者の主要な経路の 1〜数件に限り' "$root/skills/test-driven-development/test-design-guide.md"
grep -q 'Test isolation' "$root/skills/test-driven-development/SKILL.md"
grep -qF -- 'モックの呼び出し確認だけ' "$root/skills/test-driven-development/test-design-guide.md" || { echo "FAIL: missing rule: モックの呼び出し確認だけ" >&2; exit 1; }
grep -qF -- 'SQLを文字列にして部分一致' "$root/skills/test-driven-development/test-design-guide.md" || { echo "FAIL: missing rule: SQLを文字列にして部分一致" >&2; exit 1; }
grep -qF -- 'handlerを関数として直接呼び' "$root/skills/test-driven-development/test-design-guide.md" || { echo "FAIL: missing rule: handlerを関数として直接呼び" >&2; exit 1; }
grep -qF -- '期待値が一つに決まる' "$root/skills/test-driven-development/test-design-guide.md" || { echo "FAIL: missing rule: 期待値が一つに決まる" >&2; exit 1; }
grep -qF -- '各テストが自分のデータを作る' "$root/skills/test-driven-development/test-design-guide.md" || { echo "FAIL: missing rule: 各テストが自分のデータを作る" >&2; exit 1; }
echo PASS
