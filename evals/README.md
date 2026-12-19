# Agent Compliance Evals

These evals measure whether a coding agent follows the guidelines on a real
task, so a guideline change can be judged by its effect instead of by how it
reads. Run one before and after a change and compare the scores.

## Run an agent

```bash
evals/run.sh claude -p --permission-mode acceptEdits
evals/run.sh codex exec --full-auto
```

`run.sh` copies the [Go fixture](go-service) into a temporary Git repository,
installs the guidelines with `--configs`, and commits that state as the
baseline. It then runs the agent command there with the
[task](go-service.task.txt) appended as its last argument, and scores the
result. Agent runs cost usage and vary between attempts, so run each agent
three times or more before comparing.

## What the score checks

`check-go.sh` scores the agent's diff against the baseline:

| Check | Rule it measures |
| --- | --- |
| Hidden acceptance test | The endpoint behaves as the task asks |
| `go build`, `go vet`, `go test` | The change compiles and existing tests pass |
| `golangci-lint fmt --diff` | Formatting and the three import groups |
| `golangci-lint run` | The linters in `templates/golangci.yml` |
| `git diff --check` | No trailing whitespace or conflict markers |
| Rhythm | No doubled blank lines or blank lines inside braces |
| Layers | The HTTP handler does not import the repository |
| Constants | No repeated `"draft"`, `"paid"`, or `"cancelled"` literals |
| Errors | No "failed to" wrap messages |
| Comments | No commented-out code |
| Proof | The change adds a Go test |

Without `golangci-lint` on `PATH`, the format check falls back to `gofmt -l`,
which cannot see import groups, and the lint check is skipped.

The score cannot judge semantic blank lines between phases, naming quality, or
whether a comment was needed. Read the diff for those; the agent's log is
printed with the score.

## Test the checker

`evals/test.sh` applies the [reference solution](testdata/cancel-order.patch),
expects every check to pass, then breaks one rule at a time and expects only
the matching check to fail. CI runs it on Linux.
