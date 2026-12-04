---

## Part 3 — Scaffolds

Seven files and one config directory. The prose scaffolds are **seeds**: copied once, then owned
by the adopting repo. The scripts are **artifacts**: copied verbatim, parameter-free, and
upgradeable — they read `amh.conf` at runtime, take repo-specific guards from
`scripts/guards/*.sh`, and take the verification set from `scripts/verify.sh`. That split is
what makes upgrading to a later harness version a mechanical copy for the scripts and a short
hand-applied list for the prose.

### 3.1 `amh.conf` — all repo-specific values in one place

<!-- amh:include harness/templates/amh.conf.example -->

### 3.2 `docs/STATE.md` — working memory (bounded, compressible)

Note the hysteresis band and the *landing* check. Size thresholds alone are Goodhart-able: a
micro-trim to just under the compression trigger passes the guard and re-arms the warning a session later.
The guard therefore also fails a change that trims the file out of warn territory but stops
inside the debounce band instead of reaching the post-action ceilings.

**The pair of post-action ceilings comprises two post-compression acceptance ceilings in two units, and a landing satisfies
both.** A byte-only check can be cleared by shaving words, while a sentence-only check can be
cleared by repunctuation that frees no space. The pair blocks those two cheap mechanical moves;
it does not decide what content stays or establish a preferred landing size. Lifecycle does:
fold a stage when it is complete, route its durable lesson, and retain everything still live.
The compression trigger and the rejection boundary stay byte-only because they classify size rather than content.

In the *rule* prose that explains these thresholds, name the `amh.conf` keys rather than
restating their values. Nothing checks such a number, and a guard for it would have to lift a
value out of a sentence — P20 points doc-fact guards at code-against-a-constant instead, and
the one prose-reading exception this harness ships (`version-lockstep.sh`) works only because
the sentence it reads has a fixed shape. So the copy and the config drift the moment a value
moves, and the reader who trusts the stale one is misled by the document meant to orient them.
The harness lowered `LEDGER_ROW_CHAR_CAP` in 5.0.0 and left three volume preambles stating the
old value, missed because they spelled it `2,000` while the search was for `2000`. An agent
does not need the number from the prose: `amh.conf` is the source, and a verdict quotes the
threshold it **turns on** — a rejection has to say what it rejected against.

**A verdict that rejects nothing should quote nothing, and this is the harder half.** A green
rung reporting "8 KB (compression trigger 14 KB)" or "checked 2 rows against `LEDGER_ROW_CHAR_CAP`=800"
puts the limit in front of the agent who is about to write against it, every clean run, and the
limit is what gets optimized toward: the reported instances shaved a state file to seven bytes
under its ceiling and drafted 828-byte ledger rows to trim them to just fit, one of them having
copied "the cap is a maximum, not a target" into its own preamble by hand in the same session.
Prose loses to salience, so the harness removed the anchor rather than adding another clause —
print the measurement, print the headroom, name the threshold when a verdict depends on it.
Prefer removing an anchor to adding a countermeasure: a second threshold to warn on (a
top-decile band, say) is a second number to hug. Know the limit of that removal, which 8.0.0
found by watching it fail: the session builds its own draft and measures it against a cap it
read from `amh.conf`, so the anchor survives in the one place no change to a rung's output can
reach. What reached it was giving the cap a second unit, so that no single-measure trick satisfies it. And check what your rungs actually print before
you promise a reader they can rely on it — the value a passing run never shows is one they must
read from `amh.conf`, which since 8.0.0 is every threshold rather than the post-action ceilings
alone.

Four kinds of restatement stay legitimate, and saying so keeps the rule from being read as a
ban on ever writing a number: a **worked example** for an adopter choosing values (the previous
paragraph is one), a **historical statement** of what a threshold was at some past moment, a
**script default** sitting beside the code that uses it, and a **self-contained fixture** with
no `amh.conf` to be authoritative. What the rule forbids is a live rule-statement asserting a
value it is not the source of.

**The size rule has a content rule beside it, and the scaffold is where an adopter meets it.**
`Current state` holds what stays true of the checked-out tree until a repository change alters it;
it does not cache world-controlled status — merged, tagged, released, PR and CI state,
deployments, remote branches, forge settings — which changes with no change to the tree and is
therefore stale as written. Where a live probe computes such a fact, the file points at the probe
rather than storing its last answer; where the resolution is an external action, it is an
Owner-queue item; where a session cannot inspect the setting, the file states the expectation
without claiming an observation. A past external fact may stay as a historical observation, scoped
in the sentence to when it was observed — prose, not a metadata schema. Prose-only throughout: the
discriminator is meaning, so no guard judges it, and the seed says so where the writer reads.

Say in the file itself that both values are **acceptance ceilings, not targets**. There is no
reward for retaining text because space remains, no preferred landing size, and no need to add,
preserve or reshape content to approach either ceiling. A substantially smaller state file is
equally successful — and often better — when it retains everything live. The pair is still not
proof against gaming: no guard can tell a correct lifecycle fold from a file gutted in the wrong
places, so the content rule remains prose.

Both ledger controls are rejection boundaries for unusually long new rows, never desired
sizes. Write the smallest self-contained durable lesson first; one or two sentences are
preferable when sufficient. `LEDGER_ROW_SENTENCE_CAP` discourages word-by-word shaving, while
`LEDGER_ROW_CHAR_CAP` catches pathologically dense sentences. Approaching either boundary is
evidence that the material probably contains narrative or multiple lessons: split it, reduce it
to the durable conclusion, or route the narrative to history with a concise pointer.

The landing check judges the shrink's *size* as well as where it lands, which is why
`STATE_EDIT_DELTA_BYTES` exists. Its first form treated every byte lost above the compression trigger as a
compression pass in progress, and that reading fails a three-byte typo fix: go to the post-action ceilings or
revert the correction, both worse than the typo. So a shrink smaller than the delta and still
above the cap is an ordinary edit and is allowed, with the size warning left armed; one that
reaches the delta is a compression pass and must land on the post-action ceilings. Set the delta in the empty
gap between the two populations — no ordinary edit runs to a kilobyte, no real compression pass
comes in under several. Widen the *delta* if your file is unusual; never widen the *band*, which
is the hole the landing check was built for.

The delta stays byte-only while the post-action ceilings beside it is a pair, and that is the rule rather than
an oversight: the paired ceilings reject two cheap mechanical landings, while the delta merely
classifies a shrink that already happened.

<!-- amh:include harness/templates/seed/docs/STATE.md -->

### 3.3 `docs/PROTOCOLS.md` and `docs/RUNBOOK.md` — what binds every session, and the playbooks

The two are one split, made so that the constitution's mandatory reads are a short, stable
document rather than the whole runbook: `docs/PROTOCOLS.md` holds the procedures every session
is bound by whatever its task — session discipline, the adversarial and rule-review protocols,
the leaked-credential incident, the acceptance ladder and working-memory compression — and
changes only under the rule-review protocol; `docs/RUNBOOK.md` holds the module map, the
change-type playbooks and CI triage, which adapt with the work and route into the first.

<!-- amh:include harness/templates/seed/docs/PROTOCOLS.md -->

<!-- amh:include harness/templates/seed/docs/RUNBOOK.md -->

### 3.4 `docs/LEDGER.md` — permanent memory (append-only, rolling files)

<!-- amh:include harness/templates/seed/docs/LEDGER.md -->

### 3.5 `scripts/ladder.sh` — the one verification entrypoint

One bash script, run by both the agent and CI. Structure: fast guards (seconds, no build), then
`--guards-only` exits, then the full verification set via `scripts/verify.sh`.

The guards it ships with:

- **State length (hysteresis)** — quiet below the warn line; over it, warn with the deep
  compress-to target in the message; fail over the rejection boundary. Never make the warn line the
  compression target: the gap between them is the debounce. Plus the landing check described
  above, which supplies the state the size thresholds lack by comparing against the committed
  size (working tree vs HEAD, falling back to HEAD~1 for a just-committed trim). It fires only
  on a shrink from above the warn line, so growth and sub-warn edits never trip it, and it names
  the branch it took in every outcome — an unfinished pass and an ordinary edit above the cap
  look identical in the size alone, so saying which one it decided is half the guard.
- **State structure** — fail if a required section header is missing (an over-compression
  tripwire) or if it survives with no body under it; warn if the Owner-queue header vanished
  (data loss for the human). And fail on ANY repeated `## ` heading, required or not: a botched
  scripted edit duplicates the document rather than deleting from it, and every other check here
  passes a duplicate — bytes grew, which is allowed, and existence was satisfied twice over.
  Ask the question of the document, not of the configured list, or you close the one heading
  that broke and leave the class open.
- **Owner-queue items** — fail a new or changed queue item past a sentence or byte boundary,
  splitting the section at a configured item marker so that every body line, the text before
  the first item included, counts toward some item. The baseline is the committed file, or its
  parent when the file is committed as it stands, and a marker's own text is cut from an item's
  identity so renumbering a list changes nothing. The same section count rides on every
  ceiling failure of the length guard: how much the protected sections hold, and, when they
  alone fill a ceiling, that the relief is the owner's — inside the failure, never as a warning.
- **Ledger rollover** — warn approaching the line cap; fail when the live file's LAST row
  *starts* past the cap. The final row may overflow; the next belongs in the next file, and the
  failure NAMES that file — file name and row prefix both, computed by an odometer over A–Z
  with carry (`Z`→`AA`, `AZ`→`BA`, `ZZ`→`AAA`), because a lookup table is the thing that has a
  last entry and the scheme's old one ended at Z. The same carry rule answers *which file is
  live*: the volumes are a **chain** walked from the base volume, and the walk stops at the
  first missing link. Membership is reachability, not spelling — a name-shaped rule (last glob
  match, or the greatest `[A-Z]+` suffix) can be satisfied by a file that belongs to no chain,
  and then the rung measures a file nobody writes to while printing `ok`. Anything volume-shaped
  the walk does not reach is named in a warning rather than ignored, and a missing base volume
  is a failure rather than a `skip`, because both of those otherwise read exactly like a pass.
- **Citation integrity** — grep the source trees (code and workflows, NOT docs, and not the
  guard's own fixture suite, which carries synthetic and harness-internal IDs by design and is
  what the shipped `amh.conf` excludes) for `D[A-Z]*-\d+` **as a whole word** — any number of
  volume letters, so a `DAA-001` citation is checked rather than silently unseen. Both halves
  matter: unanchored, that pattern matches inside longer words and reports ids that exist
  nowhere. Whole-word matching also closes the same trap one letter down, where an `XL-003` in
  a fixture read as a citation to `L-003`. The price is that a standalone token of that shape
  in your code — `DEBUG-2` and the like — now reads as an unresolved citation. Rows are read
  from the volume chain, never from every file whose name starts with the basename, so the two
  guards cannot disagree about what a volume is. The other shipped scripts stay in
  scope and need no exemption: they name the harness's own rows as `AMH ledger row DNNN`,
  deliberately not a citation, because those rows are ours and can never resolve in your ledger
  — written as citations they failed an adopter's first ladder run. The rail scripts and the
  ladder say so in their headers; do not "fix" them back, and do not narrow the fixture-suite
  exclusion to match this paragraph, or you inherit its synthetic IDs. Then:
  every citation must resolve to a row in the file its prefix names; no duplicate row
  numbers; `[cited]` markers must match the citation set in both directions.
- **Poison-token scan** — fixed strings that must never reach a commit message (CI-skip tokens
  a squash merge would fold onto the default branch), scanned over `origin/<default>..HEAD`
  before push. Because force-push is forbidden, a pushed mistake is permanent until merge.
- **Git author identity** — `%ae` and `%ce` over the same `origin/<default>..HEAD` window, in
  two unequal halves. Zero-config: fail on the identities git invents when nothing was
  configured (`root@host`, `…@localhost`, `…@host.local`, `(none)`, no `@` at all). These are
  machine names rather than addresses, which is why that half needs no list of who may commit
  — but its false-positive surface is small, not empty, and claiming empty would be the
  false-coverage move this document warns about elsewhere: `.local` is a real Active Directory
  and mDNS suffix, and a build account can legitimately be `root@` a real domain. Opt-in:
  `AUTHOR_EMAIL_ALLOW`, an extended regex matched against the whole address and **empty by
  default in the script** — a rung that needed a new `amh.conf` key would turn every existing
  adopter's ladder red until they hand-edited a file they were told they own. **Consult the
  allowlist FIRST**, so a named address is admitted whatever shape it has: that is what keeps
  the zero-config half from being a dead end an adopter can only escape by editing a shipped
  script, and its price is that a permissive pattern switches that half off. Do not use the
  repo's own history as the allowlist: a first-time contributor and a misconfigured one are
  indistinguishable, so it fails every commit of a new branch. Both fields, because a rebase
  rewrites the committer while the author survives. Not the forge's test merge: GitHub's
  pull-request CI checks out the branch merged into the default, HEAD detached, authored from the
  forge account — no amend reaches it and it is not what lands, so judging it fails a clean
  branch with a remedy that cannot work. When HEAD has exactly two parents, the first is already
  in the base, and no local or `origin/` branch points at it, judge `origin/<default>..HEAD^2`
  instead and say so in a line that is not a verdict. Each condition narrows, so a single-parent
  commit, a merge on a branch, a branch tip checked out detached, the base merged into a branch
  and an octopus are still judged; the cost is a hand-made detached merge into the base, which
  that run does not check. One arm and one message per shape, or a
  single fixture covers the lot and the other patterns can be deleted green. And say in the
  guard what it cannot do — it cannot tell a personal address from a work one, and prose that
  implies otherwise is what stops the next reader checking by hand.
- **Secret-shape tree scan** — fail if redacting any tracked or untracked text file with the
  `redact.sh` filter would change it. The scan IS the filter, so it is drift-free by
  construction. Report value-free (file and position, never the match — and test that
  property: a diagnostic that regresses to printing the line defeats the point). Pass the file
  list NUL-separated; a word-split list silently skips names with spaces or non-ASCII
  characters, which is a blocker-class hole. Text files only — binaries ride on the server-side
  push-protection layer, which fires at push; this guard is the earlier, commit-time net. One
  consequence: any fixture token in the tree must be runtime-generated, never a stored literal.
  **`redact.sh` is a hard dependency of this guard, not an optional one**: it IS the scan, so
  its absence FAILS the ladder rather than skipping, and the smallest-useful-subset path may
  not drop it while keeping this rung. Neither may its file mode decide anything — run it
  through `bash`, and prove it still works on a generated token before trusting its silence. A
  filter that is missing, empty, truncating or pass-through otherwise reports every file clean,
  which is the same hole as having no scan while looking greener than one.
- **Rail self-tests** — every mechanical rail script carries its own fixture self-test and the
  ladder runs it, so a silently regressed pattern fails the build instead of passing quietly.
  The command guard's matrix asserts both directions: forbidden commands block, and the known
  false-positive classes (quoted text naming a forbidden command; prose naming a forbidden
  path) stay allowed.
- **Shipped-script integrity** — hash every shipped script against `scripts/MANIFEST.sha256`,
  the manifest generated at release and installed beside them. It answers a question no other
  rung can: are these still the bytes the harness shipped? A local edit to a shipped script is
  invisible while it works and turns the next upgrade from a copy into a merge, so the rung
  names the file and the three places a local change actually belongs. Ship the manifest **in
  the same directory as the scripts**, so copying the directory keeps them together — an
  upgrade that took the scripts and left the manifest reports every new script as edited.
  Absence is never a failure: an adopter upgrading by hand may have no manifest, and a rung
  that failed on that would bill the person it broke (the fix-requires-the-victim shape). Make
  it a **warn** rather than a skip, though — deleting the manifest is also the honest way to
  live with a deliberate local patch, so it is the one off-switch someone reaches on purpose,
  and the state a guard is switched off in must never be the quietest line the ladder prints.
  A missing hashing tool warns for a different reason: that is the machine, not the subject.
  An empty or unparseable manifest FAILS — a green earned by a file with nothing in it is the
  one verdict this rung may never give — and so does a manifest that does not cover the ladder
  itself, since that one entry's removal excuses the file that decides whether anything else is
  excused. **State the residue instead of overclaiming:** removing any OTHER line excuses that
  script, visible only as a lower count, and nothing inside a script can notice that the script
  was deleted from the ladder. The manifest is `sha256sum -c`-compatible so that a reader who
  wants none of this can check it by hand.
- **Claude adapter shell pin** — where `.claude/settings.json` exists, every entry whose command
  names one of the harness's three hook scripts must carry exactly `"shell": "bash"`; where it does not, the rung
  prints a `skip` and nothing else, so a repository on another agent pays nothing for it. The pin
  is a hand step in the one file an agent may be refused permission to edit, and an unpinned hook
  on Windows can be handed to the file association, which runs it detached and reports success,
  so a guard's deny becomes an allow with nothing saying so. Judge only the harness's own hooks —
  what shell an adopter's own hooks need is theirs to say — and find them by script file name, so
  a respelled path is still one; an adopter's entry that merely mentions such a name is judged
  too, which is the safe direction. Read the file without a JSON parser and without regard to
  layout: a hook entry is a flat object, a key follows a `{` or a `,`, JSON keeps the LAST of two
  equal keys, and the population of harness commands is counted separately and reconciled, so an
  entry the reader cannot reach is reported unverified rather than passed, and a file naming no
  harness hook at all warns that it checked nothing.
- **Repo-local guards** — `scripts/guards/*.sh`, the extension point that keeps this script
  repo-agnostic. Domain rules live there: a store changelog length cap (mind the unit — a
  "500 character" limit is codepoints, and `wc -c` overcounts multibyte text), a
  version-monotonicity check, a falsifiable doc-fact tripwire (P20). Three verdicts are
  available: exit 0 passes, exit 2 whose output BEGINS with `WARN ` warns — counted in the
  ladder's warning total, green either way — and any other non-zero fails. Reach for the
  warning when the rule is usually right but a legitimate exception may exist that nobody has
  enumerated yet; failing closed on one of those teaches the adopter to delete the guard
  rather than read it. The marker is required because a bare exit 2 is ambiguous — bash exits 2
  on a syntax error, `grep` and `diff` on trouble — and a guard that stopped parsing must not
  report as a mild opinion. Two boundaries worth knowing: the marker is matched against the
  guard's merged stdout and stderr, and the three-verdict contract belongs to the ladder, so a
  CI step calling a guard directly still reads any non-zero as failure.
- **Local-only advisories (WARN, skipped in CI)** — a checkpoint tripwire (code changed versus
  the default branch but the state file is not in the diff, so the changelog line is probably
  missing); a stale-branch tripwire classified mechanically with the P13 test-merge; a
  plan-orphan tripwire (a file under `docs/plans/` whose name appears nowhere in the state file,
  meaning a finished or pivoted plan missed its archive-or-delete step); and a rule-review
  tripwire on the uncommitted diff. The state file and the ledgers are deliberately excluded
  from that last one: they change in nearly every unit, and warn fatigue kills tripwires.

Plus `scripts/test-ladder-guards.sh`: a fixture-based regression suite for the guards
themselves, synthesising tiny repos and asserting each guard's pass, warn and fail behaviour.
Run it in CI and whenever a guard changes — and before believing a new fixture, break the guard
deliberately and confirm the fixture goes red. A fixture that passes against the broken code is
a false sense of protection, which is worse than none.

**Bootstrap the ladder as nothing but the verification commands.** Guards accrete one at a
time, each earning its place after a real violation, and each landing with a fixture test in
the same change.

### 3.6 `scripts/verify.sh` — the verification set (yours)

<!-- amh:include harness/templates/seed/scripts/verify.sh -->

### 3.7 `scripts/session-start.sh` — session bootstrap

Agent-neutral and idempotent (P14). It self-locates the repo root from its own path and keys
remote-only steps off an explicit neutral flag, never one agent's environment variables. Each
agent's adapter lives in its own dot-dir and stays THIN — wiring only, no logic. A new agent's
adapter must invoke the bootstrap at session start (or the instructions file tells hook-less
agents to run it manually), mirror the deny rails below if the agent supports permission rules,
honour the one-session-one-branch rule, and add its permission-config file to the rule-review
tripwire list. Everything behavioural stays in the shared constitution and scripts, so
switching agents rewrites nothing. A host whose session hook must answer in JSON gets the same
banner as one escaped string: `--json=additional-context` (the Gemini CLI) and
`--json=inject-steps` (Antigravity), named by the field they fill rather than by host. A bare run
stays plain text.

It also states, once per session and only where it is true, what the default branch's history
is NOT. Under a squash-merge train the default branch's log is a list of merges rather than a
record of how anything was decided, so `git log` there answers "why is this like this?" with
something plausible and wrong; the memory tiers are the history (P2). Say it in the banner,
gated on the repo's merge mode — under branch-per-change the same sentence is false. A
pre-execution warning on the command itself is the wrong layer: the rail is binary, the command
is correct nearly every time (two ladder rungs run it), and the mistake is the generalisation
rather than the command.

It also says when the state file the session is about to read is not the newest one. A unit
finished in another worktree and pushed with a `<local>:<remote>` refspec moves the remote branch
and leaves this checkout's branch behind, so the next session acts on a plan that has already
moved on. For a HEAD with commits of its own the banner lists each branch, remote-tracking ref or
detached worktree that builds on it and changes the state file since: ancestry plus that one
file, and never this branch's name, because that push spells the same branch two ways. The state
file is the discriminator because a dependency bot never edits it and every unit does. A HEAD with
no commits of its own is an ancestor of every branch cut since, and a sibling unit edits the
state file exactly as a continuation does; which one carries a train is the owner's to say, so
there the banner judges the default branch alone and says the rest was not judged. It reads refs
as last fetched without fetching anything, hedges a shallow clone's empty answer, and reports
"could not look" as its own outcome rather than as "nothing" (P3's three answers). It misses a
continuation that was rebased, or cut from a newer commit than HEAD.

### 3.8 Permission rails — the adapter layer

- **Allow:** the ladder, the setup, warm-up and bootstrap scripts, the build tool.
  Verification must never stall on a permission prompt.
- **Deny (hard rails):** `git push --force` in all spellings; any push targeting the default
  branch directly; environment and secret dumps in the spellings a deny rule can express —
  `env`, `printenv`, the builtin dump forms (`set`, `export -p`, `declare -x`), reads of
  `.env`-style files and of `/proc/<pid>/environ` (on Claude Code with its sandbox on, only in
  a spelling that may reach nothing: see that adapter's comment), and reads of private keys under their
  conventional names (`id_rsa` and its siblings — never the `.pub` half, which is meant to be
  read). Stop at names with no benign population: `.pem` and `.key` are container extensions
  rather than secret markers, so a rule denying them denies reading a public certificate, and
  a rail that blocks ordinary work gets switched off rather than narrowed. Deny rules match command *strings*
  (exactly or by prefix, depending on the agent), so they reach what you can enumerate and
  nothing else: a variable expansion inside `echo`, or a `<` redirection, is invisible to
  them. That residue is the pre-execution guard's job, below. Two cautions from live use:
  write each rule so it cannot swallow ordinary usage the guard itself permits (`declare -x`
  as an exact match denies the dump; as a prefix it also denies `declare -x MY_FLAG=1`), and
  never let this list imply coverage the layers do not have. Prose forbids it; the permission
  layer *enforces* what it can spell. An agent without
  permission-rule support still inherits the prose rule — the rails are defence in depth, not
  the only copy of the policy.
- **Instructive pre-execution guard** (where the agent supports pre-tool-use hooks): wire the
  agent-neutral `scripts/command-guard.sh` so every shell command is checked against the hard
  rails before it runs, and a violation is blocked with a reason naming the rule and the
  correct alternative (Claude Code and Codex: a Bash PreToolUse hook; the Gemini CLI: a
  `BeforeTool` hook on `run_shell_command`; in all three, exit 2 plus stderr becomes the reason
  shown to the model. Antigravity: a `PreToolUse` hook on `run_command`, answered with a JSON
  `decision` on stdout, since that host documents no exit-code contract). This is the layer that
  makes rails *self-correcting*; the static deny list stays beneath it as the second net. Follow the P13 pattern rules: leading-command
  matching, mistake-not-evasion threat model, fail open on malformed input — but never on the
  guard's own failure to parse, which is not an odd command and must not be reported as a clean
  one (P3's three answers) — and a self-test run by the ladder. Wire it so the guard's OWN
  failure cannot pass silently either: anchor every hook path at the project root and run the script through its
  interpreter rather than by path, because an agent may run hooks
  in the session's current directory and a relative path then goes missing after the first
  `cd`, and where the agent can refuse the call when a hook fails, declare it (Claude Code:
  `"onFailure": "block"` on both PreToolUse hooks) — by default a crash, a timeout or a missing
  script is a non-blocking error and the command runs unjudged. On Windows that refusal is what
  a host without Git Bash meets on every call, so the adapter must say AMH needs Git for
  Windows where the refusal shows it (the Claude adapter's trailing command comment). Where a
  host runs one command string through a different shell per platform (Antigravity: `cmd /c`
  on Windows, `sh -c` elsewhere), write it with no syntax of either shell, as that adapter's
  one-off git alias does, since a command one of them cannot parse can end with no answer,
  which that host reads as allow. Where the
  host documents no such declaration, say that a broken guard may switch the rail off unseen:
  the Gemini CLI documents its hooks as fail-open, and Antigravity documents no failure contract
  at all. Two
  honesty obligations come with it. The guard's header carries a consolidated
  **what this guard does NOT catch** block — interpreters outside its enumerated reader list,
  wrappers, constructed commands, heredocs, window limits — because a rail whose limits are
  only discoverable by reading its scanners will be mistaken for a vault. And an agent with no
  pre-execution hook has **no command rail at all**: the script is then one nobody calls, and
  the prose is the only layer — except at the push, where the git-native pre-push rail (P13)
  is invoked by git, not by the agent, wherever it was installed. Nothing can detect that state
  for the agent — distinguishing a
  hook invocation from a manual one requires vendor-specific environment variables the harness
  will not assume — so it is stated in the constitution rather than warned about at boot.
- **Machine mode** (optional, where the agent reads a user-level settings file): the same
  `scripts/command-guard.sh`, copied once to a fixed user-level path and wired with `--machine`
  from that file, so that every session on the machine meets the two rails whose damage no
  project contains. One is a deletion of the filesystem root, a home directory or a Windows drive
  root, or a `cmd /c` recursive deletion with `\"` nested quotes; the other is a credential read
  or print. The reported drive wipes ran in scratch folders and took whole drives, which a
  project-scoped rail never sees (**DD-063**). It keeps those two and the guard's refusals to pass
  a command it could not read, and drops everything that is a project's process: the push and
  forge rails, the hook-file rail, every one-time advisory, and `amh.conf`. An advisory's state
  is keyed by the script's location rather than the project, so a single shared copy would let a
  rerun in one project clear the same command in all of them; machine mode keeps none and writes
  nothing. Its verdicts are a subset of the project guard's at the same version, so inside an AMH
  repository it only repeats a refusal. `harness/templates/configs/claude-machine-settings.json`
  is the Claude Code fragment, merged into the user's settings only on their yes and never by the installer.
  Two limits to state with it: nothing inside a repository can see a user-level hook, so no ladder
  checks the copy's version; and a host mode that skips settings hooks skips this one too. It is
  a speed bump on two mistakes in every project, not containment.
- **Subagent-spawn speed bump** (where the agent's pre-tool-use hooks match on tool NAME): wire
  `scripts/command-guard.sh --pre-task` to the spawn tool (Claude Code: a `Task` matcher) so a
  subagent spawn is stopped once with the one-blocking-reviewer rule as its reason, and proceeds
  on the rerun. The rule against fanning out was prose at the point of temptation for two
  releases and a session still spawned three at once, which is what earned this layer
  (**DC-012**). It advises EVERY spawn rather than only a session's first: the guarded failure is
  a burst, so a one-shot would be spent at the moment it was needed, and each spawn that proceeds
  is recorded (`--spawn-report`, which the ladder prints). Note what it is honest about: a
  pre-spawn hook never observes liveness, so it can report a count and a rate but **cannot** say
  two spawns overlapped, and neither its reason text nor that line claims otherwise — describing
  the count as a concurrency check would be the false-enforcement class, and nothing may read it
  as evidence a rule was honoured. The entry point reads no field of the payload, so the vendor
  coupling stays in the adapter and a host that spells the spawn differently points at the same
  flag.
- **Output redaction** (where supported): if the agent exposes an output-filter hook, pipe tool
  and terminal output through `scripts/redact.sh` so known token shapes are scrubbed before
  they reach the context window. Claude Code can replace a result in place. Codex cannot
  currently rewrite one, but its `PostToolUse` hook can block delivery of the original and
  substitute model feedback; the Codex adapter uses that path only after redaction, with the
  cost that the completed tool looks failed and a structured result becomes JSON text. The Gemini
  CLI's `AfterTool` hook answers `deny` with a reason that the host documents as replacing the
  result the model reads, and the Gemini CLI adapter sends the filtered text there, again only
  after a redaction. Antigravity's `PostToolUse` hook sees no tool output and can answer only
  `{}`, so that adapter has no output redaction.
  `scripts/redact-tool-output.sh` handles the three contracts that exist. **Filter the string
  LEAVES of the response the host actually handed you, and rebuild it in place** — never
  reconstruct what you believe that tool returns. A replacement
  that misses the tool's own schema is discarded as a non-blocking error and the original output
  is used, so the rail reads as wired while doing nothing, and the whole layer is fail-open by
  the host's design. Filtering the SERIALISED response instead is the trap: a private key inside
  one JSON string has its newlines written as escapes, so the block filter's range stage never
  opens and only the marker is replaced — a marker printed over a live value, which P17 calls
  worse than no class at all. State explicitly in the adapter which layers it actually provides
  — rails, redaction, or prose-only — and state each layer's bounds with it: a redaction hook
  sees successful tool calls only, cannot unsay what the tool already wrote to the transcript,
  and catches the enumerated shapes and nothing else.
- **The host's own sandbox** (where the host has one): a layer under every rail above, never a
  replacement for one. The Claude Code adapter turns on Claude Code's shell sandbox in the
  project file with no retry outside it and no approval for being sandboxed, so the prompts stay
  as they were. Three bounds go with it. Native Windows has none, by the owner's choice, so the
  command guard and the prose are the only layers there. Where it cannot start, on Linux or WSL2
  without `bubblewrap` and `socat`, the host runs commands unsandboxed with at most a warning, because
  failing instead would stop Claude Code starting on native Windows. And a project file sets
  defaults that a local, `--settings` or managed file outranks. The Codex adapter pins no sandbox
  key and relies on Codex's default, since a pinned key could collide with the user's own
  permission profile. The Gemini CLI adapter pins none either: that host's sandbox is off by
  default and each provider it documents needs something a machine may lack — Seatbelt, a
  container runtime, gVisor, LXC or its `windows-native` one — so a pinned one could break a
  session. Antigravity's terminal sandbox is on by default but is set only in user or App
  settings, so no repository file can ask for it or see it. A guard can validate what the
  shipped files ask for; whether a sandbox started and enforced anything is a live probe, and no
  file proves it.
- **Procedure surfaces** (where the host has skills, rules or subagents): pointers, never rails.
  A host may offer surfaces that put text in front of the model rather than run a check: skills
  whose body loads on demand, rules, workflows, subagents with a fresh context. The Gemini CLI
  and Antigravity adapters use them for the session-time entry points only — the session start,
  the acceptance ladder, the rule review and what an adapter must wire — and for a read-only
  rule-review subagent like Codex's. Each pointer file names one binding section by its exact
  heading and restates none of it, because a copy drifts from its source and moving a live rule
  out of its document is repeal, and each says it is prose and enforces nothing. The reviewer
  carries the rule-review lens itself and no shell or write tool. An adapter's list of the layers
  it provides never counts any of them as a rail.
- **Server-side:** the owner mirrors the hardest rails at the host — branch protection on the
  default branch (PRs required; force-push and deletion blocked) and secret-scanning push
  protection. The adapter's deny rules bind only agents that load them; the server binds every
  actor.

A worked adapter, for Claude Code:

<!-- amh:include harness/templates/configs/claude-settings.json -->

A worked adapter, for Codex (lifecycle hooks plus the static lower command-policy layer):

<!-- amh:include harness/templates/configs/codex-config.toml -->

<!-- amh:include harness/templates/configs/codex-amh.rules -->

Two more adapters ship as templates and are not reproduced here: the Gemini CLI's
(`harness/templates/configs/gemini-settings.json` with its hooks, plus pointer skills under
`gemini-skills/` and a reviewer under `gemini-agents/`) and Antigravity's
(`harness/templates/configs/antigravity-hooks.json`, plus pointer rules under
`antigravity-rules/` and a reviewer under `antigravity-agents/`). Antigravity's hooks file
carries no comment, because that host documents no comment key and rejects at load time a hook
configuration that could never run, and the Gemini CLI's settings file carries none either. So
each of these two adapters states its layers and their gaps in its host-rails pointer, which is
prose and which the adopter's tree keeps. The AMH repository states
each host's rails, gaps and unverified behaviour in full in
`docs/RUNBOOK.md` → **Host rails and what they miss**.

### 3.9 CI — invoking the same entrypoint

<!-- amh:include harness/templates/configs/ci.yml -->

### 3.10 The adoption brief — the instantiation work, addressed to the agent

Instantiating is mostly work a tool cannot do: the seeds carry slots only this repository can
fill, the verification set is a stub, and how much of the harness a repo should adopt is the
owner's call. That work is nobody's idea of a good use of the owner's evening, and it is
exactly what an agent sitting in the codebase is good at.

So the installer writes one more file into the adopting tree — `AMH-ADOPT.md`, addressed to
the agent rather than to the human. It asks the owner how much of the harness they want,
fills the slots from the repository itself, writes the real build and test commands into
`scripts/verify.sh`, drives the ladder green, and ends by telling the agent to delete it.
Adoption then costs the owner two commands and one sentence: *read the brief and follow it*.

Three properties keep it honest, and each is a rule the harness states elsewhere applied to
its own front door. It is written **only on a fresh install**, because a document that tells
you to adopt a harness you have run for a year is noise — an upgrade never re-issues it. It
carries **no checklist**: the brief says outright that reporting a completed step is worth
nothing, since no gate consumes such a claim (P3). And it is explicit about the limit of its
own acceptance test — a fresh tree has no repo-local guards, so a green ladder does **not**
prove the placeholders were filled, and the brief says to grep for them by hand rather than
implying a check that does not exist.

<!-- amh:include harness/templates/AMH-ADOPT.md -->
