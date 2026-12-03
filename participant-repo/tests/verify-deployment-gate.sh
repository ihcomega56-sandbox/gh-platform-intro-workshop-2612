#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp/bin/gh" "$tmp/work/example/Pages/Welcome.cshtml" "$tmp/output"; rmdir "$tmp/bin" "$tmp/work/example/Pages" "$tmp/work/example" "$tmp/work" "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/work/example/Pages"

cat > "$tmp/bin/gh" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "$*" in
  *git/ref/heads/main*)
    if [ "$TEST_CASE" = stale_main ]; then echo other; else echo abc123; fi
    ;;
  *actions/workflows/codeql.yml/runs*)
    jq -nc --arg scenario "$TEST_CASE" '
      {workflow_runs: ([{
        head_branch: (if $scenario == "other_branch" then "feature" else "main" end),
        head_sha: "abc123",
        event: (if $scenario == "pull_request" then "pull_request" else "push" end),
        status: (if $scenario == "pending" then "in_progress" else "completed" end),
        conclusion: (if $scenario == "failed_run" then "failure" else "success" end),
        run_started_at: "2026-01-02T00:00:00Z"
      }] + (if $scenario == "failed_run" then [{
        head_branch: "main", head_sha: "abc123", event: "push",
        status: "completed", conclusion: "success", run_started_at: "2026-01-01T00:00:00Z"
      }] else [] end))}'
    ;;
  *code-scanning/analyses*)
    if [ "$TEST_CASE" = api_failure ]; then exit 1; fi
    jq -nc --arg scenario "$TEST_CASE" '
      [[{
        ref: (if $scenario == "other_analysis_branch" then "refs/heads/feature" else "refs/heads/main" end),
        commit_sha: (if $scenario == "other_analysis_sha" then "other" else "abc123" end),
        analysis_key: (if $scenario == "other_workflow" then ".github/workflows/other.yml:analyze" else ".github/workflows/codeql.yml:analyze" end),
        tool: {name: "CodeQL"}, error: (if $scenario == "analysis_error" then "analysis failed" else "" end),
        created_at: (if $scenario == "stale_analysis" then "2026-01-01T00:00:00Z" else "2026-01-02T00:01:00Z" end)
      }]]'
    ;;
  *code-scanning/alerts*)
    if [ "$TEST_CASE" = open_alert ]; then echo '[[{"number":1}]]'; else echo '[[]]'; fi
    ;;
  *) echo "Unexpected API call: $*" >&2; exit 1 ;;
esac
MOCK
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" GITHUB_REPOSITORY=example/workshop GITHUB_SHA=abc123
cd "$tmp/work"

for scenario in valid stale_main intentional_xss missing_page other_branch pull_request pending failed_run \
  other_analysis_branch other_analysis_sha other_workflow stale_analysis analysis_error api_failure open_alert; do
  export TEST_CASE="$scenario"
  if [ "$scenario" = missing_page ]; then
    rm -f example/Pages/Welcome.cshtml
  elif [ "$scenario" = intentional_xss ]; then
    printf '%s\n' 'Html.Raw(Model.Name)' > example/Pages/Welcome.cshtml
  else
    printf '%s\n' '@Model.Name' > example/Pages/Welcome.cshtml
  fi
  if bash "$root/.github/scripts/check-deployment.sh" >"$tmp/output" 2>&1; then
    if [ "$scenario" != valid ]; then
      echo "Expected $scenario to be rejected" >&2
      exit 1
    fi
  elif [ "$scenario" = valid ]; then
    echo "Expected valid analysis to be accepted" >&2
    cat "$tmp/output" >&2
    exit 1
  fi
done
echo "Deployment gate tests passed"
