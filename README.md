# Gr4vy CLI

[![GitHub license](https://img.shields.io/github/license/gr4vy/gr4vy-cli)](https://github.com/gr4vy/gr4vy-cli/blob/main/LICENSE)

A fast, single-binary command-line interface for the [Gr4vy](https://gr4vy.com) payment
orchestration platform. It wraps the official [`gr4vy-go`](https://github.com/gr4vy/gr4vy-go)
SDK and exposes **every operation the SDK supports** — buyers, transactions, payment
methods, checkout sessions, reports, and more — plus helpers for tokens, Embed, and
profile management.

The command surface is **generated from the `gr4vy-go` SDK's types**, so it stays in sync
with the SDK automatically.

> The previous TypeScript/npm CLI (`@gr4vy/cli`) is deprecated. This Go rewrite replaces it
> and is distributed as a self-contained binary.

## Install

### Homebrew

```sh
brew install gr4vy/tap/gr4vy
```

### Scoop (Windows)

```powershell
scoop bucket add gr4vy https://github.com/gr4vy/gr4vy-scoop-bucket
scoop install gr4vy
```

### Go

```sh
go install github.com/gr4vy/gr4vy-cli@latest
```

### Binaries

Download a prebuilt archive for your platform from the
[releases page](https://github.com/gr4vy/gr4vy-cli/releases). Releases can't be
changed once published, and every archive carries a build provenance
attestation. To check one was built by this repo's release workflow:

```sh
gh attestation verify gr4vy_<version>_<os>_<arch>.tar.gz --repo gr4vy/gr4vy-cli
```

## Quick start

```sh
# Create a profile (interactive); stores your private key in the OS keychain.
gr4vy init

# …or non-interactively:
gr4vy config add acme \
  --id acme --environment sandbox \
  --merchant-account-id default \
  --key-file ./private_key.pem --set-active

# Call the API — output is a table on a terminal, JSON when piped.
gr4vy buyers list
gr4vy transactions list --limit 20 --status capture_pending -o table
gr4vy buyers create --data '{"display_name":"Jane Doe","external_identifier":"user-123"}'
gr4vy transactions get <transaction-id>
gr4vy transactions refunds create <transaction-id> --data '{"amount":500}'
```

## Profiles & multiple instances

A merchant can keep many instances/keys as named profiles in
`~/.config/gr4vy/config.toml` (override with `--config` or `GR4VY_CONFIG`). Only non-secret
data lives there; **private keys and login tokens are kept in the OS keychain** (with a
`0600` file fallback on headless systems).

```sh
gr4vy config list
gr4vy config use acme-prod
gr4vy config show acme
gr4vy --profile acme-sandbox transactions list
```

Resolution precedence for every setting: **flag > environment variable > active profile >
default**. Common env vars: `GR4VY_PROFILE`, `GR4VY_ID`, `GR4VY_SERVER`,
`GR4VY_MERCHANT_ACCOUNT_ID`, `GR4VY_PRIVATE_KEY` / `GR4VY_PRIVATE_KEY_FILE`,
`GR4VY_TOKEN`, `GR4VY_OUTPUT`.

Any private-key source — `GR4VY_PRIVATE_KEY`, a `--key-file`/`--key-path` file, `--key-stdin`,
or `--key-env` — accepts **either a raw PEM or a base64-encoded PEM**. Base64 is convenient
for CI, where multi-line PEMs are awkward in environment variables:

```sh
export GR4VY_PRIVATE_KEY="$(base64 < private_key.pem)"
gr4vy transactions list
```

### Migrating from the legacy CLI

```sh
gr4vy config import            # imports ~/.gr4vyrc.json into a profile
```

## Authentication

Two modes per profile:

- **Key (default).** A merchant private key signs ES512 JWTs locally for every request.
- **Login (email/password).** `gr4vy login` exchanges your dashboard credentials for a
  session and refreshes it automatically.

```sh
gr4vy login --email you@example.com     # prompts for the password
gr4vy logout
```

## Tokens

```sh
# Server-to-server API token (JWT).
gr4vy token --scope transactions.read --scope buyers.write --expires-in 1h
gr4vy token --list-scopes
gr4vy token --debug                     # also prints the decoded claims

# Embed token for the checkout form.
gr4vy embed 1299 USD buyer_external_identifier=user-123
gr4vy embed 1299 USD --checkout-session # also creates a checkout session
```

## Output

`-o, --output json|yaml|table` (defaults to `table` on a TTY, `json` otherwise; also
settable via `GR4VY_OUTPUT`). `--compact` emits single-line JSON for piping to `jq`.
Lists accept `--limit` and `--cursor`; the `next_cursor` is returned for paging.

## Command reference

Every command is documented under [`docs/`](docs/gr4vy.md) — one page per command with its
arguments, flags, and the SDK operation it calls. The pages are generated from the CLI
itself (`make docs`) and stay in sync with the command surface. You can also explore
interactively:

```sh
gr4vy --help
gr4vy transactions --help
gr4vy transactions list --help
```

## Shell completion

Completion is built in for bash, zsh, fish, and PowerShell. Load it in your current
shell to try it:

```sh
source <(gr4vy completion zsh)     # or: bash / fish
```

Install it permanently:

```sh
# zsh — make sure `autoload -U compinit; compinit` is in your ~/.zshrc, then:
gr4vy completion zsh > $(brew --prefix)/share/zsh/site-functions/_gr4vy   # macOS (Homebrew)
gr4vy completion zsh > "${fpath[1]}/_gr4vy"                                # Linux

# bash (Linux)
gr4vy completion bash > /etc/bash_completion.d/gr4vy

# fish
gr4vy completion fish > ~/.config/fish/completions/gr4vy.fish
```

Run `gr4vy completion <shell> --help` for exact per-shell setup. Flags with fixed
choices (e.g. `token --scope`) complete their values.

## How it stays up to date

The CLI generates one typed command per SDK operation directly from the `gr4vy-go` types —
the resource tree, method signatures, and doc comments. Every night a workflow bumps `gr4vy-go`
to its latest release, regenerates, and opens a PR as the `gr4vy-sdk-generate` App. The
`gr4vy-sdk-release` App merges it when it only touches generated files, then merges
release-please's release PR when every change since the last release came from a bot, and
publishes the binaries, Homebrew formula and Scoop manifest. Anything a person changed waits
for a person. The rules are in [gr4vy/sdk-release](https://github.com/gr4vy/sdk-release).
Each release's notes list the commands and flags it adds or removes and the API changes it
picks up from `gr4vy-go` ([scripts/release-notes.sh](scripts/release-notes.sh)).
There's no dependency on the OpenAPI spec: a typed CLI can only expose what the SDK ships.

## Development

```sh
make build        # build ./gr4vy with version info
make gen          # regenerate commands from the gr4vy-go SDK types
make gen-refresh  # bump gr4vy-go to latest, then regenerate
make test         # unit + golden tests
make e2e          # live e2e suite (needs PRIVATE_KEY or ./private_key.pem)
```

Layout: hand-written commands and runtime live under `internal/`; generated API commands
are in `internal/commands/generated`; the generator is `internal/gen`.
