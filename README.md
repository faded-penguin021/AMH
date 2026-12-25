# AMH — the Agentic Maintenance Harness

**Seatbelts and memory for AI coding agents.**

AI coding feels effortless at the start of a project. Then the repository grows, a fresh
session forgets a decision the last one made, and the same bug comes back. The agent says it
verified a fix without running the important check, or reaches for a dangerous command while
you are not watching. Soon you spend more time reconstructing context and reviewing agent
work than building.

**AMH helps an agent pick up where the last session stopped, prove its work, and stay inside
the boundaries you set.** It is a set of Markdown files and Bash scripts that lives in your
repository—no service, database, or vendor lock-in. The scripts are not small: the command
guard alone runs to thousands of lines. But they are shipped whole, byte-identical in every
adopting repository, and never yours to edit. What is yours is the prose, `amh.conf` and the verification set. The
default install gives you every document the constitution sends a session to from the first day. Its playbooks, ledger rows and guards grow only
when the project earns them.

In familiar terms:

- **A startup prompt** (`AGENTS.md`) gives every session the repository's rules.
- **A shared scratchpad** (`docs/STATE.md`) records what is happening now and what needs you.
- **Long-term memory** (`docs/LEDGER.md`) preserves lessons and decisions across sessions.
- **A “prove it” command** (`scripts/ladder.sh`) runs the real checks before work is accepted.
- **Seatbelts** (`scripts/command-guard.sh`, `scripts/redact.sh`, `scripts/redact-tool-output.sh`)
  block known-dangerous command shapes and redact or detect credentials, before execution and
  after it. They reduce risk; they are not a security sandbox. The Claude Code adapter also
  turns on that host's own sandbox, a separate layer whose limits are in
  [The host's sandbox](#the-hosts-sandbox).

It is agent-agnostic on purpose. The behaviour lives in ordinary files any capable coding
agent can read, with thin adapters for supported tools. This repository ships the harness and
is itself maintained under it.

The version this tree distributes is in `harness/VERSION`. It is stated as a pointer rather than
a number everywhere except the Quick Start below, which must name a real tag to clone — and that
one copy is checked against `harness/VERSION` by `scripts/guards/version-lockstep.sh`, because
an unchecked hand-copied version goes stale at the next bump and hands every new adopter the
wrong release.

## Quick Start

You can preview or install AMH yourself, but the shortest path is to let the coding agent
already inside your repository do the work. Paste it the prompt below. The agent will ask which
install profile you want before it fills anything in.

**Supported toolchains.** AMH's scripts run with Bash 3.2 or newer. Linux distributions with
the usual GNU userland and macOS with its stock Bash and BSD userland are supported directly.
On Windows, AMH requires Git Bash (installed with Git for Windows) to be present and
discoverable by whatever process runs the scripts — which need not be the terminal you opened,
so this is a requirement about the machine rather than about which shell you launch AMH from.
Run the scripts by hand from Git Bash; native PowerShell and `cmd.exe` are not
shell-compatible execution environments for AMH. An agent that cannot find Git's bash where it
expects it may accept an explicit path: Claude Code reads `CLAUDE_CODE_GIT_BASH_PATH`, the
escape hatch for a Git installed outside its default location. Check your own agent for an
equivalent. Under the Claude Code adapter this is not a soft requirement: its command guard
refuses the call whenever the guard cannot run, so on a Windows machine without Git Bash every
shell command and subagent spawn is refused, and AMH is not usable until Git for Windows is
installed. ShellCheck is optional locally and installed
by CI. You do not need Homebrew, GNU sed, or GNU coreutils on macOS.

Open your coding agent in the repository you want to adopt AMH in, and paste this:

```text
Install the latest stable release of the Agentic Maintenance Harness (AMH) into this repository.

Run:

    git clone --depth 1 --branch amh-v18.1.0 https://github.com/faded-penguin021/AMH.git /tmp/amh
    /tmp/amh/scripts/amh-init.sh .

Once the harness has been instantiated, read `AMH-ADOPT.md` and follow it completely.
It will ask you which installation profile to use — present the options and wait for my
answer before proceeding.

Drive `scripts/ladder.sh` to green, explain any manual actions that require my attention, and
delete `AMH-ADOPT.md` once adoption is complete.

Do not invent repository information. Derive it from the repository wherever possible.
```

That is the whole adoption path. The installer lays down the default install before the agent
reads anything. The agent's first instruction in `AMH-ADOPT.md` is then to ask you which
install profile you want, before it fills in a single slot, so the archive tier lands only
on your say-so.

Prefer to drive it yourself? Run the same clone, then the installer against a path — it takes a
`--dry-run` that writes nothing:

```sh
/tmp/amh/scripts/amh-init.sh --dry-run /path/to/your-repo   # see what it would write
/tmp/amh/scripts/amh-init.sh /path/to/your-repo
```

then point your agent at `AMH-ADOPT.md` in the repo you just instantiated into.

The rest of this section is what those steps do, and you can skip it until something
surprises you.

The clone is pinned to a release tag on purpose: instantiating from a moving branch is how a
fleet ends up on versions nobody chose. The target must be a git repository, and keep the
checkout until your agent has finished — `harness/PLACEHOLDERS.md` lives there.

**What lands in your tree**, and the split is worth knowing because it is what makes upgrades
cheap:

- **Shipped scripts** are overwritten on every run. They are parameter-free — they read
  `amh.conf` at runtime — and that is exactly what makes a later upgrade a copy instead of a
  merge. Never edit them in your repo; the change you want belongs in `amh.conf`, in a
  `scripts/guards` script, or in `scripts/verify.sh` (`docs/UPGRADING.md` names the one
  exception, an owner-decided fork, and what it costs).
- **Everything else is yours**, written only when absent: the seed prose, `amh.conf`, the CI
  workflow, and the agent adapters: `.claude/settings.json` for Claude Code;
  `.codex/config.toml`, `.codex/rules/amh.rules`, and the project-scoped
  `.codex/agents/amh-rule-reviewer.toml` for Codex; `.gemini/settings.json`, four pointer skills
  under `.gemini/skills/` and `.gemini/agents/amh-rule-reviewer.md` for the Gemini CLI; and
  `.agents/hooks.json`, four pointer rules under `.agents/rules/` and
  `.agents/agents/amh-rule-reviewer.md` for Antigravity. Codex and Antigravity read the canonical
  `AGENTS.md` directly and the Gemini CLI is pointed at it by its settings file, so none of them
  needs a second constitution pointer. What each host's rails catch and miss, and which of its
  files are procedure that enforces nothing, is in this repository's `docs/RUNBOOK.md` → **Host
  rails and what they miss**. Re-running never
  clobbers a word you wrote.

**What is left over is agent work, which is why the second step is a sentence rather than an
afternoon.** The seeds arrive with `{{PLACEHOLDER}}` slots for your repo's invariants, test
commands and module map; `scripts/verify.sh` arrives without your build commands in it; the
first `scripts/ladder.sh` run is red, and says why. A tool that filled those in from nothing
would hand you a constitution that reads as finished and asserts nothing — but an agent sitting
*in your repository* can read it and fill them honestly.

So the init run installs `AMH-ADOPT.md`, a brief addressed to that agent rather than to you. It
tells the agent to ask you which install profile you want, fill the slots from your
repository, put your real commands in `scripts/verify.sh`, drive the ladder green, and then
delete the brief. It carries no checkboxes and nothing downstream reads a word of it:
the ladder is the **mechanical acceptance gate**, run in your repo, green. That green result is
necessary, not sufficient: you must still inspect whether the agent reconciled every placeholder
with the repository and removed `AMH-ADOPT.md` when adoption was complete.

```sh
cd /path/to/your-repo
scripts/ladder.sh
```

That is the check worth watching, whether your agent ran it or you did. Get it green before
your first real session — an agent's first instruction is to trust the ladder, and one that
arrives red teaches it not to.

**How much lands is your call.** `--profile standard` (the default) installs the constitution,
`docs/PROTOCOLS.md` (the procedures every session is bound by), the runbook, the state file, the
ledger, one verification command and a `.gitattributes`; `--profile full` adds the archive tier.
The brief's first instruction is to ask you which you want rather than to assume the default.
Escalating later is the same command with `--profile full` — it adds the missing file and touches
nothing you have written. (There was a smaller `light` profile before 17.0.0; it is gone,
because every constitution sends its sessions to the runbook and the ledger.)

## How it works

An agent session starts with no memory of the last one. Left alone, that produces a
recognisable set of failures: the same bug reintroduced two sessions after it was fixed; a
rule that quietly stops binding because nobody noticed the file it lived in changed; a
"verified" claim that was never run; a credential pasted into a log; a force-push over work
nobody can recover.

The harness is the accumulated answer to those, and every mechanism in it is narrow:

| Mechanism | What it is | What it prevents | Profile(s) |
|---|---|---|---|
| **Constitution** (`AGENTS.md`) | The always-loaded operating prompt: principles, protocol, invariants. | A session inventing its own process. | standard, full |
| **Working memory** (`docs/STATE.md`) | Current state, Owner queue, changelog. Size-banded with hysteresis. | Handoff by guesswork; an unbounded file nobody reads. | standard, full |
| **Permanent memory** (`docs/LEDGER.md`) | Append-only rows: what broke, why, and the generalisation. | Session N's shipped bug being rediscovered by session N+9. | standard, full |
| **Protocols** (`docs/PROTOCOLS.md`) | The procedures every session is bound by: session discipline, the review protocols, the leaked-credential incident, the acceptance ladder, working-memory compression. | A rule that binds only the sessions that happened to open the right playbook. | standard, full |
| **Runbook** (`docs/RUNBOOK.md`) | Playbooks for the recurring jobs. | Re-deriving a procedure badly, under time pressure. | standard, full |
| **The ladder** (`scripts/ladder.sh`) | One verification entrypoint, run identically by the agent and by CI. | "It passes locally" — and green-by-omission. | standard, full |
| **Rails** (`scripts/command-guard.sh`, `scripts/redact.sh`, `scripts/redact-tool-output.sh`) | A pre-execution command guard, a redaction filter that doubles as the repo's secret scan, and a post-execution hook that runs that filter over a tool result where the agent can rewrite one. | Force-pushes, `.env` reads, credentials in output. | standard, full |
| **Review protocols** | Fresh-context adversarial passes, with a no-self-review rule. | A session grading its own homework. | standard, full |
| **Archive tier** (`docs/history/`) | Frozen archive of completed plans. `docs/plans/`, for active multi-session build plans, is yours to create when you need one; no profile installs it. | Loss of historical context; inability to track and reference past decisions. | full |

Nothing in the harness consumes a self-report. A checklist an agent ticks is not evidence;
the ladder is.

### One guard for the whole machine (optional)

The command guard runs for sessions started inside a repository that adopted AMH. The worst
things it stops are not confined to a repository. An agent cleaning up a scratch folder can wipe
a whole drive, every other project on it included: the reported Windows drive wipes started
exactly that way. And a credential an agent prints is yours, whichever project printed it.
**Machine mode** runs a narrow version of the same guard for every Claude Code session on your
machine, whatever folder it was started in.

It keeps three things and nothing else:

- **the permanent deletion blocks:** the filesystem root, a home directory, a Windows drive root,
  and a `cmd /c` recursive delete written with `\"` nested quotes, the spelling behind the
  reported drive wipes;
- **the credential blocks:** reading, copying or uploading `.env`, private keys and tools' stored
  logins, dumping the environment, `gh auth token`, `git credential fill`, fetching a credential from
  a cloud's metadata service with `curl` or `wget`;
- **the guard's refusal to pass a command it could not read.**

It leaves out everything that is AMH's own process: the push rules, the forge rule, the hook-file
rule and the one-time warnings. It reads no `amh.conf` either, so a project that doesn't use AMH
doesn't get AMH's git policy. Inside an AMH repository the project guard still applies all of it.
When both copies are the same version, machine mode only repeats a block the project guard has
already given; a newer machine copy beside an older project guard can add one.

Your agent asks whether you want it at the end of adoption, and the upgrade prompt in
`docs/UPGRADING.md` checks the copy on every upgrade; neither changes anything outside the
repository without your yes. To install it yourself for Claude Code, from the release checkout
the Quick Start clones:

```bash
mkdir -p ~/.claude/hooks
```

```bash
cp /tmp/amh/scripts/command-guard.sh ~/.claude/hooks/amh-command-guard.sh.new
```

Check the staged copy before it replaces anything:

```bash
bash ~/.claude/hooks/amh-command-guard.sh.new --machine --command 'rm -rf ~'
```

It should print `BLOCKED by the AMH command guard in machine mode` and exit 2. The guard only
judges that command; it never runs it. A copy that refuses everything would pass that, so check
the other direction too:

```bash
bash ~/.claude/hooks/amh-command-guard.sh.new --machine --command 'ls'
```

It should print nothing and exit 0. Only then move it into place:

```bash
mv ~/.claude/hooks/amh-command-guard.sh.new ~/.claude/hooks/amh-command-guard.sh
```

Behind a live hook, a broken copy can refuse every shell call on the machine or pass them all
unjudged, so a copy goes in place only after it passes, and the rename swaps the file whole.

Then merge `harness/templates/configs/claude-machine-settings.json` into
`~/.claude/settings.json`: add its `PreToolUse` group under `hooks` and its entries under
`permissions.deny`, keeping everything the file already holds. If you administer Claude Code's
managed settings, the same fragment is stronger there: a project cannot override managed
settings, and `--restricted` still loads them.

Know its limits before you rely on it:

- **It is a speed bump, not containment.** Everything the guard's header lists as not caught
  gets past it: `bash -c`, interpreters, script files, `Start-Process`, `Invoke-Expression`, and
  more. In PowerShell, `Get-Content .env` and PowerShell's other file readers pass too: the guard
  does not read them, and machine mode drops the one-time `.env` warning that stops them once in
  an AMH project. A container, a VM, or a user account that cannot write the disk is containment.
- **Nothing inside a repository can see it**, so no ladder checks it. Repeat the copy, check and
  move after every AMH upgrade, or the machine copy falls behind; the upgrade prompt compares the
  two and asks before it refreshes yours.
- **Claude Code's `--safe-mode` and `--bare` skip it**, as they skip any settings hook, and
  **`--restricted` skips it** unless you installed it in managed settings.
- **It fails closed.** If the script goes missing while the hook entry stays, every shell command
  in every session is refused, so remove the hook entry before you delete the script. On Windows
  it needs Git for Windows, like the project adapter.
- **Nothing stops an agent editing `~/.claude/settings.json` itself.** The fragment denies the
  file-editing tools the installed script, not the settings file, because denying that file would
  block every legitimate settings change.
- **Only Claude Code has a fragment.** The mode reads the same hook payload as the project guard,
  so another agent with user-level pre-execution hooks could wire it too, but nobody has tested
  that.

### The host's sandbox

AMH's rails are not a security sandbox. The hosts have one of their own, and AMH asks for it
rather than replacing it:

- **Claude Code.** The `.claude/settings.json` the installer writes turns on Claude Code's shell
  sandbox: `enabled`, no retry outside it (`allowUnsandboxedCommands: false`), and no approval
  for being sandboxed (`autoAllowBashIfSandboxed: false`), so the permission prompts stay as they
  were. Every AMH rail stays; the sandbox is a layer under them. It covers Bash, PowerShell and
  Monitor commands on macOS, Linux and WSL2. It does not cover hooks (AMH's own included), the
  file and web tools, MCP servers, or, in most sessions, commands you type with `!`. The
  installer writes that file only where none exists: a repository that already has one keeps
  it unchanged, so the installer adds no `sandbox` block to it, and the 17.0.0 entry of
  `harness/CHANGELOG.md` → **Upgrading**, step 5, has the agent ask the user whether to add it.
- **Native Windows has no sandbox.** On native Windows, Claude Code runs shell commands with no
  sandbox, so the command guard and these rules are the only layers there. The guard's machine
  mode is a rail, not containment. To get the sandbox on a Windows machine, run Claude Code
  inside WSL2, with the seccomp filter installed if Windows programs must not be launchable from
  a sandboxed command.
- **It falls back with at most a warning.** Where the sandbox cannot start, as on Linux or WSL2
  without `bubblewrap` and `socat`, Claude Code runs commands unsandboxed; 2.1.325 was seen
  saying so only in a `Sandbox disabled` warning on stderr, which stops nothing. AMH leaves
  `failIfUnavailable` unset because it would stop Claude Code starting on native Windows. Add
  `bwrap socat` to `REQUIRED_TOOLS` in `amh.conf` and the session banner shows whether they are
  on `PATH` — which is not proof that the sandbox started. `bubblewrap`, `socat` and the seccomp
  filter are optional host tools; AMH itself still needs only bash, git and coreutils.
- **A project file sets defaults.** The local settings file beside it, `--settings` and managed
  settings outrank it, and `--restricted` ignores it.
- **Codex** sandboxes by default. AMH's Codex adapter sets no sandbox key, so it relies on
  Codex's default and on whatever policy you configured, and does not enforce either.
- **The Gemini CLI** runs with no sandbox by default, and AMH's adapter turns none on, because
  each sandbox it offers needs something a machine may lack: Seatbelt, a container runtime,
  gVisor, LXC or its `windows-native` one.
- **Antigravity** sandboxes terminal commands by default, but only in user or App settings: no
  file in your repository asks for it, and nothing in AMH can see whether it is on.
- **One host was probed live, and only what it showed is claimed.**
  `scripts/guards/adapter-set.sh` checks that the shipped files ask for exactly this and nothing
  looser, which is configuration validation, not a test of a running session. The live probe ran
  Claude Code 2.1.327 with `bubblewrap` 0.9.0 in a throwaway Ubuntu 24.04 container, started with
  `seccomp=unconfined` on a WSL2 kernel, twice on 2026-11-18. Inside the sandbox there:
  - each command ran in its own PID namespace;
  - a write outside the working tree was refused, after the same write had landed outside the
    sandbox;
  - writes inside the tree, writes to `TMPDIR` and a `git commit` worked;
  - the session bootstrap, the command guard's one-time advisory and the full ladder all worked;
  - in the second run, against one GitHub repository, a `git push` over HTTPS to a host nobody
    had allowed was refused in the `default` and `dontAsk` permission modes, and reached the remote
    under `bypassPermissions` or once the host was allowed (the first run's token could not reach
    that repository, so it settled nothing);
  - the shipped rules held at 279 `bwrap` arguments up to about 4,500 running processes.

  With `bwrap` hidden from `PATH`, the same command ran unsandboxed, behind the `Sandbox disabled`
  warning. The evidence is in this repository's ledger, `docs/LEDGER_D.md`, rows DD-100 and
  DD-102.
- **A linked worktree is a limit.** `.git/worktrees/` is read-only inside the sandbox, so a
  sandboxed command cannot create a linked worktree or commit in one made beforehand. Run that
  work in your own terminal.
- **Everything else is unverified.** That covers macOS, Linux outside a container and with its
  own kernel, and the Codex, Gemini CLI and Antigravity sandboxes. It covers whether a sandboxed
  command on WSL2 can launch a Windows program, and whether Claude Code's Read tool honours the
  `/proc` rails, since the probed model never called it on them. It also covers any other
  Claude Code or `bubblewrap` version.

## Who it is for

**It fits** a repository with a single human owner, maintained by agent sessions that run one
at a time, with that human in the loop for merges and for the decisions an agent is not
entitled to make. Any agent, any model vendor. It works on a solo side project as well as on
a production codebase. The install is the same either way; a small repo simply grows less
into it.

**It does not fit** — and will not be stretched to fit — multi-owner arbitration, concurrent
agent sessions on the same repo, or external-contributor PR flows. Each of those needs
machinery the harness deliberately does not define: task claims, ledger-ID allocation,
state-file merge rules. Used there without building that first, it fails in ways it gives you
no diagnostics for.

Two honest costs, before you adopt:

- **The owner has recurring work.** You merge the squash PRs, answer the Owner queue, and
  drop manual-test findings where the next session will read them. The aim is to keep that
  per-change work small. A mechanism that grows it is suspect.
- **The value is cumulative.** The ledger and the guards pay for themselves once two or more
  distinct sessions have touched the repo. On day one they are overhead.

## Grow into it

There is no smaller install to start from. The default is the documents — a constitution, the
protocols it binds every session to, a runbook, a state file and a ledger — plus a single
verification command, and that is the smallest tree in which every document the constitution
names exists. The mistake to avoid is writing every playbook, ledger row and guard on day one. What you grow is what
goes inside them, and the machinery around them.

Write playbooks into the runbook as the recurring jobs show up, not before. Write a ledger row
the first time you catch yourself re-explaining a past mistake to a fresh session. Add a guard
the first time a rule is actually violated — a botched guard that passes when it should fail is
worse than no guard, so each one lands with a fixture test proving it can fail.

Start with `scripts/verify.sh` holding nothing but your verification commands; the shipped
`ladder.sh` stays as delivered, and its guards activate on artifact presence, so the pieces your
tree does not have yet report as skipped — or warn that they checked nothing — rather than red.
Treat the first few sessions as a
shakedown: when a rule proves ambiguous, the fix is clearer prose in the same change, not
another rule.

## Reading the harness itself

If you would rather read the whole thing before deciding, `harness/dist/AMH.md` is the
harness's prose as one document — design principles, the constitution, the scaffolds. The seeds
and adapter configs it reproduces are included from the same template files `amh-init.sh`
copies, so those cannot disagree with it. The shipped scripts are described there, not
reproduced; read them in `harness/templates/scripts/`. Read the principles first: most pieces earn their keep only in combination, and
knowing why a mechanism exists is what lets you adapt it instead of cargo-culting it.

## Repo map

```
README.md            you are here
AGENTS.md            this repo's own constitution — and a worked example of one
CLAUDE.md            pointer stub for Claude Code; adapters stay thin
CONTRIBUTING.md      how to change the harness: release flow, semver policy, review bar
LICENSE              MIT
amh.conf             this repo's harness settings; the shipped scripts read it at runtime
.gitattributes       line-ending rules: the seed's, extended over the sources this repo ships
.gitignore
.claude/settings.json   Claude Code adapter: permission rails and lifecycle hooks
.codex/config.toml      Codex adapter: honest repository-local capability declaration
.codex/rules/amh.rules  Codex adapter: static command-policy rails
.codex/agents/amh-rule-reviewer.toml  Codex adapter: project-scoped rule-review lens
.gemini/settings.json   Gemini CLI adapter: AGENTS.md as context, session, guard and redaction hooks
.gemini/skills/         Gemini CLI adapter: four pointer skills, prose that enforces nothing
.gemini/agents/amh-rule-reviewer.md  Gemini CLI adapter: read-only rule-review subagent
.agents/hooks.json      Antigravity adapter: session and command-guard hooks
.agents/rules/          Antigravity adapter: four pointer rules, prose that enforces nothing
.agents/agents/amh-rule-reviewer.md  Antigravity adapter: read-only rule-review subagent
docs/
  STATE.md           working memory: current state, Owner queue, changelog
  PROTOCOLS.md       the procedures every session is bound by
  RUNBOOK.md         playbooks
  LEDGER.md          permanent memory: append-only D-NNN rows
  LEDGER_A.md        continuation volumes, capped by line count; STATE names the live one
  LEDGER_B.md
  LEDGER_C.md
  LEDGER_D.md
  UPGRADING.md       for an adopting repo moving to a newer harness version
  history/           frozen archive: completed plans and other documents retired whole
  plans/             active multi-session build plans (absent when none is active)
harness/             THE PRODUCT — what an adopter copies
  VERSION            the version this tree distributes
  CHANGELOG.md       per-release notes, each with an Upgrading section
  PLACEHOLDERS.md    every slot in the templates and what it means
  src/               the harness prose, in five files: overview, Parts 1-3, adaptation notes
  dist/AMH.md        GENERATED single-file bundle — never hand-edited
  templates/
    AMH-ADOPT.md     the adoption brief, written into an adopter's tree for their agent
    scripts/         the shipped scripts, plus their generated integrity manifest
    configs/         CI workflow plus Claude Code, Codex, Gemini CLI and Antigravity
                     adapters; substituted at init.
                     claude-machine-settings.json is the exception: the optional user-level
                     machine mode, merged into ~/.claude/settings.json only on your yes
    seed/            prose scaffolds: copied once, then yours forever
    amh.conf.example
scripts/             THE INSTANCE — this repo living under what it ships
  ladder.sh redact.sh redact-tool-output.sh command-guard.sh session-start.sh test-ladder-guards.sh
                     byte-identical copies of the shipped scripts, held by a cmp guard
  MANIFEST.sha256    their hashes, as shipped — the copy an adopter's ladder checks
  verify.sh          this repo's verification set — one of the ladder's two extension points
  bootstrap.sh       this repo's toolchain bootstrap; session-start.sh runs it in a remote session
  amh-init.sh        instantiate the harness into a target repo
  build-dist.sh      regenerate the bundle
  build-manifest.sh  regenerate the integrity manifest
  guards/            repo-local guards; the ladder runs every one it finds here
  tests/             fixtures for the repo-local guards, and the end-to-end init test
  fixtures/          stored test inputs a guard cannot generate at runtime
conformance/         behavioural scenarios for the prose rules no guard can reach
  README.md          how the lab works, and what a green run does not say
  scenarios/         each builds its own disposable repo at runtime; nothing is stored
  evaluators/        one per scenario; computes its evidence in its own process
  runners/           one concrete runner — isolate, launch, evaluate, throw away
  arms/              alternative tree shapes a scenario can be run against
  selftest.sh        deterministic, blocks CI, and says nothing about how an agent behaves
.github/
  pull_request_template.md  the headings every PR description uses
  workflows/ci.yml          the same ladder, plus portability checks a single host cannot run
  workflows/release.yml     verifies a pushed tag and publishes the bundle
```

`conformance/` is the one directory here that is neither the product nor the instance running
it: it is repo-local and never installed, which the installer end-to-end test asserts rather
than claims.

The two halves are the point. A template no repository executes is a liability, so the
reference instance runs the exact files it ships, and a guard fails the build if they ever
differ by a byte.

## Versioning and upgrades

Semver, where the number is a promise about *your* workload as an adopter rather than about
how much prose moved: **MAJOR** means a binding rule changed and you must act, **MINOR** is
additive, **PATCH** is clarification. Each release entry in `harness/CHANGELOG.md` carries an
Upgrading section that is the complete list of what to do; the procedure lives in
`docs/UPGRADING.md`.

Upgrading is not automatic, deliberately. Process that changes under you without your having
read it is worse than process one version behind.

## Contributing

Changes to the harness are governed by this repo's own `AGENTS.md`, at a bar stricter than
most: every legislation diff needs a fresh-context review pass, and the ledger row lands with
the fix. `CONTRIBUTING.md` has the details — including the list of ideas already proposed,
decided against, and not to be re-proposed without new evidence.

## License

MIT — see `LICENSE`.
