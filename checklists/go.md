# Go Checklist

These rules summarize `.agents/guidelines/haikel-go.md`; open its section when the line
is not enough.

- **Layers.** Route, then HTTP handler, then domain usecase, then repository
  interface, then GORM. Handlers never build repositories, usecases never see
  `echo.Context`, and GORM stays in repositories. Wire dependencies once at
  startup (§1, §4).
- **Layout and names.** Put `dto.go`, `errors.go`, `repository.go`, and
  `usecase.go` in `internal/domains/<domain>/`, with implementations in
  `delivery/http/`, `repository/`, and `usecase/`. Name types `OrderHandler`,
  `OrderUsecase`, and `OrderRepository`, with receivers `h`, `u`, and `r`
  (§1).
- **Three import groups.** Standard library, then module-local, then
  third-party, separated by one blank line. Never merge them into one block
  (§2).
- **Constructors.** Return the domain interface from a keyed, multiline
  literal. Do not validate dependencies or return an error (§2).
- **Declarations.** Name transport types `Dto<Action><Noun>`. Order struct tags
  `json`, then `form` or `query`, then `gorm` or `swaggertype`, then
  `validate`. Declare one field per line, keep status values in one `const`
  block, and never use positional literals for application structs (§2).
- **Errors.** Wrap with the operation, such as
  `fmt.Errorf("lock order: %w", err)`, never "failed to ...". Never return
  `err.Error()` to a client. Match missing rows with
  `errors.Is(err, gorm.ErrRecordNotFound)` (§3–4).
- **Data safety.** Query through `r.Conn.WithContext(ctx)`, keep money in
  integer units, and never interpolate request values into SQL identifiers
  (§4–5).
- **API docs.** Document every HTTP service with swaggo: a godoc block on each
  handler, general annotations above `main`, and a committed `docs/` from
  `go tool swag init -g cmd/app/main.go -o docs --parseDependency`. Never
  hand-edit `docs/` or pass `--useStructName`. Write `// @Summary List orders`
  with one space after each tag; never align annotations or run `swag fmt`
  (§3).
- **Verify.** Run `golangci-lint fmt --diff ./...`, `golangci-lint run ./...`,
  `go vet ./...`, `go test ./...`, `go build` of the entrypoint, and
  `git diff --check` (§8).
