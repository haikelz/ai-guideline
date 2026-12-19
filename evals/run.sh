#!/usr/bin/env bash

set -euo pipefail

EVALS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
readonly EVALS
readonly ROOT="$EVALS/.."

if (($# == 0)); then
  cat >&2 <<'EOF'
Usage: evals/run.sh AGENT_COMMAND [ARG...]

Copies the Go fixture into a temporary Git repository, installs the guidelines
with --configs, runs the agent command there with the task text appended as its
last argument, then scores the result with evals/check-go.sh.

Examples:
  evals/run.sh claude -p --permission-mode acceptEdits
  evals/run.sh codex exec --full-auto
EOF
  exit 2
fi

work=$(mktemp -d "${TMPDIR:-/tmp}/ai-guideline-eval.XXXXXX")
project="$work/project"
cp -R "$EVALS/go-service" "$project"

git -C "$project" init -q
git -C "$project" add -A
git -C "$project" -c user.email=eval@example.com -c user.name=Eval commit -qm fixture
"$ROOT/install.sh" --configs "$project" >/dev/null
git -C "$project" add -A
git -C "$project" -c user.email=eval@example.com -c user.name=Eval commit -qm guidelines
base=$(git -C "$project" rev-parse HEAD)

printf 'Project: %s\n' "$project"
(cd "$project" && "$@" "$(cat "$EVALS/go-service.task.txt")") >"$work/agent.log" 2>&1 ||
  printf 'Agent exited with status %s; scoring anyway. Log: %s\n' "$?" "$work/agent.log"
printf 'Agent log: %s\n\n' "$work/agent.log"

"$EVALS/check-go.sh" "$project" "$base"
