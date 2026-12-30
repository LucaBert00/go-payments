# AGENTS.md — go-payments

## Division of labour (read first)
- **The user writes all application code and edits `docker-compose.yaml` themselves.** They are following a video tutorial step by step.
- Agents **do not write or refactor code**, unless the user explicitly asks for a fix. If a build/compile error is found while verifying, report it and fix it only when asked (or point it out clearly).
- **Never add missing pieces to the user's pasted code.** If a paste omits functions, fields, types, imports or other pieces, do not invent or add them: report what is missing and leave it for the user to add. Only repair formatting/garbled syntax of what the user actually wrote.
- Agents **do**: create commits and push on `main`, run verification commands, answer questions about the environment.
- When the user pastes commands run by the tutorial instructor (e.g. `make migrate-up`, `make generate`), run those commands in order in the project environment and report their results. Treat displayed output as output, not as a command.
- Commit only the files the user asks for, one logical commit per request. Never batch unrelated files.
- If a request contains distinct changes, make and push a separate commit for each logical change.
- When a step leaves generated/derived artifact changes (`go.mod`, `go.sum`, `sqlc generate` output, `package-lock`-style files), commit and push them with that step without waiting to be asked.
- **Every experiment, probe, scratch script and negative test we run belongs in the repo.** Commit it even when it fails on purpose (broken query, reproduced error, throwaway SQL): do not drop or skip proofs unless the user explicitly asks to delete them.

## Tutorial and reference repo
- The user follows the video course *Build a Production-Grade Payments Backend with Go Microservices* (https://www.youtube.com/watch?v=AVy0hy4qSnQ) lesson by lesson.
- Reference repo: `https://github.com/dev-marker/payments` — one branch per episode (`ep01`…`ep24`); branch `epNN` holds the code **at the end of episode N**, i.e. where episode N+1 begins. We are currently following episode 8 (auth service), reference branch `ep08`.
- Take file contents from the reference repo instead of transcribing the video: `git -C "$env:LOCALAPPDATA\Temp\opencode\payments-upstream" show origin/ep08:<path>` (clone/fetch the repo there if missing). Upstream module is `github.com/fiston-user/payments`; adapt imports to our module `go-payments`.
- Episode branches contain only the end-of-episode state, not intermediate steps: the user tells which file/step comes next from the video; the content comes from the branch.
- Never overwrite or auto-apply upstream files without the user's request; report any difference from what the user pasted.
- When installing dependencies, use the latest release (`go get <module>@latest`), even if the video shows an older version.

## Commit and push granularity (mirror the tutorial)
- One commit per single logical step shown in the lesson: usually **one new file** or **one meaningful edit to one existing file**. Never squash several steps or files into a single commit.
- Multiple files in one commit only when the step itself is one unit: tool-generated artifacts (`go.mod` + `go.sum`, all files emitted by `sqlc generate`), paired scaffolding written together (a migration `.up.sql` + `.down.sql` pair), or one fix touching two files for the same reason.
- **Push after every commit** — the user keeps many commit+push cycles per lesson; never batch pushes across steps unless the user says so.
- Message format: English, Conventional Commits, `type(scope): imperative summary`. Observed types: `feat` (new feature/code), `fix`, `test` (test files), `chore` (scaffolding, config, deps, generated code), `docs`, `style` (formatting only), `refactor`, `revert`. Scope is the package/area (`auth`, `wallet`, `platform`, `db`, `docker`, `ide`, …); omit when cross-cutting.
- Run the relevant check before pushing (`go test ./<pkg>/`, `go vet ./...`, etc.) when the step produces runnable/testable code.

## Git conventions
- Repo: `github.com/LucaBert00/go-payments` (public), default branch `main`, push directly to `main`.
- Commit messages: English, Conventional Commits style — `chore: ...`, `chore(docker): ...`, `chore(ide): ...`, `docs: ...`.
- `.idea/` is tracked (user's choice); its `workspace.xml` is excluded by `.idea/.gitignore`.

## Environment
- Windows 11 Home, PowerShell (use `$env:Path` prepend for `docker` if not in session PATH: `C:\Program Files\Docker\Docker\resources\bin`).
- Docker Desktop (WSL2 backend). WSL distro is **Debian** — do not install Ubuntu.
- Go 1.27.5 at `C:\Program Files\Go` (also in machine PATH). GoLand is pointed at that SDK; the old `%USERPROFILE%\sdk\go1.27.5` was removed.
- Project root: `C:\Users\matte\Documents\LUCA\projects\go-payments`.

## Stack and layout
- Go module `go-payments` (`go 1.27`), stdlib only so far: `net/http` + `log/slog`, graceful shutdown on SIGINT/SIGTERM.
- `cmd/wallet/main.go` — wallet service, listens on `:8081`, `GET /healthz` → `200 {"status":"ok"}` (POST → 405).
- `docker-compose.yaml` — services: `postgres` (postgres:17-alpine, db/user/pass `payments`, 5432, volume `pgdata`, healthcheck `pg_isready -U payments`), `redis` (redis:7-alpine, 6379), `nats` (nats:2-alpine, `-js -m 8222`, ports 4222/8222).
- `deploy/postgres/*.sql` — init scripts, run only when the `pgdata` volume is first created.

## Verify before claiming done (PowerShell)
```powershell
go vet ./... ; go build ./cmd/wallet
docker compose up -d ; docker compose ps
docker compose exec postgres pg_isready -U payments
docker compose exec redis redis-cli ping
curl.exe -s localhost:8222/healthz          # NATS -> {"status":"ok"}
curl.exe -i localhost:8081/healthz          # wallet -> 200 application/json
```
Report anything not verified, and any risk the user should know.
