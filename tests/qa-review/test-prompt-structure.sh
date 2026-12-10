#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
prompt="$root/prompts/qa-review.md"
sources="$root/docs/qa-review-sources.md"

for required_rule in '有効な区分ごとに1件' '無効な区分ごとに1件' '全組み合わせ' 'issue 番号' '先例の出典' 'ミューテーション' '守る仕様' '呼び出し回数が件数に比例しない' '件数の2乗' 'CSV・表計算のセル'; do
  grep -qF -- "$required_rule" "$prompt" || { echo "FAIL: prompt lacks rule: $required_rule" >&2; exit 1; }
done

for obsolete_rule in '条件が最も多い代表例を優先' '現実に起きやすい失敗を優先' '残りは組み合わせ削減を使う'; do
  if grep -qF -- "$obsolete_rule" "$prompt"; then echo "FAIL: prompt keeps obsolete rule: $obsolete_rule" >&2; exit 1; fi
done

if grep -qF -- '代表的な正常系・異常系・境界ケース' "$sources"; then echo "FAIL: sources doc keeps obsolete rule" >&2; exit 1; fi

grep -qF -- '新しいエラー応答は既存の応答と同じ形式か' "$prompt" || { echo "FAIL: qa-review lacks API error-format rule" >&2; exit 1; }
cr="$root/skills/requesting-code-review/code-reviewer.md"
grep -qF -- '注入済みの依存（時計・設定・リポジトリ）を迂回' "$cr" || { echo "FAIL: code-reviewer lacks injected-dependency rule" >&2; exit 1; }
grep -qF -- '強みとして書く前に' "$cr" || { echo "FAIL: code-reviewer lacks strengths-verification rule" >&2; exit 1; }
grep -qF -- '既存のエラー型（ValidationError・NotFoundError など）' "$cr" || { echo "FAIL: code-reviewer lacks error-type rule" >&2; exit 1; }
grep -qF -- '既存の列挙型に値を足すと' "$prompt" || { echo "FAIL: qa-review lacks enum-compatibility rule" >&2; exit 1; }
grep -qF -- 'パラメータ名は既存の命名規則' "$prompt" || { echo "FAIL: qa-review lacks parameter-naming rule" >&2; exit 1; }
grep -qF -- 'ドレイン待ち' "$prompt" || { echo "FAIL: qa-review lacks backpressure rule" >&2; exit 1; }
grep -qF -- 'ループ内で毎回同じ値を作っていないか' "$prompt" || { echo "FAIL: qa-review lacks loop-allocation rule" >&2; exit 1; }
echo 'qa-review: PASS'
