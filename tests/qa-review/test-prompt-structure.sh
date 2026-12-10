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
grep -qF -- 'assert で確定する検査か、判断が要る検査か' "$prompt" || { echo "FAIL: missing rule: assert で確定する検査か、判断が要る検査か" >&2; exit 1; }
grep -qF -- 'フレーキー' "$prompt" || { echo "FAIL: missing rule: フレーキー" >&2; exit 1; }
grep -qF -- '対処案にコードの変更を挙げない' "$prompt" || { echo "FAIL: missing rule: 対処案にコードの変更を挙げない" >&2; exit 1; }
grep -qF -- '調べたことと決まらない理由' "$prompt" || { echo "FAIL: missing rule: 調べたことと決まらない理由" >&2; exit 1; }
grep -qF -- '観察できる振る舞いの1文' "$prompt" || { echo "FAIL: missing rule: 観察できる振る舞いの1文" >&2; exit 1; }
grep -qF -- '別のデータで2回再現' "$prompt" || { echo "FAIL: missing rule: 別のデータで2回再現" >&2; exit 1; }
grep -qF -- 'ペルソナ' "$prompt" || { echo "FAIL: missing rule: ペルソナ" >&2; exit 1; }
grep -qF -- '昇格候補' "$prompt" || { echo "FAIL: missing rule: 昇格候補" >&2; exit 1; }
grep -qF -- '本質的な問い' "$cr" || { echo "FAIL: missing rule: 本質的な問い" >&2; exit 1; }
grep -qF -- '気づけて復旧できるか' "$cr" || { echo "FAIL: missing rule: 気づけて復旧できるか" >&2; exit 1; }
grep -qF -- '報告する前の自己点検' "$cr" || { echo "FAIL: missing rule: 報告する前の自己点検" >&2; exit 1; }
grep -qF -- '関数名・具体的な根拠' "$cr" || { echo "FAIL: missing rule: 関数名・具体的な根拠" >&2; exit 1; }
grep -qF -- 'skill-drift' "$cr" || { echo "FAIL: missing rule: skill-drift" >&2; exit 1; }
echo 'qa-review: PASS'
