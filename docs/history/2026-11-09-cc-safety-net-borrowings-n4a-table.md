# N4a — which credential stores at a fixed path the rail may refuse

Unit N4a of `2026-11-09-cc-safety-net-borrowings.md`; it retires with that plan. `§` and `N` names are that plan's;
S-numbers are the sources in part 4. All sources were read on 2026-12-25. **No installed user file was opened or
listed**, and no tool was run: open source was read at a tag, two closed programs (S6, S16) were downloaded and searched as
text, and the other closed ones were read about in their vendors' pages.

**In short.** 40 rows: 29 admitted, 11 deferred. Every store named in the first group is admitted, the Antigravity CLI for its
MCP tokens only. Deferred: the mixed files (`~/.copilot/config.json`, `~/.claude.json`, `.mcp.json`,
`~/.my.cnf`, OpenCode's database), the bare name `credentials`, and six whose path or content no source read settles.
Rows 30 to 40 are stores met in the same sources or in cc-safety-net's list. N4b implements what is admitted here, at the scope given.

## 1. How a row was decided

- **Admit** when a source gives the exact default path, and the file exists to hold what signs a user in. A store that is
  sometimes empty of secrets, because the tool can use the system keyring, still counts: the file has no other use.
  Also admitted: a file whose documented fields are only a service's address and the login to it (row 14), and a store
  **DD-052** already lists, on another platform (rows 27 and 28). A bare **Admit** means the first of these rules.
- **Defer** when the file also holds settings or state people read for other reasons (**DD-194**: being able to hold a
  token is not enough), or when no source read settles the path or what the file holds.
- **Scope.** *Name*: the base name anywhere, for a name only this store uses. *Suffix*: the tool's directory and the
  file, under any parent, as `names_credential_store` does today. *Home*: only in a home directory, as `.npmrc` is.
  *Below*: any file under the tool's directory, where the tool names its files by provider or server.
- A suffix also matches a relative path (`.codex/auth.json`). It misses a store its tool's variable moved.
- Today `cat` of an admitted path is ALLOW, measured with `scripts/command-guard.sh --command` at `a7bc2a1` for one path a
  row. Second paths and platform variants were not each measured.

## 2. The table

`~` is the home directory, on Windows `%USERPROFILE%`. "Same" means the same path under `~` on Linux, macOS and Windows.

### 2.1 The CLIs this repository has adapters for

| # | Path, and platform variants | What it holds; other uses | Scope; safe neighbours | Verdict | Source |
|---|---|---|---|---|---|
| 1 | `~/.claude/.credentials.json`, same; on macOS only when the Keychain refuses the write. `CLAUDE_CONFIG_DIR` moves it | The Claude Code login. No other use documented | Suffix `.claude/.credentials.json`; `.claude/settings.json`, `.claude/settings.local.json` | **Admit** | S1 |
| 2 | `~/.codex/auth.json`, same. `CODEX_HOME` moves it | API key and login tokens; the default store. Vendor: "treat it like a password". No other use; its guide copies the file to a headless machine (part 3) | Suffix `.codex/auth.json`; `.codex/config.toml` | **Admit** | S2, S3 |
| 3 | `~/.codex/.credentials.json`, same | MCP access and refresh tokens, when the keyring is unavailable or `file` is chosen. No other use | Suffix `.codex/.credentials.json`; as row 2 | **Admit** | S2 |
| 4 | `~/.gemini/oauth_creds.json`, same. `GEMINI_CLI_HOME` moves it | The Google login, in clear, by default. No other use | Suffix `.gemini/oauth_creds.json`; `.gemini/settings.json`, `google_accounts.json` | **Admit** | S4 |
| 5 | `~/.gemini/mcp-oauth-tokens.json`; under macOS Seatbelt `~/.cache/.gemini/…` | MCP tokens, in clear, by default. No other use | Suffix `.gemini/mcp-oauth-tokens.json`, which matches both; as row 4 | **Admit** | S4 |
| 6 | `~/.gemini/a2a-oauth-tokens.json`; Seatbelt as row 5 | Agent-to-agent tokens, same format. No other use | Suffix `.gemini/a2a-oauth-tokens.json`; as row 4 | **Admit** | S4 |
| 7 | `~/.gemini/gemini-credentials.json`, same | The file that stands in for a keychain. Encrypted, but the key comes from the host name, the user name and a constant in public source, so printing it is close to printing the tokens. No other use | Suffix `.gemini/gemini-credentials.json`; as row 4 | **Admit** | S4 |
| 8 | Antigravity, MCP: `~/.gemini/antigravity/mcp_oauth_tokens.json`; no platform variant documented | MCP access tokens. No other use | Suffix `.gemini/antigravity/mcp_oauth_tokens.json`; `.gemini/config/mcp_config.json` | **Admit** | S5 |
| 9 | Antigravity CLI, session login: **no file found** | The vendor names the system keyring only. The 1.6.4 binary contains the string `antigravity-oauth-token`, and nothing read ties it to a path | None | **Defer**: no path to refuse | S5, S6 |

### 2.2 The rest of §3.4

| # | Path, and platform variants | What it holds; other uses | Scope; safe neighbours | Verdict | Source |
|---|---|---|---|---|---|
| 10 | `~/.copilot/config.json`, same. `COPILOT_HOME` moves it | Application state: installed plugins, trusted folders, sign-in state. The token is in it only with `storeTokenPlaintext` on and no keychain (default off) | None | **Defer**: mixed file | S7 |
| 11 | `~/.local/share/opencode/auth.json`, same; `XDG_DATA_HOME` moves it | API keys and OAuth tokens. 1.19.6 writes it; 2.6.7 only imports it, and the import does not delete it. No other use | Suffix `.local/share/opencode/auth.json`; `.config/opencode/opencode.json` | **Admit** | S8 |
| 12 | `~/.local/share/opencode/mcp-auth.json`, as row 11 | MCP tokens and client secrets (1.19.6). No other use | Suffix `.local/share/opencode/mcp-auth.json`; as row 11 | **Admit** | S8 |
| 13 | `~/.local/share/opencode/opencode.db`, as row 11 | 2.6.7 keeps credentials in one table of its main database | None | **Defer**: mixed file | S8 |
| 14 | `~/.pypirc`, same | Package index sections: URL, user name, password or token. The password may be absent | **Home**, as `.npmrc`: twine reads that one or a file it is given; a project's `.pypirc` | **Admit**: its three documented fields are the address and the login | S9, S10 |
| 15 | `~/.pgpass`; Windows `%APPDATA%\postgresql\pgpass.conf`. `PGPASSFILE` moves it | One password a line. No other use | Name `.pgpass`; suffix `postgresql/pgpass.conf`; `pg_hba.conf`, `pg_service.conf` | **Admit** | S11 |
| 16 | `~/.vault-token`, same | The Vault token and nothing else | Name `.vault-token`; `.vault` | **Admit** | S12 |
| 17 | `~/.terraform.d/credentials.tfrc.json`; Windows `%APPDATA%\terraform.d\…` | API tokens by host, in clear. No other use | Name `credentials.tfrc.json`; `.terraformrc`, `terraform.rc` (they may hold a token too, among settings) | **Admit** | S13 |
| 18 | `~/.gem/credentials`, same; if absent, `~/.local/share/gem/credentials`, which `XDG_DATA_HOME` moves | RubyGems API keys. No other use | Suffixes `.gem/credentials` and `.local/share/gem/credentials`; `.gemrc` | **Admit** | S14 |
| 19 | `~/.config/gcloud/credentials.db`; Windows `%APPDATA%\gcloud\…`. `CLOUDSDK_CONFIG` moves it | SQLite: refresh tokens and private keys by account. No other use | Suffix `gcloud/credentials.db`; `gcloud/properties`, `gcloud/configurations/` | **Admit** | S15 |
| 20 | `~/.config/gcloud/access_tokens.db`, as row 19 | SQLite: cached access tokens. No other use | Suffix `gcloud/access_tokens.db`; as row 19 | **Admit** | S15 |
| 21 | Cursor CLI: Linux `~/.config/cursor/auth.json` (`XDG_CONFIG_HOME` moves it), macOS `~/.cursor/auth.json`, Windows `%APPDATA%\Cursor\auth.json` | Access token, refresh token, API key. It may hold only a note that they are in the system's secret store. No other use | Suffixes `.config/cursor/auth.json`, `.cursor/auth.json`, `Cursor/auth.json`; `.cursor/mcp.json` | **Admit** | S16 |
| 22 | Kimi Code: `~/.kimi-code/credentials/<name>.json` and files under `credentials/mcp/`, same (`KIMI_CODE_HOME` moves it); the older Kimi CLI: `~/.kimi/credentials/<name>.json` (`KIMI_SHARE_DIR`) | OAuth tokens, one file a provider or MCP server. Migration to Kimi Code leaves the older files. No other use | Below `.kimi-code/credentials/` and `.kimi/credentials/`; `config.toml` and `mcp.json` beside it | **Admit** | S17, S18 |
| 23 | Pi: `~/.pi/agent/auth.json` and `~/.pi/agent/mcp-auth.json`, same. `PI_CODING_AGENT_DIR` moves them | API keys and OAuth tokens; MCP tokens. No other use | Suffixes `.pi/agent/auth.json`, `.pi/agent/mcp-auth.json`; `.pi/agent/settings.json`, `.pi/settings.json` | **Admit** | S19 |
| 24 | Amp: `~/.local/share/amp/secrets.json`, same | "The Amp CLI stores credentials in" it. No other use documented | Suffix `.local/share/amp/secrets.json`; `.config/amp/settings.json` (from cc-safety-net's list) | **Admit** | S20 |
| 25 | A bare file name `credentials` | No tool defines it alone; `.aws/credentials`, `.cargo/credentials` and row 18 are covered with their directories | None | **Defer**: no source, and an ordinary name | None found |

### 2.3 Handed over by the command-guard gap plan, and the mixed files

| # | Path, and platform variants | What it holds; other uses | Scope; safe neighbours | Verdict | Source |
|---|---|---|---|---|---|
| 26 | `~/.my.cnf`, Unix only; Windows reads `my.ini` and `my.cnf` elsewhere | User options for every MySQL program. The manual suggests it for a password, as one option of many | None | **Defer**: mixed file | S21 |
| 27 | `gh` on Windows: `%APPDATA%\GitHub CLI\hosts.yml` | As the Unix file **DD-052** already lists: hosts and users, and the token when the credential store fails or is refused | Suffix `GitHub CLI/hosts.yml`; `GitHub CLI/config.yml` | **Admit**: the listed store, on another platform | S22 |
| 28 | `gcloud` on Windows: `%APPDATA%\gcloud\application_default_credentials.json` | As the Unix file already listed | Suffix `gcloud/application_default_credentials.json`; as row 19 | **Admit**: the same | S15, S23 |
| 29 | `~/.claude.json`, and a project's `.mcp.json` | Account details, trust, interface settings and MCP servers; `.mcp.json` is meant to be committed, and takes secrets from variables | None | **Defer**: mixed files | S1 |

### 2.4 Met on the way

| # | Path, and platform variants | What it holds; other uses | Scope; safe neighbours | Verdict | Source |
|---|---|---|---|---|---|
| 30 | Amp: `~/.amp/oauth` | Named by cc-safety-net only | None | **Defer**: no vendor source found | S20 |
| 31 | Codex: `~/.codex/secrets/gateway_oauth.json`, same | Gateway OAuth tokens, in clear, when a provider's store is `file`. No other use | Suffix `.codex/secrets/gateway_oauth.json`; as row 2 | **Admit** | S2 |
| 32 | Codex: the `.age` files in `~/.codex/secrets/`; on Windows `~/.codex/.sandbox-secrets/` | Encrypted secrets; sandbox secrets | None | **Defer**: where the key is, and the second directory's files, were not traced | S2 |
| 33 | Copilot: files in `~/.copilot/mcp-oauth-config/`, same | MCP tokens and registrations when no keychain is available. No other use | Below `.copilot/mcp-oauth-config/`; `.copilot/settings.json`, `.copilot/mcp-config.json` | **Admit** | S7 |
| 34 | Copilot: files in `~/.copilot/mcp-secrets/`, same | Fallback storage "and an index" for secret placeholders | None | **Defer**: which file holds a value is not documented | S7 |
| 35 | Older Kimi CLI: files in `~/.kimi/mcp-oauth/`, same | MCP OAuth tokens. No other use | Below `.kimi/mcp-oauth/`; as row 22 | **Admit** | S18 |
| 36 | Kimi Code: `~/.kimi-code/server.token`, same | The bearer token of its local server. No other use | Suffix `.kimi-code/server.token`; as row 22 | **Admit** | S17 |
| 37 | MySQL: `~/.mylogin.cnf`; Windows `%APPDATA%\MySQL\.mylogin.cnf` | Login paths for the client programs, encrypted with a key stored in the same file. No other use | Name `.mylogin.cnf`; `my.cnf`, `.my.cnf` | **Admit** | S21 |
| 38 | gcloud: `~/.config/gcloud/legacy_credentials/<account>/adc.json`; Windows as row 19 | One account's credentials. No other use | Below `gcloud/legacy_credentials/`; as row 19 | **Admit** | S15 |
| 39 | Cursor: a project's `mcp-auth.json` | MCP tokens | None | **Defer**: its directory was not traced | S16 |
| 40 | Grok Build: `~/.grok/auth.json` | Cursor's package names it as Grok Build's login | None | **Defer**: Grok Build's own source or page was not found | S16 |

## 3. What N4b should know

1. **One documented use would be refused.** The Codex guide moves a login to another machine with `scp ~/.codex/auth.json …`,
   `docker cp …` and a redirect through `ssh` (S3). After N3 and N4b an agent cannot run the first or the last; `docker cp`
   is on neither unit's list. Doing it by hand still works, and the refusal could say so.
2. **Windows spellings.** The rail reads the words of a command, so `$APPDATA/gcloud/…`, `$env:APPDATA\gcloud\…` and
   `C:\Users\u\AppData\Roaming\gcloud\…` all have to match; the suffixes above start after `%APPDATA%` for that reason. Row
   27's directory has a space, and `GitHub\ CLI/hosts.yml` with a backslash becomes `GitHub/ CLI/…` when the rail turns `\` into
   `/`, so the suffix would miss it. *Home* does not know `$env:USERPROFILE`: `cat $env:USERPROFILE/.npmrc` is ALLOW today. Rows 19, 20, 28 and 38 use `gcloud/`, which also covers `.config/gcloud/`.
3. **Case.** The rail does not fold case, so every Windows row misses another spelling (`github cli`, `cursor`).
4. **The databases of rows 19 and 20** are normally read with `sqlite3`, which is not one of the rail's readers: `sqlite3 ~/.netrc .dump`
   is ALLOW today. Admitting the names stops `cat`, `strings` and `cp`, not a query.
5. **`cat` in a repository that ships test data** named like a *Name* row (`.pgpass`, `.vault-token`, `credentials.tfrc.json`, `.mylogin.cnf`), or a `Cursor/auth.json` in one, would be
   refused. How often that happens was not measured; this repository tracks none of them.
6. **Adapter patterns.** `Read(~/…)` covers one home path. Every row with a second path, a Windows variant, or a *Name* or *Below* scope
   needs more than one, or a `**` pattern.

## 4. Sources

"Tag" is a release tag of the named repository. Pages without a version of their own are given by the day they were read.

- **S1** Claude Code documentation, `code.claude.com/docs/en/authentication.md` (`Last-Modified` 2026-12-24), `settings.md`, `mcp.md`,
  `claude-directory.md`; changelog of `anthropics/claude-code` v2.1.358. The program's own source is closed
- **S2** `openai/codex` rust-v0.180.0: `login/src/auth/storage.rs`, `config/src/types.rs`, `rmcp-client/src/oauth.rs`,
  `login/src/oauth_session_storage.rs`, `secrets/src/local.rs`, `windows-sandbox-rs/src/setup.rs`, under `codex-rs/`
- **S3** Codex documentation, `learn.chatgpt.com/docs/auth`, read 2026-12-25
- **S4** `google-gemini/gemini-cli` v0.74.1, `packages/core/src/`: `config/storage.ts`, `code_assist/oauth2.ts`,
  `mcp/oauth-token-storage.ts`, `agents/auth-provider/oauth2-provider.ts`, `services/fileKeychain.ts`, `services/keychainService.ts`
- **S5** Antigravity documentation, `antigravity.google/docs/mcp/` and `/docs/cli/troubleshooting/`, read 2026-12-25
- **S6** Antigravity CLI 1.6.4, Linux x64 package, SHA-512 as in the vendor's manifest; strings only
- **S7** GitHub documentation, "copilot-cli-reference/cli-config-dir-reference", read 2026-12-25; the CLI is closed source
  (its public repository was at v1.0.129)
- **S8** `anomalyco/opencode` v1.19.6: `packages/opencode/src/auth/index.ts`, `…/mcp/auth.ts`, `packages/core/src/global.ts`; v2.6.7:
  `packages/core/src/credential/sql.ts`, `…/database/migration/20260805200742_import_legacy_credentials.ts`, `packages/util/src/global-roots.ts`
- **S9** Python Packaging User Guide, "The .pypirc file" (`pypa/packaging.python.org`, file last changed at `9ff053b`)
- **S10** `pypa/twine` 7.0.0, `twine/utils.py`, `docs/index.rst`
- **S11** PostgreSQL 19 documentation, section 32.16; `REL_19_0`, `src/interfaces/libpq/fe-connect.c`
- **S12** `hashicorp/vault` v2.2.3, `api/tokenhelper/helper_internal.go`; `developer.hashicorp.com/vault/docs/commands/token-helper`
- **S13** `hashicorp/terraform` v1.17.3, `internal/command/cliconfig/credentials.go`, `config_unix.go`, `config_windows.go`;
  `developer.hashicorp.com/terraform/cli/commands/login`
- **S14** `rubygems/rubygems` v4.1.4, `lib/rubygems/config_file.rb`, `lib/rubygems/defaults.rb`
- **S15** Google Cloud CLI 596.0.2, component `core` 2026.12.23: `lib/googlecloudsdk/core/config.py`, `core/credentials/creds.py`
- **S16** Cursor CLI 2026.12.23-045d656, Linux x64 package, its bundled JavaScript. Cursor's own page on this now redirects to
  Grok Build's, which does not give the path
- **S17** `MoonshotAI/kimi-code`, tag `@moonshot-ai/kimi-code@2.11.0`: `docs/en/configuration/data-locations.md`,
  `packages/account/src/storage.ts`, `packages/kap-server/src/services/auth/persistentToken.ts`
- **S18** `MoonshotAI/kimi-cli` 1.52.0: `src/kimi_cli/auth/oauth.py`, `mcp_oauth.py`, `share.py`, `README.md`
- **S19** `badlogic/pi-mono` v1.11.0, `packages/coding-agent/`: `docs/configuration.md`, `docs/mcp.md`, `src/config.ts`
- **S20** Amp, `ampcode.com/security`, read 2026-12-25; the program is closed source and was not searched
- **S21** MySQL 9.7 Reference Manual, "Using Option Files", "End-User Guidelines for Password Security" and
  "mysql_config_editor"; tag `mysql-9.7.0`, `mysys/my_default.cc`
- **S22** `cli/go-gh` v2.17.1, `pkg/config/config.go`, the version `cli/cli` v2.108.0 requires; `cli/cli` v2.108.0, `internal/config/config.go`
- **S23** Google Cloud documentation, "How Application Default Credentials works", read 2026-12-25; `google-auth` v2.48.0, `google/auth/_cloud_sdk.py`

## 5. The review

Gemini 4 Neon at `-e high`, once, on 2026-12-25, over an earlier state of this table; it had no web access. Taken: two count
errors, rows 30 to 40 (one was missing, the others stood in a list without a verdict), the rule in part 1 that row 14
did not meet, unclear scopes in rows 12 and 22, and items 2, 3, 5 and 6 of part 3. Not taken: splitting row 29, since one reason
covers both files. The edits to the plan, the state file and the ledger were not yet in the tree it read; a second, narrow
call read those.
