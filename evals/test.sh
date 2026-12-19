#!/usr/bin/env bash

set -euo pipefail

EVALS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
readonly EVALS
work=$(mktemp -d "${TMPDIR:-/tmp}/ai-guideline-eval-tests.XXXXXX")
trap 'rm -rf "$work"' EXIT

readonly ORDER='internal/domains/order'
readonly HANDLER="$ORDER/delivery/http/order_handler.go"
readonly USECASE="$ORDER/usecase/order_usecase.go"
readonly USECASE_TEST="$ORDER/usecase/order_usecase_test.go"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

# Prints the project path: the fixture plus the reference solution, uncommitted.
solved_project() {
  local project="$work/$1"
  cp -R "$EVALS/go-service" "$project"
  git -C "$project" init -q
  git -C "$project" add -A
  git -C "$project" -c user.email=eval@example.com -c user.name=Eval commit -qm fixture
  git -C "$project" apply "$EVALS/testdata/cancel-order.patch"
  printf '%s\n' "$project"
}

replace() {
  local file=$1
  local old=$2
  local new=$3
  grep -Fq -- "$old" "$file" || fail "$file does not contain: $old"
  awk -v old="$old" -v new="$new" '
  !done && index($0, old) { $0 = substr($0, 1, index($0, old) - 1) new substr($0, index($0, old) + length(old)); done=1 }
  { print }
  ' "$file" >"$file.tmp"
  mv "$file.tmp" "$file"
}

expect_only_failure() {
  local project=$1
  local check=$2
  local output
  if output=$("$EVALS/check-go.sh" "$project" HEAD); then
    fail "expected '$check' to fail, but every check passed"
  fi
  [[ "$output" == *"FAIL  $check"* ]] || fail "expected FAIL for '$check':"$'\n'"$output"
  [[ "$(grep -c '^FAIL' <<<"$output")" == 1 ]] || fail "expected only '$check' to fail:"$'\n'"$output"
}

reference=$(solved_project reference)
output=$("$EVALS/check-go.sh" "$reference" HEAD) || fail "reference solution failed:"$'\n'"$output"

project=$(solved_project behavior)
replace "$project/$HANDLER" 'nethttp.StatusConflict' 'nethttp.StatusBadRequest'
expect_only_failure "$project" 'behavior: hidden acceptance test passes'

project=$(solved_project rhythm)
replace "$project/$HANDLER" 'func (h *OrderHandler) Cancel(w nethttp.ResponseWriter, req *nethttp.Request) {' \
  'func (h *OrderHandler) Cancel(w nethttp.ResponseWriter, req *nethttp.Request) {'$'\n'
expect_only_failure "$project" 'rhythm: no doubled blank lines or blank lines inside braces'

project=$(solved_project layers)
replace "$project/$HANDLER" 'domain "example.com/evalshop/internal/domains/order"' \
  'domain "example.com/evalshop/internal/domains/order"'$'\n\t''_ "example.com/evalshop/internal/domains/order/repository"'
expect_only_failure "$project" 'layers: handler does not import the repository'

project=$(solved_project constants)
replace "$project/$USECASE" 'u.Repo.UpdateStatus(ctx, id, domain.StatusCancelled)' \
  'u.Repo.UpdateStatus(ctx, id, "cancelled")'
expect_only_failure "$project" 'constants: no repeated status literals'

project=$(solved_project errors)
replace "$project/$USECASE" '"cancel order: %w"' '"failed to cancel order: %w"'
expect_only_failure "$project" 'errors: no "failed to" wrap messages'

project=$(solved_project comments)
replace "$project/$USECASE" 'order, err = u.Repo.UpdateStatus(' \
  '// order.Status = domain.StatusDraft'$'\n\t''order, err = u.Repo.UpdateStatus('
expect_only_failure "$project" 'comments: no commented-out code'

project=$(solved_project proof)
git -C "$project" checkout -q -- "$USECASE_TEST"
expect_only_failure "$project" 'proof: adds a Go test'

printf 'PASS: evals\n'
