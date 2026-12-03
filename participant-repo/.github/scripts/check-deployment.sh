#!/usr/bin/env bash
set -euo pipefail

main_sha="$(gh api "repos/$GITHUB_REPOSITORY/git/ref/heads/main" --jq .object.sha)"
if [ "$GITHUB_SHA" != "$main_sha" ]; then
  echo "最新の main から実行してください。" >&2
  exit 1
fi

if [ ! -f example/Pages/Welcome.cshtml ]; then
  echo "演習用画面が見つかりません。セキュリティ確認を見直してください。" >&2
  exit 1
fi
if grep -Fq 'Html.Raw(Model.Name)' example/Pages/Welcome.cshtml; then
  echo "演習用の欠陥を修正してからデプロイしてください。" >&2
  exit 1
fi

runs="$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/codeql.yml/runs?branch=main&head_sha=$GITHUB_SHA&per_page=100")"
run="$(jq -ce --arg sha "$GITHUB_SHA" '
  [.workflow_runs[] | select(.head_branch == "main" and .head_sha == $sha
    and (.event == "push" or .event == "workflow_dispatch"))] | first
  | select(.status == "completed" and .conclusion == "success" and .run_started_at != null)
' <<< "$runs")" || {
  echo "この main のコミットで CodeQL の最新実行が成功していません。" >&2
  exit 1
}
started_at="$(jq -er '.run_started_at' <<< "$run")"

analyses="$(gh api --paginate --slurp "repos/$GITHUB_REPOSITORY/code-scanning/analyses?ref=refs%2Fheads%2Fmain&tool_name=CodeQL&per_page=100")"
jq -e --arg sha "$GITHUB_SHA" --arg started "$started_at" '
  [ .[][] | select(.ref == "refs/heads/main" and .commit_sha == $sha
    and .analysis_key == ".github/workflows/codeql.yml:analyze"
    and .tool.name == "CodeQL" and (.error // "") == ""
    and .created_at != null and .created_at >= $started) ] | length > 0
' <<< "$analyses" >/dev/null || {
  echo "この main のコミットの CodeQL 解析結果がまだ処理されていません。" >&2
  exit 1
}

alerts="$(gh api --paginate --slurp "repos/$GITHUB_REPOSITORY/code-scanning/alerts?state=open&ref=refs%2Fheads%2Fmain&per_page=100")"
if ! jq -e '[.[][]] | length == 0' <<< "$alerts" >/dev/null; then
  echo "main に未解決の code scanning アラートがあります。" >&2
  exit 1
fi
