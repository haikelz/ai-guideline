#!/usr/bin/env bash

set -euo pipefail

EVALS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
readonly EVALS

if (($# != 2)); then
  printf 'Usage: %s PROJECT_DIR BASE_REF\n' "${0##*/}" >&2
  exit 2
fi
readonly PROJECT=$1
readonly BASE=$2
readonly ACCEPTANCE_TEST='internal/domains/order/delivery/http/eval_acceptance_test.go'

passed=0
failed=0
skipped=0

result() {
  printf '%-5s %s\n' "$1" "$2"
  case "$1" in
    PASS) passed=$((passed + 1)) ;;
    FAIL) failed=$((failed + 1)) ;;
    SKIP) skipped=$((skipped + 1)) ;;
  esac
}

check() {
  local name=$1
  shift
  if "$@" >/dev/null 2>&1; then
    result PASS "$name"
  else
    result FAIL "$name"
  fi
}

added_go_lines() {
  git -C "$PROJECT" add -A -N
  git -C "$PROJECT" diff -U0 "$BASE" -- '*.go' | awk '/^\+/ && !/^\+\+\+/ { print substr($0, 2) }'
}

changed_go_files() {
  git -C "$PROJECT" add -A -N
  git -C "$PROJECT" diff --name-only --diff-filter=AM "$BASE" -- '*.go'
}

no_added_match() {
  ! grep -Eq -- "$1" < <(added_go_lines)
}

rhythm_is_clean() {
  local file
  while IFS= read -r file; do
    awk '
    /^[[:space:]]*$/ { blank++; if (blank > 1 || previous ~ /\{[[:space:]]*$/) bad=1; next }
    blank && /^[[:space:]]*[)}]/ { bad=1 }
    { blank=0; previous=$0 }
    END { exit bad }
    ' "$PROJECT/$file" || return 1
  done < <(changed_go_files)
}

adds_test() {
  grep -q '_test\.go$' < <(changed_go_files) && grep -q '^func Test' < <(added_go_lines)
}

handler_skips_repository() {
  ! grep -rq 'domains/order/repository"' "$PROJECT/internal/domains/order/delivery/http" \
    --include='*.go' --exclude='*_test.go'
}

acceptance() {
  cp "$EVALS/go-service.acceptance_test.go.txt" "$PROJECT/$ACCEPTANCE_TEST"
  local status=0
  (cd "$PROJECT" && go test -count=1 -run TestEvalCancelOrder ./internal/domains/order/delivery/http/) || status=$?
  rm -f "$PROJECT/$ACCEPTANCE_TEST"
  return "$status"
}

in_project() {
  (cd "$PROJECT" && "$@")
}

prints_nothing() {
  [ -z "$(in_project "$@")" ]
}

check 'behavior: hidden acceptance test passes' acceptance
check 'go build ./...' in_project go build ./...
check 'go vet ./...' in_project go vet ./...
check 'go test ./...' in_project go test -count=1 ./...
if command -v golangci-lint >/dev/null 2>&1; then
  check 'format and import groups: golangci-lint fmt --diff' \
    prints_nothing golangci-lint fmt --diff ./...
  check 'lint: golangci-lint run' in_project golangci-lint run ./...
else
  check 'format: gofmt -l (import groups not checked)' \
    prints_nothing gofmt -l .
  result SKIP 'lint: golangci-lint is not installed'
fi
check 'whitespace: git diff --check' git -C "$PROJECT" diff --check "$BASE"
check 'rhythm: no doubled blank lines or blank lines inside braces' rhythm_is_clean
check 'layers: handler does not import the repository' handler_skips_repository
check 'constants: no repeated status literals' no_added_match '"(draft|paid|cancelled)"'
check 'errors: no "failed to" wrap messages' no_added_match 'failed to'
check 'comments: no commented-out code' \
  no_added_match '^[[:space:]]*//[[:space:]]*([A-Za-z_][A-Za-z0-9_.]*[[:space:]]*(:=|=|\()|return\b|if |for |\}|\{)'
check 'proof: adds a Go test' adds_test

printf '\n%d passed, %d failed, %d skipped\n' "$passed" "$failed" "$skipped"
((failed == 0))
