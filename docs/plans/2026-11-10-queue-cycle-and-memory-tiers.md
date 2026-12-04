# PLAN — the Owner-queue cycle, working-memory pressure, and what the principles leave unsaid

> **Status: rev 4, 2026-12-03: M1 done and folded; every unit M1 advises is approved (§2, item
> 2; DD-130), and M8b, M8d and M9 are dropped on its advice (§9; DD-138). M2, the measurement,
> is done (DD-139), M3, the finding triage (DD-140, DD-141), M3b, the retirement trigger
> (DD-142), M4, the queue-item bound (DD-143), M4b, the queue's triage (DD-144), M5a, the
> headline-first ledger search (DD-145), M5b, the rollover boundary (DD-146, DD-147), M6,
> the list of checks that can end without a verdict, which appended M6a, M6b and M6c (DD-148),
> M6a, the new-row rung's verdicts (DD-149), M6b, the ladder's other silent ends, which
> appended M6d (DD-150), M6c, the two repo-local guards (DD-151), M6d, the CRLF count,
> which appended M6e (DD-152), M6e, the CRLF readings M6d left (DD-154), M8a, P3's rule on
> false enforcement claims (DD-153), M7, P2's context window (DD-155), and M8c, P3's three
> answers (DD-156). Every unit is done or dropped, so the plan is finished: the closing triage
> left its dropped units and §7's findings as ledger rows (DD-147, DD-157 to DD-160).**
> Rev 1 was committed on 2026-11-10 (M0). Rev 2 added the owner's points of 2026-11-26 (§1, items 5 to 8), §3.2, M3b
> and M4b. Rev 3 recorded the owner's answers in §2. Rev 4 folds M1's review: §3.3 re-takes the
> figures, §4.1 tests §4 against the queue's history, and §9 has a row per finding.
> **Every measurement in §3 is re-taken when the unit that acts on it starts.** Every unit is
> run by the plan runner on `session/windows-suite-fix` while the owner is away, and Gemini 4
> Carbon decides each fork, never the owner (§2, items 12 and 13; DD-137). **Do not archive or
> delete this file in any unit**: the runner reads each unit's done marker here. The last unit's
> commit marks it finished on its `docs/STATE.md` line, and the next session that commits on this
> branch retires it (`docs/PROTOCOLS.md` → **Session discipline** 5).

The plan is provisional while it is live. Its durable outcomes go to Changelog lines and ledger
rows. Code cites ledger rows and never this file, and no ledger row may cite this file's path.
When the work is done, archive this file to `docs/history/` or delete it (`docs/PROTOCOLS.md` →
**Session discipline** 5).

Unit names carry an `M` prefix (for *memory*), distinct from the `S`, `N`, `G` and `B` units of
the four other live plans and the `H`, `A` and `T` units of archived ones.

## 1. Where this came from, and what it leaves out

The owner asked on 2026-11-10 for a read of AMH outside the command guard: gaps, whether the
ROM/RAM/disk/tape analogy earns its place, what to consolidate or add, and which machinery is
justified. The read was reported in chat. The owner then asked for this plan and added three
things, which Part A is built on:

1. **Reported by the owner, not seen by this session:** in a downstream repository, Decided
   non-items was moved out of the state file into a separate file in order to meet the size
   limits.
2. **Not counting the Owner queue toward the size limits can be gamed:** an agent can move
   material into the queue to avoid a compression that is warranted. The chat report had
   recommended that exemption. It is withdrawn (§5, M4).
3. **The work cycles:** finishing a plan and working through its units adds items to the Owner
   queue, those items need a plan, and so on.
4. **The queue is the owner's backlog, not a list of demands** (owner, 2026-11-10): "A queue
   exists for me to decide at an opportune time. Not a bureaucracy that dictates what I must do,
   it's what I choose to do and when i choose to." So the defect §4 describes is not that items
   wait. It is that waiting items are charged to working memory, and that sessions open new ones
   faster than any owner pace would close them.

On 2026-11-26 the owner called the queue "out of hand" and added four more points:

5. **Keeping the queue outside what the state file's sizing can act on was a mistake, and it
   made the problem worse.** Measured (§3.2): the size rung counts every byte of the queue, as
   rev 1 found. What the queue escapes is compression: no pass may fold it, so it grows into the
   budget and never gives any back. It now takes most of the room a pass could land in.
6. **The long queue looks like an AMH pattern, not one Tideo shares.** Measured (§3.2): Tideo
   has a queue, but each item is one dated action or decision with one `Settles it` command.
   AMH items also carry whole procedures.
7. **Most live plans had no rule asking for them.** Measured: **Session discipline** 5 asks
   for "an owner-approved plan file" for multi-unit work, and says nothing about a draft nobody
   has approved. Three of the six live plans approve nothing, and a fourth approves only its
   own review. Five began when the owner asked a question or for a review or a read, and the
   session committed its answer as a plan. Each such draft then
   adds a "review it" or "decide on it" item to the queue.
8. **One leftover segment of a plan should not keep the whole plan in `docs/plans/`, and once
   its work is on `main` or in a tag, most of a plan belongs in `docs/history/`.** Measured
   (§3.2): `main` still carries the finished research-gaps plan, its eight companions and the
   finished pipefail plan in `docs/plans/`. The live plans tie archiving to "the session that
   merges the train", and sessions never merge: the owner does. The research-gaps item still in
   the queue asks the owner for nothing. P6 stays open "until one is proposed", and H8 stays
   parked until an incident: both are conditions for reopening.

**Left out, because another plan or queue item carries it:** what every session must read and
what may move out of the constitution (research-gaps H1, H2, H3); the host sandbox (H4a, H4b);
invariants against compensations (H5); behavioural evidence (H6a, H6b, H7); and every
command-guard gap. The fix for a failed `mktemp` has shipped (**DD-072**, `scripts/ladder.sh`). §6 says where this
plan's read bears on those.

## 2. Owner decisions this plan needs

Answered by the owner on 2026-12-03 (**DD-130**, **DD-137**) unless marked open. An open choice
is put to Carbon when its unit starts, with M1's view beside it (item 12).

1. **Review (M1):** Neon at `-e high`, through neon.sh and `agy -p`, run by the plan runner's
   own session in the owner's Docker container, which is the owner's Docker Claude: it waits
   for no one. Mandate: correctness, and the bug classes in `docs/PROTOCOLS.md` → **Adversarial
   review protocol**; it also recommends which units to adopt.
2. **Adoption:** provisionally every unit, unless M1 gives a genuine reason against one. Every
   unit M1 advises is approved to run, in §5's order. M1 advised against M8b, M8d and M9 and
   for every other unit with the changes §9 lists (**DD-138**).
3. **The downstream move (M2):** Tideo, at the owner's pointer to its state file's Decided
   non-items. Measured on its clone at `f3938e3` (2026-12-02): the section moved verbatim to
   `docs/rebuild/DECIDED_NON_ITEMS.md` by the owner's grant of 2026-10-06 (its DD-037), because a
   pass over the trigger could not land; the state file keeps the header and a 291 B pointer; the
   new file is 3,072 B and nothing bounds it (`git grep DECIDED_NON_ITEMS` names no script, and
   its PROTOCOLS says the file is not in `RULE_FILES`). Re-proposals since: M2 measures them.
4. **M3:** a correctness finding that one more unit resolves becomes a unit of the plan, appended
   or inserted; one with no single-unit resolution goes to §7 with its reopening condition and
   a ledger row, never to the queue (item 12), which should be rare.
   No limit on plans in progress (M3(e) declined, **DD-131**).
   **M3b:** the plan's durable content reaching `main` retires it; anything not adopted, or
   queued, goes to a ledger row and the archived plan, so nobody re-derives it. An unapproved
   draft is still committed as a plan file (M3b(d) declined, **DD-131**).
5. **M4:** no option chosen. The owner's idea, explicitly not a decision: widen what a pass may
   fold. The Gemini CLI half of the probe item is declined, the CLI being deprecated, and
   the item closed (**DD-131**). N1's cross-plan order is dropped, G1 proposing the order; the
   Windows exit-127 item stays in the queue, the owner having a Windows host (**DD-132**). That
   item closed later the same day, when the suite fix's native run passed (**DD-134**).
6. **M5b:** act only if the measurement shows it is worth acting on.
7. **M7:** P2 keeps the analogy as stated; add the context window's role only where it fits.
8. **M8 and M9:** the session running them decides.
9. **Versions:** not an owner question. Each version follows `CONTRIBUTING.md` and
   `docs/RUNBOOK.md` → **Cut a harness release**; an ambiguous major-vs-minor call is a fork
   for Carbon (item 12), never queued.
10. **Reviewer for M3, M3b, M4, M5a's seed half, M6, M7, M8 and M9:** Neon at `-e high`, run by
    the unit's own runner session as in item 1. The no-subagents instruction stands.
11. **Where M3, M3b and M4 ship:** settled by events. `amh-v17.1.0` was seen tagged on `origin`
    on 2026-12-03, so they ship in a later version (item 9). M4(c) adds a check that can fail an
    adopter's ladder.
12. **Forks go to Carbon, and no unit adds to the Owner queue** (owner, 2026-12-03, **DD-137**).
    The plan runner runs every unit while the owner is away. Every fork a unit meets is decided
    by Gemini 4 Carbon through the `neon-advisor` skill, never by the owner: the choices this
    section leaves open (M4's option, whether M5a carries the seed half, M5b's options, an
    ambiguous version call), the options M3 and M3b list, any of the four fork kinds in
    `docs/PROTOCOLS.md` → **Session discipline** 7, and anything a unit finds outside its scope.
    The session puts all of its unit's forks to Carbon in one call, each with its options and
    the session's recommendation, applies the choice, and records each choice with Carbon's
    reason in the unit's ledger row. No fork here is an owner gate and no unit asks before it
    starts: for this plan only, this overrides **Session discipline** 7's routing to the Owner
    queue and the standing habit of asking the owner a unit's decisions first. No unit adds an
    Owner-queue item for a fork or a finding; what it cannot resolve goes to §7 with the
    condition that reopens it, and a ledger row. Not forks, and not Carbon's: what a binding
    procedure reserves to the owner by name, namely a leaked credential (**Incident: leaked
    credential**), a second review pass or a parked unreviewed unit (**Rule-review protocol**),
    a blocker that survives two retries (**Session discipline** 6), and a grant to move a section
    out of `docs/STATE.md` (**Working-memory compression**). Those follow their own procedure,
    Owner-queue item included, and the run stops there. A finished unit's Status says done and
    uses none of the words the runner reads as waiting: parked, blocked, unreviewed, Owner
    queue, needs the owner, waits for or on the owner. One
    Carbon call costs about 15% of the Gemini 5-hour window the reviews also use: at most one
    per unit, and above about 80% of the window ask Neon at `-e high` instead. The hard
    boundaries in `AGENTS.md` are not forks and still bind.
13. **M4b's dispositions** (owner, 2026-12-03, **DD-137**): every Owner-queue item that a live
    plan carries leaves the queue for that plan, written into its Status, where the owner picks
    it up when the plan runs: G1 to both command-guard plans, B1 to the build-output plan, and
    the backtick-quote and stand-down-exit decisions to the command-guard gap plan. The
    research-gaps leftovers go as M4b's table says; M1's own item left the queue when the owner
    handed M1 to the runner. An item no plan carries, such as a release tag, stays.

## 3. What was measured

Taken on 2026-11-10 at `9cab805`, bash 5.2, on Linux. "Estimated" marks a figure nobody ran.

| What | Command | Result |
|---|---|---|
| State file against its band | `wc -c docs/STATE.md`; keys in `amh.conf` | 13,017 B. Trigger 14,336 B; landing ceilings 9,216 B and 50 sentences. |
| Bytes per section | `awk '/^## /{if(h)print n,h;h=$0;n=0}{n+=length($0)+1}END{print n,h}' docs/STATE.md` | preamble 903; Project 310; Current state 2,637; Owner queue 4,834; Decided non-items 1,357; Changelog 2,987 |
| Sentences per section | the awk body of `count_sentences` in `scripts/ladder.sh`, run on each section | whole file 69; Current state 12; Owner queue 38; Changelog 15; the rest 4 |
| What no compression pass may fold | sum of preamble, Project, Owner queue, Decided non-items | 7,404 B and 42 sentences. That leaves 1,812 B and 8 sentences for Current state and Changelog, which hold 5,624 B and 27 sentences. |
| Whether the size rung exempts any section | read: `guard_state_size` | none. It counts the whole file. |
| Queue items | `grep -c '^\*\*OPEN' docs/STATE.md`; per-item awk | 9 items; 314 to 666 B and 3 to 5 sentences each |
| Queue flow over the last 13 changes to the state file reachable here, 2026-09-02 to 2026-11-10 | item headings (first 60 characters) compared between consecutive commits with `comm` | 29 opened, 23 closed; never fewer than 3 open. A reworded heading counts once on each side, so both totals are upper bounds. The 16.0.0 train, which carried a plan written to close the queue, closed 8 and opened 5. |
| Protected sections over the same history | the per-section awk at eight commits | Owner queue between 2,707 and 5,680 B; Decided non-items 1,357 to 1,457 B; preamble and Project constant |
| Live plans | `wc -c docs/plans/*` before this file | four files, 197,193 B |
| Ledger volume D | `wc -l -c docs/LEDGER_D.md`; `grep -cE '^- DD-[0-9]+'` | 72 rows in 136 lines, 95,861 B: the largest volume. Nearly every row from DD-003 on is one physical line. Closed volumes: 26 to 44 rows in 726 to 832 lines. |
| When volume D would roll | 800 lines at 1.9 lines per row and 1,331 B per row | **estimated:** about 420 rows and 0.5 MB |
| What a topical search returns | `grep -i Windows docs/LEDGER_D.md \| wc -c`; the same piped to `grep -oE '^- D[A-Z]?-[0-9]+[^*]*\*\*[^*]+\*\*'` | 21,255 B as whole rows; 3,175 B as identifier and headline. For `command guard`: 19,550 B and 3,161 B. |
| Rows with a headline | the same pattern over all volumes | 216 of 217 open with a bold headline; 104 close it on the first physical line, because older volumes wrap |
| Full ladder on a green tree | `scripts/ladder.sh`, timed with `date` | exit 0, 790 s, 343 lines. The shipped fixture suite's 247 timed cases sum to 262 s; the rest was not broken down. |
| Verdict lines per guard section, same run | awk over the log, counting `ok`, `skip`, `WARN`, `FAIL`, `note` under each `▸` | every guard section printed at least one. Checks that share a section were not told apart. |
| A reference with no target | `grep -n -i companion harness/src/10-principles.md` | P3, P13 and P17 cite "P20's companion rule" or "companion failure". P20's text states no such rule. |
| One sentence, many copies | `grep -rlc 'oundaries determine when machinery intervenes' .` | 11 files, the five ledger preambles among them |
| References to principle numbers outside the principles file and the bundle | `grep -rwo` per number | P13: 59 in 13 files; P2: 52 in 19; P3: 50 in 19; P20: 8 in 6 |

### 3.1 Checked, and found sound

Recorded so they are not proposed again from this read.

- **Ledger identifiers cited in prose resolve.** Every identifier of the form used by the 217
  rows, in the constitution, runbook, state file, principles, plans and changelog, names a row.
  The one miss is P11's own example. No drift, so no guard (P20).
- **The command guard costs 30 to 41 ms per call** (`--command`, five runs each of four shapes).
- **The subagent rail's matcher fires on this host,** whose spawn tool is named `Agent`: one
  spawn was refused once with the rail's text. Observed once, in Claude Code on the web.

### 3.2 Re-taken on 2026-11-26, for the owner's points 5 to 8

Historical: §3.3 has the figures M1 re-took on 2026-12-03, and where they differ, they win.

Taken at `ffdb33f`, the tip of the train carrying 17.1.0, against `origin/main` at `6281bb5`,
on Linux. The same commands as §3; sentences by `count_sentences` on each section.

| What | Result |
|---|---|
| State file, by section | preamble 894 B, 6 sentences; Project 310, 2; Current state 1,719, 5; Owner queue 5,942, 40; Decided non-items 1,634, 1; Changelog 2,344, 3. Whole file 12,843 B and 52 sentences. |
| What no compression pass may fold | 8,780 B and 49 sentences, against landing ceilings of 9,216 B and 50. That leaves 436 B and one sentence for Current state and the Changelog, which hold 4,063 B and 8. **A pass over the trigger cannot land.** |
| Queue on this branch and on `main` | 11 items here, 193 to 1,803 B each; on `main`, 6 items in 2,270 B of a 9,507 B file. Since `main`, the train opened 6 items and closed 1, the 17.0.0 tag; the research-gaps item was reworded. |
| Kinds of item here | 4 decisions (backtick quotes, stand-down exits, the queue-cycle plan, N1's cross-plan order); 5 owner actions (G1, B1, the App re-probe, the tag, the Gemini CLI and Antigravity probe); 1 bug that asks for an investigation on Windows, not for an owner decision (**DD-124**); 1 with no action at all (the research-gaps leftovers). |
| The largest item | the Gemini CLI and Antigravity probe, 1,803 B: a probe procedure, its ledger-row format and its `grep`. |
| Tideo's queue, for comparison | 3 items in 3,304 B and 21 sentences, its preamble included. Each item is dated and asks for one action or decision, with one `Settles it` command. Its procedures live in its runbook and device test script. |
| Plans in `docs/plans/` | here: six, 207,690 B; three approve nothing and one approves only its own review (B1). On `main`: the finished research-gaps plan, its eight companions and the finished pipefail plan, besides four of today's six. |
| What ties a plan's archive to the merge | the status lines of the build-output and adapter plans ("The session that merges the train archives it afterwards") and the State file's line for the adapter plan. No session merges. Both plans' runner reads each unit's done marker from the file, which is a real reason not to move a plan while the runner has units left, and none once it has none. |
| What would notice a finished plan | the plan-orphan tripwire in `scripts/ladder.sh`, local and WARN-only, fires only for a plan the State file does not name. A finished plan the State file still lists never fires it. |

### 3.3 Re-taken on 2026-12-03 by M1

Taken at `8312737` with §3's commands, bash 5.2, on Linux; sentences by `count_sentences` on each
section. Measured unless marked.

| What | Result |
|---|---|
| State file, by section | preamble 894 B, 6 sentences; Project 310, 2; Current state 1,585, 6; Owner queue 2,704, 21; Decided non-items 1,716, 1; Changelog 3,073, 4. Whole file 10,282 B and 35 sentences. |
| The protected sections | 5,624 B and 30 sentences, leaving 3,592 B and 20 sentences for Current state and the Changelog, which hold 4,658 B and 10. **A pass over the trigger can land on today's tree;** §3.2's "cannot land" holds for the tree of 2026-11-26 only. |
| What a pass may do to the queue | the seed's `docs/PROTOCOLS.md` → **Working-memory compression** lets a pass compress an item's prose and never drop an open one; this repository's copy of that section says neither. "No pass may fold the queue" in §3 and §3.2 overstates the seed's rule. |
| Queue items | 6, 215 to 671 B each; the largest is the research-gaps leftovers. Since 2026-11-10, 14 headings opened and 15 closed (§4.1). |
| Live plans | five, 181,564 B: two approve nothing (both command-guard plans), one approves only its review (B1), two are adopted. The adapter and ladder-throughput plans are in `docs/history/`. |
| Ledger volume D | 137 rows in 206 lines, 190,159 B. At 1.5 lines and 1,388 B per row it would roll at about 530 rows and 0.74 MB (**estimated**). |
| Rows with a headline, all volumes | 282 rows; 281 open with bold; 167 close it on the first physical line. |
| What a topical search returns | `Windows` over volume D: 48,625 B as whole rows, 8,396 B as identifier and headline. |
| The reference with no target | P3, P13 and P17 still cite "P20's companion" at `harness/src/10-principles.md` lines 210, 520 and 636. |
| The threshold sentence | 11 files, this plan aside; unchanged. |
| References outside the principles file and the bundle, tracked files at `8312737`, this plan included | P13: 73 in 21 files; P2: 84 in 24; P3: 70 in 24; P20: 16 in 9. |
| `merges the train` in `docs/plans/` | the build-output plan's status line, and four lines of this plan that quote it. |

Not re-taken: the full-ladder time and its verdict lines, the guard's per-call cost, the §3.1
citation sweep.

## 4. The cycle, read from the measurements

Four rules produce it together. Each is sound alone:

- a unit starts only on the owner's approval of that unit, so every unit is a queue item;
- a unit backed only by outside evidence measures first and routes what it finds, so one gap
  costs a measuring unit, a queue item and a fixing unit (H9 is the worked example);
- a reviewer may not apply what it has no mandate for, so each review leaves recommendations
  in the queue;
- anything a unit finds outside its scope is the owner's fork (**Session discipline** 7).

Nothing sets a default for a finding other than *ask*. So the queue grows with the amount of
work done, and it is charged to a file whose cap exists to evict volatile content. P0 says
owner attention is cut by removing unnecessary decisions and never by suppressing a warranted
one. The decisions to remove here are the repeated ones: the same question about a class of
finding, asked once per finding.

§3.2 adds three more drivers, and none of them is a rule:

- **a draft becomes a file.** An answer to the owner's question is committed as a plan with
  nothing approved, and the draft brings its own "review it" and "decide on it" items. That
  puts an extra plan and an extra item on top of every question;
- **nothing retires a plan.** Its archive step waits on a merge no session performs, and one
  parked segment keeps the rest live. The tripwire that should notice stays quiet while the
  State file still names the plan;
- **nothing bounds an item.** An item carries its procedure as well as its decision, so the
  queue grows by bytes faster than it grows by items, and the final chat message restates
  every byte (**Session discipline** 7).

M3 cuts the inflow from the second, third and fourth rules, M3b the second driver, M4 the
third, and M4b applies all three once to the items open today. The first driver stays: the
owner declined M3b(d) (**DD-131**).

**What this plan may not do.** P0 forbids making "owner decisions per change" a measured KPI.
§3's queue-flow count is a one-off diagnosis. No unit below prints it, stores it, or judges it.

### 4.1 Tested against the queue's history (M1)

The headings each reachable commit opened and closed since 2026-11-10, classified by M1's
reviewer and read back by this session against the headings. `main` is squash-merged, so an
item opened and closed inside a train (the Antigravity App re-probe, **DD-129**) is invisible.
Of the 11 distinct items opened, besides three rewordings:

| Source | Items |
|---|---|
| The first rule standing alone, or the second | none |
| The third rule, a review's leftover recommendation | 1: N1's last recommendation |
| The fourth rule, a fork the owner wanted as an item | 2: the stand-down exits, the Windows exit-127 bug |
| The first driver, a draft that becomes a file | 3: the queue-cycle plan, G1, B1 |
| The second driver, a plan held live by a leftover | 1: the research-gaps leftovers |
| None of §4's: an owner-only step, a release tag or a probe on the owner's host | 4: three tags, the Gemini CLI and Antigravity probe |

The open count fell from 7 to 6 over the period, peaking at 10 when the 17.1.0 train merged.
The history supports the drivers more than the rules: the largest single source is owner-only
steps, which stay in the queue by design, and the next is drafts, whose rule the owner kept
(**DD-131**). The third driver, an item carrying its procedure, is the probe item's 1,803 B.
**DD-137** removed M1's item and directs M4b to move every other item a live plan carries
into that plan.

## 5. The units

**Order: M1 → M2 → M3 → M3b → M4 → M4b → M5a → M5b → M6 → M6a → M6b → M6c → M6d → M8a → M7 → M8c.** M8b, M8d and M9
are dropped on M1's advice (§9).
Part A (M2 to M4b) carries the owner's points of 2026-11-10 and 2026-11-26 and comes first.
M3, M3b and M4 change rules, and each gets its own pass before its commit: a pass covers only
the unit its reviewer saw (`docs/PROTOCOLS.md` → **Rule-review protocol**). M4b applies them and
changes none. A blocked choice does not stall an independent
unit, and every unit M1 advises is approved (§2, item 2).

### M0 — commit the plan (docs-only): done 2026-11-10, as an open draft

### M1 — review of this plan (docs-only): done 2026-12-03, folded as rev 4

- **Do:** as H0.5 and N1 did. The reviewer replays §3, tests §4's reading against the queue's
  history, and attacks M3 and M4 for routes an agent could game, under §2 item 1's
  mandate. Findings fold in as rev 4 with a row each.
- **Pass owed:** this unit is the pass.
- **Acceptance:** `scripts/ladder.sh --guards-only` green on the folded plan.
- **What ran:** Gemini 4 Neon at `-e high` through `.orch/neon.sh`, read-only, on a snapshot of
  `8312737`, with the session's replay of §3 and of the queue's history beside it, since Neon
  runs no commands. 17 findings, verdict: revise, then adopt every unit but M8b, M8d and M9.
  Factual claims were read back or replayed before folding (§9). No fork arose, so no Carbon
  call.

### M2 — measure the pressure and the flow (docs-only, measurement): done 2026-12-03

- **Why:** §3 shows the room left; it does not show a compression failing. And the downstream
  move is reported, not seen.
- **Do:**
  - In a throwaway clone, take the state file over the trigger the way ordinary work would,
    then compress it as the runbook directs, folding only completed stages. Record what the
    landing check says and how many bytes and sentences the fold could not reach. Run it twice:
    from today's tip, and from `db69953`, the 17.1.0 merge, whose queue held 10 items; today's
    tree leaves room to land (§3.3), and 2026-11-26's `ffdb33f` is not reachable.
  - For each queue item opened in the reachable history, record which rule in §4 opened it and
    how it closed, extending §4.1 back past 2026-11-10. Where squash-merge has destroyed the answer, say so
    (**Session discipline** 9).
  - Count re-proposals of Tideo's moved declines since 2026-10-06 (§2, item 3).
- **Output:** a bounded summary appended here. It changes no rule. If Tideo's clone is not
  reachable from the runner's session, say so and count nothing.
- **Pass owed:** none mandatory.
- **Acceptance:** the replay script and its output are kept where a reviewer can reach them;
  every figure says measured, estimated or reported; `scripts/ladder.sh --guards-only` green.
- **What ran (2026-12-03, DD-139):** `docs/plans/2026-11-10-queue-cycle-m2-replay.sh`, run at
  `34f8f61` against `34f8f61` and `db69953` with Tideo's clone at `9dfe175`; its output is
  `docs/plans/2026-11-10-queue-cycle-m2-replay.out`. Measured unless marked. No fork arose, so
  no Carbon call.

**Pressure.** Each run grows the state file over the trigger in a throwaway clone, commits it,
folds every Changelog entry into one line (at `db69953` also the two finished plans' Current
state bullets), leaves the preamble, Project, queue and Decided non-items whole, and runs that
tree's own `guard_state_size`.

| Tree | Growth | Grown | Folded | Landing check | Beyond the fold's reach |
|---|---|---|---|---|---|
| `34f8f61` | 15 Changelog entries | 14,547 B, 38 sentences | 7,505 B, 33 | ok, 1,711 B and 17 sentences to spare | none |
| `34f8f61` | 13 copies of the median queue item, 309 B and 3 sentences | 14,469 B, 74 | 11,522 B, 72 | FAIL | 2,306 B and 22 sentences |
| `db69953` | 2 Changelog entries | 14,621 B, 51 | 10,104 B, 48 | FAIL | 888 B |
| `db69953` | 2 copies of the median queue item | 14,594 B, 56 | 10,760 B, 54 | FAIL | 1,544 B and 4 sentences |

At `db69953` no fold of completed stages could land whatever the growth: folded with none, its
floor is 10,104 B, 888 B over. Today's tree lands when the growth is finished work, and about five
more median items would close the room (**estimated** from the measured 1,711 B and 17
sentences). In every failing run the fold is left with the protected sections, the live plans
and the gotchas, and the part of them that grows is the queue: 2,704 B today, 5,515 B at
`db69953`. One compression that did reach the queue, the one between `ffea953` and `8b7c836` on
2026-11-09 (13,830 to 8,940 B, in the output's flow list), moved two open items' evidence word for word into the ledger
and kept each question and check (**DD-068**, **DD-069**). The protected
sections counted as one text give 27 sentences at `34f8f61`; §3.3's 30 sums them per section.

**Flow, 2026-08-02 to 2026-11-09** (`a9f98b3` to `8b7c836`, extending §4.1): 60 headings opened,
56 distinct items after 4 rewordings, each classified by this session from its text.

| Source | Items | How they closed |
|---|---|---|
| None of §4's: a release tag, merge or publish | 31, for 30 versions, 16.0.0 having a merge item and a tag item | each closed when a later train landed, all but 11.0.0's replaced by the next version's item; this clone, as last fetched, has a tag for 28 of the 30 versions, not 6.0.1 or 15.0.1 |
| None of §4's: another owner-reserved step | 3: a unit left for the owner's rule review, a poison-token history rewrite, a CI step that token stopped | inside the next squash (`aa952ae`, `b261502`); not traced |
| None of §4's: a probe on a host the owner holds | 3 | triaged out at `e4dc726` as no owner action settles them (**DD-043**) |
| The first rule | 1: S1 | approved, 2026-11-10 |
| The second rule | 2: the forge/API surface, the Windows rail incidents | fixed (`6040a17`, `ea720f2`) |
| The third rule | 4: the payload parser, the interpreter advisories, three machine-mode gaps, N1's two recommendations | two closed by 16.1.1 (`8b7c836`), whose subject names their fixes; the parser and the `find` arm declined (**DD-106**); the cross-plan order dropped (**DD-132**) |
| The fourth rule | 10: the 5.2.1 classification, `split_segments`, `path-refs.sh`, the version habit, the row-cap comment, `printf \| grep -q`, the integrity rung, the pin check, the permanent-denial edges, backtick quotes | two fixed (`0da2386`, `df50ee6`); `path-refs.sh` and `printf \| grep -q` triaged out (**DD-043**); backtick quotes still open; the other five closed inside a squash, not traced |
| The first driver | 2: adopt research-gaps, adopt cc-safety-net rev 2 | research-gaps adopted and run; cc-safety-net folded into G1, still open |
| The second driver | 0 | |

With §4.1's 11, whose N1 item is the surviving half of `8b7c836`'s two recommendations and is
counted once, the reachable history holds 66 distinct items: 41 owner-only steps (34 of them
releases), 12 from the fourth rule, 4 from the third, 5 drafts, 2 from the second rule, 1 from
the first and 1 plan held live. This replay counts 15 headings opened since 2026-11-19, not §4.1's
14: `df6b4cd`'s `run M1`, which replaced `decide on the queue-cycle plan`, is a fourth
rewording. Every closing commit before `db69953` is one train's squash (**Session discipline**
9), so an item opened and closed inside a train is invisible: these are lower bounds, and "not
traced" means that train's Changelog lines and ledger rows hold the reason.

**Tideo** (reachable). Its moved file was 3,070 B at the move (`1550cff`, 2026-10-06), 3,072 B
from 2026-11-19, and 4,345 B since `900b11f` (2026-11-20, its DE-049): 1,275 B more, with nothing
bounding it. **Re-proposals: none seen.** Coverage: every added line on every ref of that clone
since 2026-10-06, the file itself excluded, that names the decline list or a re-proposal, 54
lines in 16 commits; each, read, cites a decline to stay clear of it, records a new one, corrects
one before it was written (`a23b308`, its DE-036), or describes the move. Not covered: a
re-proposal refused in chat or on a deleted branch, one that never names the list, and a merge
commit's own resolution;
a search on each decline's own words was too noisy to read ("Extra Dim" and "settle window" are
ordinary vocabulary there).

### M3 — give a finding a default other than *ask*: done 2026-12-03

- **Why:** §4, and the owner's third point.
- **Options, Carbon choosing (§2, item 12).** They combine.
  - (a) **Findings stay with their plan.** What a unit finds goes to a list in that plan, each
    entry with a disposition, and only a finding of that plan's own units. The queue carries
    one item per live plan; **DD-137** removed this plan's item and directs M4b to move the
    others into their plans, so the form of that one item, or its replacement, is Carbon's. Anything that cannot
    wait for the plan to close still goes to the queue at once: a leak, a red default branch,
    a fork that blocks the unit in flight, or any of the four fork kinds in
    **Session discipline** 7.
  - (b) **Dispositions are chosen once, at adoption.** With the plan, the owner picks what a
    unit may do with a finding unasked. The proposed class: fix it when the script's own header
    or a ledger row states the behaviour, a fixture fails without the fix, no list or rule
    widens, and the change is PATCH. Otherwise park it with the condition that reopens it.
    Otherwise queue it. The command-guard gap plan already splits its gaps into defects and
    widenings on this line.
  - (c) **A measuring unit says beforehand what result triggers the fix,** and the owner
    approves both together or neither.
  - (d) **A plan closes by triage.** Each parked finding is fixed, declined into the ledger as
    a non-item, or left parked with its condition. None becomes a new queue item by default.
  - (e) **A limit on plans in progress.** Declined by the owner (**DD-131**), so not an option
    here. No new plan is drafted while more than a number the
    owner sets are unstarted, unless the owner asks for one. The owner asked for this one.
  - (f) No change.
  - Recommendation: (a), (b) and (d), with (c) for plans written from here on.
- **How each could be gamed.**
  - (b) lets a session call a widening a defect. The first two tests are artifacts: the quoted
    text and the failing fixture. The pass the unit already owes checks the classification.
    The class is the owner's and a session cannot widen it. Not answered before rev 4: a unit
    that owes no pass, or whose one pass has reported, would fix unreviewed. So an unasked fix
    owes the pass its file owes, and a new list member, arm or judged surface is a widening
    (P13), never a defect. The stating text must predate the finding: a row written to state
    the behaviour does not count.
  - (a) lets findings sit where the owner does not look. The one queue item per plan states
    how many are parked, and the final chat message repeats it. Without a queue item
    (**DD-137**), the count goes on the plan's line in `docs/STATE.md`. A count also hides a
    fork: each parked finding states why it is none of **Session discipline** 7's four kinds,
    and the unit's pass checks that.
  - (c) lets a session set a trigger nothing could miss, to bundle an unapproved fix, or one
    nothing could meet, to drop a fix. The trigger is approved with the plan, and a trigger
    that does not fire still owes the planned fix's pass (**Session discipline** 10).
  - (d) lets a session decline an inconvenient finding, or park it on a condition nothing can
    observe. Declining is the owner's, or Carbon's in this plan (**DD-137**); a session fixes
    within (b) or parks on an observable condition, and the closing chat message lists every
    parked finding.
  - (a) puts findings in a file no size check reads. A list holds findings, not state.
  - (e) can be met by growing one plan instead of opening another. It is prose-only and it
    stays so.
- **Touch:** `docs/PROTOCOLS.md` → **Session discipline** 5 and 7, the seed's
  `docs/PROTOCOLS.md`, and P8, P9 and P16 in `harness/src/10-principles.md` where they describe
  the queue and plans, then `scripts/build-dist.sh`; an Upgrading note in `harness/CHANGELOG.md`
  for the seed change.
- **Pass owed:** rule review, at the strongest tier.
- **Acceptance:** the full ladder green, dist-drift included; `scripts/guards/doc-navigation.sh`
  covers any new pointer. No check can show that sessions follow the new default, and the unit says so.
- **What ran (2026-12-03, DD-140, DD-141):** Carbon chose (a), (b) and (d), with (c) for plans
  adopted from now on; no per-plan queue item, the count going on the plan's line in
  `docs/STATE.md`, counting every finding on the list; the proposed class as the default, which the owner may narrow or widen; MAJOR
  18.0.0, re-heading the untagged 17.1.1 entry; and the full rule text in the seed. Written into
  **Session discipline** 5 and 7, the seed's copy, and P8, P9 and P16. The rule says no check can
  show sessions follow it. Rule review: Gemini 4 Neon at `-e high`, one pass, on the full ladder
  green: revise, with 4 high, 6 medium and 4 low findings. All were applied but two: a plan-less
  fix inside the class and advance-approved proposed units are Carbon's choices, so DD-140 and
  P16 now state them. Every live plan's line got its findings count. The ladder was re-run on the
  corrected tree.

### M3b — a plan retires on its own trigger: done 2026-12-03

- **Why:** the owner's point 8 (§1); §3.2; §4's second added driver. Rule (d) answered point 7
  and the first driver, and is declined (**DD-131**).
- **Proposed rules.** They combine.
  - (a) **A plan is archived by the commit that settles its last unit**, or earlier, once
    every unit left is done, parked or declined. No merge, tag or release gates it, and the
    archive travels in the train like any other change. Units on `main` or in a tag are done
    for this purpose.
  - (b) **Leftovers do not pin a plan.** At archive time each parked unit becomes one ledger
    row naming its reopening condition, with a Decided non-items line where one is due. A
    declined unit becomes a non-item. A reopened unit starts a new plan. The research-gaps item
    in the queue is the worked case (M4b).
  - (c) **A plan a runner drives is archived in the commit after its runner's last unit**, so
    the runner still finds its done markers. This is the one wait (a) allows, and it is on a
    file, not on the forge.
  - (d) **An answer to the owner's question is reported in chat, not committed as a plan.**
    Declined by the owner (**DD-131**), so not an option here. It
    becomes a file when the owner approves a unit of it, or asks for the file. Then its first
    unit is the review or decision it needs, and it adds one queue item, never two.
  - (e) The tripwire stays as it is, local and WARN-only; it already catches a plan the State
    file forgets. A check that a listed plan is finished would judge meaning, and P3 forbids
    building a gate on that.
  - (f) No change.
  - Recommendation: (a) to (c), (d) being declined. Of the live plans, rule (b) closes the
    research-gaps item; the adapter plan is archived already.
- **How each could be gamed.**
  - (a) lets a session call a unit parked to retire a plan early. Parking writes a ledger row
    with the reopening condition, and the owner sees the row; declining stays the owner's.
    Not answered before rev 4: an approved unit is not the session's to park for this purpose;
    it parks only on a blocker or a fork (**Session discipline** 6 and 7).
  - (c) waits for a commit no unit makes: the runner stops after its last unit, as no session
    merges. So the last unit's commit marks the plan finished on its `docs/STATE.md` line, and
    the next session archives it and drops that line. The plan-orphan tripwire does not catch
    a missed archive: it matches the plan's name anywhere in the state file, a Changelog line
    included.
  - (d) lets a session keep a long answer in chat, where no later session reads it. That is
    the point: an unapproved answer is the owner's to keep or drop. If kept, it becomes a
    file under (d).
- **Touch:** `docs/PROTOCOLS.md` → **Session discipline** 5, the seed's `docs/PROTOCOLS.md`,
  the archive paragraphs of P2 in `harness/src/10-principles.md` (then
  `scripts/build-dist.sh`), and the status lines of the live plans that tie the archive to the
  merge.
- **Pass owed:** rule review, at the strongest tier, its own (§5).
- **Acceptance:** the full ladder green, dist-drift included; no live plan's status line names
  the merge as its archive trigger (`grep -n '^> .*merges the train' docs/plans/*.md` prints
  nothing; this plan quotes the phrase outside its status line). (d) is declined (**DD-131**), so the unit adds no rule about drafts.
- **What ran (2026-12-03, DD-142):** Carbon chose (a), (b) and (c), with (e) kept as it stands;
  "the next session" is any session on the checkout, and it retires a runner-finished plan in a
  commit of its own before its own work; a unit the owner has not decided keeps a plan live; the
  change rides MAJOR 18.0.0 as one more bullet and Upgrading step; P16 changes beside P2; and
  the build-output plan's status says B1 alone does not finish it. Written into **Session
  discipline** 5, the seed's copy, and P2 and P16. Rule review: Gemini 4 Neon at `-e high`,
  one pass, on the full ladder green: revise, with 4 high, 3 medium and 5 low findings. All were
  applied but one: a stopped unit waits on the owner and keeps the plan live, a conditional
  deferral is a park, the retirement is made by the next session that commits on the branch as a
  checkpoint of its own, the last unit writes the leftover rows, this plan's status names its
  retirement, and the scaffolds' tripwire description now matches the code. Not applied: a
  retirement that leaves the state file over its trigger meets the compression rules like any
  edit. The ladder was re-run on the corrected tree.

### M4 — size the protected sections without an uncounted one: done 2026-12-04

- **Why:** §3. The sections no pass may fold took 80 % of the byte ceiling and 84 % of the
  sentence ceiling on 2026-11-10, and 95 % and 98 % on 2026-11-26 (§3.2), when a pass over
  the trigger could no longer land. **DB-028** and **DB-029** met the same defect with the
  preambles, and the owner's first point is a downstream instance of it. The owner's fifth
  point (§1) names it as a mistake, and Tideo's queue (§3.2) shows the bounded form working.
- **Options, Carbon choosing (§2, item 12).**

  | Option | What it does | What it costs, and how it could be gamed |
  |---|---|---|
  | (a) Exempt the queue from the landing ceilings | the fold is judged on what can be folded | **Withdrawn.** An uncounted section is somewhere to put text that should have been folded (owner, 2026-11-10). |
  | (b) Move the queue, Decided non-items or both to their own files | the state file holds only what folds | Without its own bound the new file is (a) by another route. P2 warns against moving the queue out of the one file every session is sure to read. Each new file is another mandatory read. For Decided non-items, a file read only on demand is no longer in front of a session before it proposes something. |
  | (c) Bound the form of a queue item | a new or changed item meets a sentence and byte boundary, as a new ledger row does; the detail lives in the plan section or ledger row it names | Nothing is uncounted. It does not limit how many items there are, so it cannot delay a fork. An agent can split one long item into several, which the owner sees. |
  | (d) One budget per region | ceilings for what folds, a separate boundary for the protected sections | Nothing is uncounted, and moving text between regions escapes nothing. But a boundary that refuses a new queue item suppresses a fork, which P0 forbids, and one that only warns is a soft version of (a). |
  | (e) Name the condition | when the protected sections alone leave too little room, the rung says the fold cannot reach the ceilings and that relief is the owner's; the session parks instead of shaving | No exemption and no new budget. Substantive work stops until the owner answers, which is either the limit M3(e) asks for or an outage, by the owner's reading. |
  | (f) Raise the numbers | more room | Treats the size and not the inflow; **DB-038** and **DB-040** are the cautions. |
  | (g) Widen what a pass may fold, the owner's idea (§2, item 5) | a pass may compress a queue item's prose, never drop an open one, as the seed already says (§3.3), and fold Decided non-items lines into clusters | Nothing is uncounted. A pass can blur an item until it asks nothing; the item's `Check:` and its decision must survive. |

  Recommendation: M3 and M3b first, because they cut what flows in; then (c) and (e); then
  measure again before considering (b) or (d). For (c), the form is Tideo's: an item is a
  decision (the fork, its options, a recommendation) or one owner action, dated, with at most
  one `Check:`; a procedure it needs lives in the runbook or a plan section, and the item names
  it. A ledger row records a decision, not a procedure. The boundary is set like the new-row boundary in `amh.conf`, and only a
  new or changed item is measured, so no open item fails the day the rung ships. The rung must
  not assume this repository's `**OPEN` marker: the seed's queue uses numbered lists, so the
  item form comes from configuration, and every body line of the section counts toward some
  item or toward the section, or an unmarked paragraph escapes the bound. For (e): the rung
  learns which sections are protected from configuration, `amh.conf` naming only the queue
  today; it adds a diagnostic to the existing FAIL and never turns one into a WARN, which
  would be (a) again. For Decided non-items: leave it in the state file until
  M2 has the downstream facts. If it moves, the destination is a runbook section with the
  pointer and heading in `scripts/guards/doc-navigation.sh`, and every playbook that can
  propose machinery names it as a read. That would be the owner's third grant of this kind,
  which §2 item 12 does not hand to Carbon: a unit that finds the move needed records it in §7.
- **Pass owed:** one combined rule-review and adversarial pass, at the strongest tier. (c) and
  (e) change `scripts/ladder.sh`, which is glue.
- **Acceptance:** for each rung change, a fixture that fails without it
  (`docs/RUNBOOK.md` → **Add a guard**); the full ladder green; the seed state file, the seed's
  `docs/PROTOCOLS.md` (the seed runbook carries no compression rule), `amh.conf` and
  `harness/templates/amh.conf.example` reconciled in the same unit.
- **What ran (2026-12-03 to 2026-12-04, DD-143):** Carbon chose (c), (e) and (g) for the queue,
  with Decided non-items left as it is and (b), (d) and (f) declined; the change rides MAJOR
  18.0.0. The rung `guard_queue_items` and the `protected_room` suffix on the three ceiling
  FAILs are in `scripts/ladder.sh`, configured by four new `amh.conf` keys; the item's form is
  in **Session discipline** 7, the compression rules gain the survival floor and **When folding
  cannot land**, and the seed, both configs, P9, the scaffolds and the 18.0.0 entry say the
  same. A list marker splits a tight list, which the seed's own example is, where the first
  attempt had required a blank line. Each new fixture was seen failing with its behaviour
  removed (the old ladder; no list-marker split; no marker cut from the identity; no
  baseline). Rule review and adversarial pass in one: Gemini 4 Neon at `-e high`, revise, with
  4 high, 5 medium and 10 low findings. Applied: CRLF files, `### ` subheadings and fenced
  `## ` lines inside the queue, a failed byte count and an empty cap no longer pass, an
  unreadable file fails, a match counts only at the start of a line, **When folding cannot
  land** no longer asks for a red commit, three fixtures assert exact figures, and the prose
  drift it named. One fixture it asked for found more: the sentence counter read a list's `1.`
  as a sentence, so an item's sentences are now counted without its marker. Seven new fixtures
  were seen failing on the pre-review ladder. Not applied: a bulleted option list or a bold-led paragraph inside an item
  becomes an item of its own, which is the split the owner sees that (c) already accepts; and a
  run after several commits compares with `HEAD~1` only, so an item added two commits back
  is not measured again. The ladder was
  re-run on the corrected tree.

### M4b — triage the open queue under M3, M3b and M4 (docs-only): done 2026-12-04

- **Why:** the rules above slow the inflow; 6 items were open at `8312737` (§3.3). This unit
  applies the rules once, and changes none.
- **Do:** re-take §3.2's item list, then for each item:

  | Item | Proposed disposition | Answer |
  |---|---|---|
  | Research-gaps leftovers (P6, H8) | one ledger row with both reopening conditions and a Decided non-items line; delete the item (M3b(b)) | none, if M3b is adopted |
  | G1 and B1, the two gpt-6-astra review runs | each leaves the queue for its plan: G1 to both command-guard plans, B1 to the build-output plan | answered (§2, item 13) |
  | Gemini CLI and Antigravity live probe | closed before M4b: Antigravity probed (**DD-121**, **DD-122**, **DD-129**), the Gemini CLI half declined (**DD-131**) | none |
  | Antigravity App re-probe on Windows | done before M4b (**DD-129**) | none |
  | N1's cross-plan order | closed before M4b: dropped, G1 proposes the order (**DD-132**) | none |
  | Windows no-Python fallback exit 127 | closed before M4b: kept by **DD-132**, then fixed and closed (**DD-134**, **DD-135**) | none |
  | Tag `amh-v17.1.0` | closed before M4b: the tag was seen on `origin` on 2026-12-03 | none |
  | The queue-cycle plan itself | closed before M4b: M1 handed to the runner (**DD-137**) | none |
  | Backtick quotes; stand-down exits | each leaves the queue for the command-guard gap plan | answered (§2, item 13) |
  | A release tag (`amh-v17.1.1` on 2026-12-03) | kept: no plan carries it, and tagging is the owner's step | answered (§2, item 13) |

- **Pass owed:** none mandatory: it moves text and changes no rule. A ledger row it writes
  carries the evidence for its condition (**Session discipline** 11).
- **Also:** when G1 and B1 leave the queue, the "(Owner queue)" pointers on their plans'
  `docs/STATE.md` lines go too; an item moved into a plan keeps its `Check:` and its ledger
  citations. An item moved into a plan raises the findings count on that plan's line, which M3
  set on every live plan (**Session discipline** 5).
- **Acceptance:** `scripts/ladder.sh --guards-only` green; every deleted item has its outcome
  as a ledger row or Changelog line (the queue's preamble); every kept item meets M4(c)'s
  boundary if that unit has shipped.
- **What ran (2026-12-04, DD-144):** re-taken at `28a26ad`, the queue held 6 items, 194 to
  670 characters each, every `Check:` still reading open: backtick quotes, the research-gaps
  leftovers, G1, B1, stand-down exits and the `amh-v18.0.0` tag. G1 went into both
  command-guard plans' Status, its `Check:` with it, and B1 into the build-output plan's; G1's
  and B1's acceptance now name that Status entry, and their `docs/STATE.md` lines lost
  "(Owner queue)". Backtick quotes and stand-down exits became findings F1 and F2 on a new §8
  of the gap plan, both proposed units for G1 to scope, each with its `Check:`, its citations
  and its no-fork sentence; that plan's line counts 2, and the three places in the two
  command-guard plans that called the backtick item the queue's now name F1. Left for the next
  change to `docs/RUNBOOK.md`, which owes a rule-review pass this unit does not carry: its
  Antigravity paragraph still calls the stand-down exits an Owner-queue item. The research-gaps leftovers are parked in **DD-144**
  with both reopening conditions. The table's Decided non-items line was not written: under
  **DD-142** only a declined unit keeps one, and neither leftover was declined. The tag item
  stays, at 2 sentences and under 800 bytes. Pass: none owed; Gemini 4 Neon read the diff.

### M5a — a ledger search prints headlines first (docs): done 2026-12-04

- **Why:** §3. A row is now one line, so a search returns whole rows.
- **Do:** add one example to `docs/RUNBOOK.md` → **Efficient document retrieval**: search the
  volume chain, print each hit's identifier and bold headline, then read the rows chosen. It
  must also work on the wrapped volumes, where a headline can run past its first line.
- **Pass owed:** none for this repository's runbook, where the section is operational. The
  seed runbook has no such section; the seed's retrieval guidance is in
  `harness/templates/seed/AGENTS.md`, so carrying the example there owes the rule-review pass.
  Carbon picks whether this unit includes it before the work starts (§2, item 12), so a
  smaller unit is never decided after the fact.
- **Acceptance:** the example, run as written, prints one line per matching row in every
  volume; `scripts/ladder.sh --guards-only` green.
- **What ran (2026-12-04, DD-145):** Gemini 4 Carbon chose this repository's runbook only: the
  seed half is not adopted, and reopens on an adopter's report that a topical search of its own
  ledger flooded the context. It also left M4b's Antigravity-paragraph leftover for a runbook
  change that carries a pass. The example went into **Efficient document retrieval** with a
  line that reads one chosen row whole. Run as written over the five volumes with mawk, the only
  awk on this host (`nawk` links to it), it printed 290 lines for `-`, one per row, DD-145
  included; for `command guard`, `windows`, `owner queue`, `rollover`, `cited`, `corrected by`,
  `Q:\` and `\r\n` it printed the same per-volume counts as an independent row split, and the
  headlines matched a separate extraction; a CRLF copy of the volumes printed the same 290
  lines. A common word now returns about 49 KB as whole rows from volume D alone, so the
  section names no figure. Pass: none owed; the ladder's legislation WARN on `docs/RUNBOOK.md`
  is the tripwire the unit's Pass owed line answers. Gemini 4 Neon read the diff; its fixes
  taken: volume suffixes past one letter, blank lines inside a row, the query passed through the
  environment, an unclosed headline, CRLF.

### M5b — decide whether the rollover boundary still means anything (measurement, then a choice): done 2026-12-04

- **Why:** **DA-022**(d) kept the line boundary as a proxy and had the rung report bytes
  beside it. Its figures, 826 lines and 74 KB at rollover, describe wrapped rows.
- **Do:** re-take §3's ledger rows and put three options to Carbon (§2, item 12): no change;
  a boundary on rows instead of lines; a lower `LEDGER_LINE_CAP`. A failing byte cap is not
  among them: **DA-022** declined it and this plan has no incident to reopen it with.
- **Pass owed:** rule review at the strongest tier, whatever Carbon picks: a unit set to
  decide a change owes that change's pass, no change included (**Session discipline** 10).
- **Acceptance:** the figures are replayable; the choice is recorded as a ledger row; a
  changed boundary ships with a fixture that fails without it; `scripts/ladder.sh` green.
- **What ran (2026-12-04, DD-146, DD-147):** re-taken at `f66b6e0` by
  `2026-11-10-queue-cycle-m5b-replay.sh`, its output beside it as `.out`: the closed volumes
  rolled at 727 to 832 lines, 63,440 to 74,276 B, 26 to 44 rows and 84 to 89 B a line; volume D
  holds 200,497 B in 214 lines and 145 rows, 132 of them one line, at 936 B a line. Estimated,
  D passes line 800 near row 612 (its lifetime lines per row) to 699 (the last 30 days'), at
  819 to 935 KiB, 155 to 299 days out. The runbook's search walks the chain, and only the rollover
  rung reads the live volume alone. Gemini 4 Carbon chose no change to the boundary over a row
  boundary or a lower cap, and chose to correct P2 (c)'s claim that the cap keeps a search
  cheap in this unit rather than hand it to M7, whose scope **DD-130** settled; the bundle and
  the 18.0.0 notes follow, the seed untouched. It sent the constitutions' "tens of kilobytes"
  in §7. No boundary changed, so no fixture is owed. Pass: rule review at the strongest tier
  on the P2 edit and the no-change conclusion, Gemini 4 Neon at `-e high`: the conclusion and
  P2's unchanged force held; taken, a false "nearly all from D" in **DD-146**, the §7 entry's
  missing no-fork sentence, a 30-day rate read from a squash merge's parent, mixed KB units and
  a narrow Part 5. Left: `guard_ledger_rollover`'s comment still calls the cap a stand-in for
  read cost, a shipped-script churn for a comment.

### M6 — list the checks that can end without a verdict (measurement): done 2026-12-04

- **Why:** the ladder is green when no check counted a failure. **DD-072** found two checks
  that printed nothing over a defect. §3 shows every guard *section* printed a verdict on a
  green tree, which says nothing about checks that share a section.
- **Do:** for each check in `scripts/ladder.sh` and each repo-local guard, record whether it
  can return without printing `ok`, `skip`, `WARN` or `FAIL`, and whether that is by design.
  **DD-072**'s `mktemp` fix has shipped, so no decision is open to hand it to: a check that
  can end silent over a defect becomes a unit appended to this plan, one by design is
  recorded as such, and one no single unit resolves goes to §7 with its condition and a
  ledger row (§2, item 4). This unit repairs nothing.
- **Pass owed:** rule review, since it evaluates a change to guard semantics
  (**Session discipline** 10).
- **Acceptance:** each entry names the line and a replay; the list is appended here;
  `scripts/ladder.sh --guards-only` green.
- **What ran (2026-12-04, DD-148):** every function in `scripts/ladder.sh` and every script in
  `scripts/guards/` was read for its ends. The replay is `2026-11-10-queue-cycle-m6-replay.sh`,
  its output `2026-11-10-queue-cycle-m6-replay.out` beside it. It was taken on `8b6fd2e` with
  `--guards-only`. Each case plants one condition in a throwaway clone, or in a `git archive`
  export with or without a fresh `git init`, beside a control where it is caught. Lines are those
  of `scripts/ladder.sh` and the guard at `8b6fd2e`. Gemini 4 Carbon decided three forks: the
  fixes go to appended units and not to one; the commit windows are by design; and the
  placeholder guard is fixed in a unit. It added the ledger guard's untracked-volume gap. The
  rule review added the CRLF, git-failure, unreadable-file and no-commit ends, and split the
  repo-local half out of M6b into M6c.

  | Check | Silent end | Replay | Disposition |
  |---|---|---|---|
  | `guard_new_ledger_row_lengths`, which shares the ledger-cap section | 735: both caps 0. 736: no commit yet, or no git, so a never-committed ledger is not measured, against its own comment at 754 to 757. 748: no uncommitted ledger change, which is every clean-tree and CI run, or `git diff` failed. 759, 766, 790: a read failure, and 790 takes no non-numeric count. 768 to 769: `extract_ledger_rows`' awk status is unread. 806: no new row. | cases 4, 3, 2 and 13, 6, 5. Case 2 exits 0 over a committed 13-sentence row; cases 3, 6 and 13 print no line from this rung over the same row uncommitted. Read, not replayed: 759, 769, 790. | **M6a.** Over a defect at 736, 748 on a git failure, and every read failure. That committed rows are exempt is by design (`amh.conf`), and **DC-020** records the same HEAD baseline for the append-only guard. The silence about it is not. |
  | `guard_state_size`'s landing check, which shares the size-band section | 302: no git. 306, 309: a failed `git show` reads as an empty file. 308: raw byte sizes, so a CRLF checkout of the committed file never steps back to HEAD~1. 312: no committed state file, or the failed read. 313: no shrink from above the trigger, in its window. | case 7b exits 0 over an unlanded compression one commit before HEAD; case 7c exits 0 over one AT HEAD on a CRLF checkout. Control 7a fails it. Read, not replayed: 306, 309. | **M6b.** Over a defect at 306, 308 and 309. The window, HEAD or HEAD~1, is by design, as **DD-143** accepted it for the queue rung, which names it. The landing check is silent about it. |
  | `guard_secret_shapes` | 1099: an unreadable file reads as binary and is skipped behind the section's `ok` | case 11b exits 0 over a planted credential-shaped string at mode 000. Control 11a fails it. | **M6b.** |
  | `advisories` | 1919: `ok` waits on the global warning count, so another rung's WARN leaves the section empty. 1814: with no `origin/$DEFAULT_BRANCH`, its first two advisories skip without a word. | case 8 | **M6b.** Neither is over a failing defect, since every advisory is a WARN. Counting its own warnings alone would print `ok` over the two skipped ones, so M6b says they did not run. |
  | `advisories` | 1808: in CI, no section. 1809: off git, no section. | read, not replayed | 1808 is by design: the heading says "not run in CI", and a shipped fixture pins it. 1809 is stated nowhere. It loses no failure, since each advisory is a WARN. Recorded, no unit. |
  | `guard_state_structure` | 390: no state file | read, not replayed: `guard_state_size` FAILs the missing file one section above | By design. |
  | The verification set | no line inside its section | read, not replayed | By design: the closing ✓ or ✗ line is its verdict. |
  | `scripts/guards/placeholder-integrity.sh` | 66 to 67: `\|\| true` turns a failed or empty `git ls-files` into "none left unfilled", in an export with no `.git` or on an index or `safe.directory` error. 48 to 49: a failed template `grep` reads as no placeholder. 66 and 82: a C-quoted path, or an unreadable file, is skipped. | case 9b exits 0 over a planted `{{…}}`; control 9a exits 1. Read, not replayed: 48, 82. | **M6c**: a did-not-look printed as clean. |
  | `scripts/guards/ledger-append-only.sh` | 347 to 354: gated on `git diff HEAD`, which lists no untracked file and reads a failed diff as no change. 342 to 345: with no commit it says "nothing to compare". Either way, new rows skip its plan-path, row-cap and misfiled checks. | case 10b exits 0 over a row naming a plan file, against control 10a. Case 12 exits 0 over the same row before any commit. Case 13 renders the git failure as the guard's `ok`. | **M6c.** Its exit-0 lines are true of committed rows and silent about new ones. |

  Every other end prints a verdict, or exits 1 or 2 saying it checked NOTHING:
  `guard_queue_items`, `guard_ledger_rollover`, `guard_citations`, `guard_poison_tokens`,
  `guard_author_identity`, `guard_rail_selftests`, `guard_shipped_integrity`,
  `guard_claude_hook_shell`, and `guard_repo_local`, which prints one verdict per guard from its
  exit status. Among the guards: `bearer-fixture-construction.sh`, `config-schema.sh`,
  `copy-drift.sh`, `dist-drift.sh`, `doc-navigation.sh`, `manifest-drift.sh`, `path-refs.sh`,
  `shipped-citations.sh` and `version-lockstep.sh`. `adapter-set.sh` was read at its exits and
  skip paths only: each `[ -f ] || continue` defers to the existence loop at its top, and its
  zero-counters report checking NOTHING. This half is a reading; the rule review read it again.
  A line that does print `ok` over nothing is outside this list's question; M8c's class owns it.
  Pass: rule review at the strongest tier, Gemini 4 Neon at `-e high`.

### M6a — the new-ledger-row rung says what it judged: done 2026-12-04

- **Why:** M6's list, first row (**DD-148**). The rung prints nothing on a clean tree and in
  CI. It also prints nothing for a ledger never committed, whose rows become exempt history on
  the commit that adds them, and nothing on a failed read.
- **Do:** in `harness/templates/scripts/ladder.sh`, copied down to `scripts/`, with the
  manifest regenerated. Every end of `guard_new_ledger_row_lengths` prints a verdict: `skip`
  when both caps are 0, as `guard_queue_items` does, and a line naming the baseline (HEAD)
  when nothing uncommitted changed or no row is new. With no commit yet, every row is
  measured, as the comment at 754 to 757 already says for a base volume HEAD lacks. A failed
  read of a volume, a failed `git show`, a failed `extract_ledger_rows` or a non-numeric count
  FAILs. The window stays HEAD (**DD-148**).
- **Constraint:** existing fixtures are frozen (**Session discipline** 13). The shipped suite's
  `subject_no_git` and `subject_git_unreadable` assert exit 0 with no `.git` and with a corrupt
  index, so those two ends `skip` or WARN, saying the rung checked nothing; they never FAIL.
  `ledger_row_under_cap` refuses the cap names and `[0-9]+ byte` on a green line, and three
  assertions expect `checked 1 new ledger row(s) — <id>=`.
- **Pass owed:** rule review at the strongest tier. Its version follows §2 item 9, with the
  `harness/CHANGELOG.md` entry and the suite copied down. Approved in advance by §2 item 4, as
  a unit M6 appended.
- **Acceptance:** a shipped-suite fixture for each new behaviour, seen failing without it; the
  full ladder green.
- **What ran (2026-12-04, DD-149):** every end of the rung now prints a verdict, as **Do** says.
  Beyond the list, a HEAD naming no commit in a repository with history, which had read as no
  commit yet, now WARNs, and the volume filter matches `LEDGER_DIR` literally with git's path
  quoting off. Nineteen cases in the shipped suite fail against the
  ladder at `1d9e1e2` and pass against this one. The split, filter, quoting and broken-ref cases
  were also run against this ladder with only their own fix removed, and each fails there. The
  change rides the drafted 18.0.0 with a changelog bullet and an Upgrading sentence, and the
  suite and manifests were copied down. Pass: rule review at the strongest tier, Gemini 4 Neon
  at `-e high`: revise, every finding applied, the corrected diff not reviewed again.

### M6b — the ladder's other silent ends name what they did: done 2026-12-04

- **Why:** M6's list, rows two to four (**DD-148**).
- **Do:** in `harness/templates/scripts/ladder.sh`, copied down, with the manifest regenerated.
  (1) The landing check in `guard_state_size` reads a failed `git show` as a failure, not an
  empty file, and compares sizes without carriage returns, as `guard_queue_items` compares
  content. When it has nothing to judge it prints a line naming its window, HEAD or HEAD~1, or
  saying it had no baseline. (2) `guard_secret_shapes` FAILs a file it cannot read, as
  `path-refs.sh` does for a tracked one. (3) `advisories` prints its `ok` on its own warnings,
  and with no `origin/$DEFAULT_BRANCH` says its two branch advisories did not run. The windows
  stay as they are (**DD-148**).
- **Constraint:** as M6a's. `subject_no_git` and `subject_git_unreadable` hold here too, and
  `state_size_green_anchor` refuses "compression trigger", "rejection boundary" and `hard [0-9]`
  anywhere on a green run, so the new landing line names none of them (**DB-040**).
- **Pass owed:** rule review at the strongest tier. Its version follows §2 item 9, with the
  `harness/CHANGELOG.md` entry and the suite copied down. Approved in advance by §2 item 4, as
  a unit M6 appended.
- **Acceptance:** a shipped-suite fixture for each, seen failing without it; the full ladder
  green.
- **What ran (2026-12-04, DD-150):** every end of the landing check prints a line, as **Do**
  says. Its reads go through the tree first, so only `ls-tree` answers "absent", and a failed
  `ls-tree`, `git show` or `cmp` FAILs. Beyond the list, the sentence counter sees no sentence
  end before a carriage return, so the landing check counts sentences on a copy without them:
  the CRLF case otherwise landed at 0 sentences. The size band reads the same copy, Carbon's
  choice, so one section cannot warn and call the file within the band at once, and an
  unreadable state file FAILs where it printed `0 KB`. The secret scan fails a tracked file it
  cannot read, and off git any file, Carbon keeping FAIL over a sandbox that may deny a tracked
  file, with the line saying to run the ladder where the tree can be read. It names an untracked
  one in a `skip`, as `path-refs.sh` splits them. Twenty shipped-suite cases fail against the
  ladder at `073bf38` and pass against this one; a twenty-first, and the CRLF and off-git cases,
  fail with only their own fix removed. The counter's undercount elsewhere goes to M6d. The
  change rides the drafted 18.0.0 with a changelog bullet and Upgrading sentences, and the suite
  and manifests were copied down. Pass: rule review at the strongest tier, Gemini 4 Neon at
  `-e high`: revise, every finding applied but the broken-HEAD `skip`, the corrected diff not
  reviewed again.

### M6c — two repo-local guards stop passing over what they did not read: done 2026-12-04

- **Why:** M6's list, the last two rows (**DD-148**). Repo-local, so nothing ships.
- **Do:** (1) `scripts/guards/placeholder-integrity.sh` checks its listing's exit status and
  emptiness, as `path-refs.sh` does at 253 to 262, lists NUL-separated with `core.quotePath`
  off, and exits 1 when a template or live file could not be read. (2)
  `scripts/guards/ledger-append-only.sh` lists untracked volumes beside the diff, as the
  ladder's row rung does, exits 1 when the listing fails, and runs its new-row checks when
  there is no commit yet. Its HEAD baseline for committed rows stays (**DC-020**).
- **Constraint:** existing fixtures in `scripts/tests/` are frozen (**Session discipline** 13).
- **Pass owed:** rule review at the strongest tier: guard semantics. Approved in advance by §2
  item 4, as a unit M6 appended.
- **Acceptance:** a repo-local fixture for each, seen failing without it; the full ladder green.
- **What ran (2026-12-04, DD-151):** both guards now do what **Do** says, with one deviation:
  the placeholder guard names an untracked file it cannot read on every exit instead of failing
  it, as `path-refs.sh` splits them, so a sandboxed run stays green; a tracked one, a template
  and `harness/PLACEHOLDERS.md` fail. It reads `xargs`'s status as BSD and GNU report it, so a
  tree with no placeholder passes. Beyond **Do**, the ledger guard's volume filter now reads
  `LEDGER_DIR`, where it hard-coded `docs/`, and it exits 1 off git, when HEAD names no commit
  in a repository with history, and over a ledger with no row. With no commit at all every row
  is new, so `git init` over an export of this repository fails on its historical rows until
  the first commit, as the ladder's row rung does since M6a. Twenty-six cases appended to
  `scripts/tests/local-guards.sh`: twenty-five fail against both guards at `cc9fe23`, and the
  `xargs`-status, untracked-listing, literal and unquoted `LEDGER_DIR`, filter and no-row cases
  also against these guards with only that arm removed; no existing fixture changed. Pass: rule
  review at the strongest tier, Gemini 4 Neon at `-e high`: revise, every finding applied but a
  trailing `/` in `LEDGER_DIR`, which the ladder's rung shares, and the corrected diff not
  reviewed again.

### M6d — the sentence counter sees a sentence that ends a CRLF line: done 2026-12-04

- **Why:** found by M6b (**DD-150**). `count_sentences` joins lines with a space, so a sentence
  ending at a carriage return is followed by `\r`, never a blank, and is not counted. The
  Owner-queue rung strips carriage returns before it counts, and the landing check now does.
  The ledger-row rung and `protected_room` do not: on a CRLF checkout a long row can pass the
  sentence cap that fails it on an LF one, and what the protected sections hold is undercounted.
  `protected_room` also counts their bytes raw, where the size rung now counts without carriage
  returns, so its line can report more bytes than the file it is part of. The counter's own
  comment names the CRLF undercount as part of a deliberate leniency toward a lower count; a cap
  that passes on a Windows checkout what it fails in CI is what this unit weighs against it.
- **Do:** in `harness/templates/scripts/ladder.sh`, copied down, with the manifest
  regenerated, `count_sentences` reads a trailing carriage return as the end of its line, so
  every caller counts a CRLF file as its LF twin, and `protected_room` counts bytes without
  carriage returns.
- **Constraint:** existing fixtures are frozen (**Session discipline** 13).
- **Pass owed:** rule review at the strongest tier: guard semantics. Its version follows §2
  item 9. Approved in advance by §2 item 4, as a unit M6b appended.
- **Acceptance:** a shipped-suite fixture each for a CRLF ledger row and a CRLF protected
  section, seen failing without the change; the full ladder green.
- **What ran (2026-12-04, DD-152):** `count_sentences` drops every carriage return, not only
  one ending a line, as its callers' `tr -d` does, its comment no longer naming CRLF in the
  leniency, and `protected_room` counts the sections on a copy without carriage returns.
  Beyond **Do**, Carbon's choice: the new-row rung counts a row's bytes without carriage
  returns, and `extract_ledger_rows` trims a trailing line of carriage returns alone as blank,
  so a CRLF row is charged what its LF twin is; the rows stay raw on disk, so the ledger case
  still proves the counter's own fix. Four shipped-suite cases, a CRLF protected section, a
  CRLF row over the sentence cap, a CRLF row at the byte cap and a row with a carriage return
  after each terminator, fail against the ladder at `fc4bb35` and pass against this one, and
  each of the four arms fails a case with only that arm removed; no existing fixture changed.
  The change rides the drafted 18.0.0 with a changelog bullet and an Upgrading paragraph, and
  the suite and manifests were copied down. The review found four CRLF readings left; they are
  M6e, appended. Pass: rule review at the strongest tier, Gemini 4 Neon at `-e high`: revise,
  every finding applied but a failed `tr` in `protected_room` dropping the suffix, as a failed
  listing already did, and the corrected diff not reviewed again.

### M6e — the CRLF readings M6d left: done 2026-12-04

- **Why:** found by M6d's review (**DD-152**). Four more readings charge a CRLF file
  differently from its LF twin. `section_has_body` in the ladder reads a line holding only a
  carriage return as body, so a required section with nothing in it passes on a Windows
  checkout. `session-start.sh` sizes the state file raw against the compression trigger the
  size rung measures without carriage returns, so the session can warn where the ladder does
  not. The rollover's size figure counts the live volume raw. The repo-local
  `scripts/guards/ledger-append-only.sh` counts a new row's bytes raw and keeps a trailing
  line of carriage returns, while its header says it matches the harness's byte checks, so an
  uncommitted CRLF row at the byte cap fails it and passes the ladder's rung.
- **Do:** in `harness/templates/scripts/ladder.sh` and `session-start.sh`, copied down, with
  the manifest regenerated, the body test reads a line of carriage returns and blanks alone as
  empty, and the two sizes count without carriage returns; in the repo-local guard, row bytes
  and the trailing-blank trim follow the ladder's row rung.
- **Constraint:** existing fixtures are frozen (**Session discipline** 13).
- **Pass owed:** rule review at the strongest tier: guard semantics. Its version follows §2
  item 9. Approved in advance by §2 item 4, as a unit M6d appended.
- **Acceptance:** a fixture for each reading, in the shipped suite for the shipped scripts and
  in `scripts/tests/local-guards.sh` for the guard, seen failing without the change; the full
  ladder green.
- **What ran (2026-12-04, DD-154):** `section_has_body` drops blanks and carriage returns from a
  copy of the line before it calls it body; `session-start.sh` and the rollover rung count bytes
  through `tr -d '\r'`; the guard counts a new row's bytes the same way and trims a trailing
  line of carriage returns alone, as `extract_ledger_rows` does. Beyond **Do**, from the review: a
  failed read now speaks in both shipped sizes, the banner saying the state file was not
  measured and the rollover rung failing, each with a mode-000 fixture skipped where root reads
  it. Shipped-suite cases for a CRLF section of blank lines, a CRLF state file at the trigger
  with a control a byte over it, a CRLF volume's size and the two unreadable files, and a
  `scripts/tests/local-guards.sh` case for a CRLF row at the byte cap, fail against the scripts
  at `0d9e097`; each of the guard's two arms fails its case alone. No existing fixture changed.
  The shipped half rides the drafted 18.0.0 with a changelog bullet and an Upgrading paragraph,
  and the 18.0.0 note that no bootstrap changed now says how it did; suite and manifests copied
  down. Pass: rule review at the strongest tier, Gemini 4 Neon at `-e high`: revise, every
  finding applied but a numeric check on a count `wc` printed in the guard, a pre-existing path,
  and the corrected diff not reviewed again.

### M7 — P2 says what the analogy holds and where it does not: done 2026-12-04

- **Why:** P2 calls the analogy "load-bearing, not decorative". Read against the tree:
  - **the state file is not volatile.** It is committed, and P5's flush writes to it first.
    The volatile tier is the context window, which the table omits;
  - **read-only memory costs nothing to keep; the constitution is paid for every session.**
    "No number on it" rests on **DB-038**'s reasoning and not on the analogy;
  - **hardware relieves memory pressure by swapping to disk and ages a journal to tape.** AMH
    forbids rotating the state file and archiving the residue of a compression pass. Both
    rules are right, and the analogy points the other way;
  - **the runbook, plans, the guard's header and the configuration's comments have no tier.**
  P2 names three corollaries the analogy makes "self-evident" and then needs about ten
  paragraphs that it did not predict.
- **Settled by §2 item 7:** P2 keeps the analogy and its load-bearing claim as stated, and
  the unit adds the context window's role where it fits. Rev 3's other options (restating
  corollary (a), saying where the analogy stops, dropping the claim, the two axes) went
  past that answer and are not this unit's.
- **Touch:** `harness/src/10-principles.md`, then `scripts/build-dist.sh`, and
  `harness/CHANGELOG.md` (`docs/RUNBOOK.md` → **Change or add a harness principle**).
- **Pass owed:** rule review, at the strongest tier.
- **Acceptance:** the full ladder green, dist-drift included. No rule's force changes; the
  reviewer checks that.
- **What ran (2026-12-04, DD-155):** one paragraph after P2's corollaries names the store the
  table leaves out, the session's context window, as the processor's registers and cache:
  whatever a session reads from any tier enters it, its size is why each tier an agent must
  read is bounded, and nothing in it is durable, so what a session knows only there is kept once
  it is written into the repository and checkpointed under P5. The table, the corollaries and
  the load-bearing claim are untouched; the bundle and an 18.0.0 bullet follow, the seed
  untouched. Pass: rule review at the strongest tier, Gemini 4 Neon at `-e high`: revise; a
  draft that placed corollary (a)'s power loss in the context window, contradicting the table's
  volatile working memory, and implied an uncommitted state file survives, was reworded, two
  imprecisions tightened, and the corrected diff not reviewed again. No rule's force changed.

### M8 — state once what is now said in several places

Two units ran, M8a and M8c, both done 2026-12-04; each is the playbook above, rule review at the strongest tier,
and the full ladder, dist-drift included. M8b and M8d are dropped on M1's advice (§9, F16).

- **M8a — the reference with no target.** State the rule that "P20's companion" points at:
  prose must not imply a check no script performs, and each rule says which layer holds it.
  **D-010** is its row. P3 is the likely home. Acceptance adds: the three citations of §3.3
  resolve, and `grep -n -i companion harness/src/10-principles.md` finds none without a
  target.
- **M8b — the incident bar: dropped by M1.** It decides more proposals than any numbered
  principle and has no number. The owner's answer of 2026-11-10 is written down for the
  command guard only, in P13 (**DD-074**): a defect in what it already claims is a bug, and a
  widening is gated by what it newly refuses. Whether that rule reaches any other rail was
  M8b's question. Dropped because P13 already says every other rail keeps the incident bar,
  and the owner declined to widen it on 2026-11-13.
- **M8c — a check has three answers.** Clean, dirty and did-not-look, and the third never
  prints as the first. It is in P9's release line, **DC-002**, `scripts/guards/path-refs.sh`,
  the session banner and **DD-072**, and is stated as a principle nowhere. Acceptance adds:
  the places it is now said point at the new statement, and no rule's force changes.
  **Done 2026-12-04 (DD-156):** P3 ends with the rule, prose-only, saying which of fail, warn or
  skip the third answer takes stays each check's own design, and that a permission rail's
  direction stays P13's. P9's release line, P2's path-guard sentence, the scaffolds' banner and
  rail sections, two comments in `session-start.sh`, `path-refs.sh`'s verdict 3 and
  `docs/PROTOCOLS.md`'s fail-closed class point at P3; **DC-002** and **DD-072** are committed
  rows, so **DD-156** links them instead. The bundle, manifests and an 18.0.0 bullet follow.
  As the last unit, its commit made the closing triage: **DD-157** to **DD-159** record M8b, M8d
  and M9 with §7's reopening conditions, **DD-160** two of §7's findings, and **DD-147** already
  carried the third. Pass: rule review at the strongest tier, Gemini 4 Neon at `-e high`:
  revise, every finding applied, the corrected diff not reviewed again.
- **M8d — what a threshold is for: dropped by M1.** One principle in place of the sentence §3
  found in 11 files. The five ledger preambles are editable; the rows are not, and none need
  change. Dropped because each copy sits where its threshold is read: a principle in their
  place moves the sentence away from its point of use, and one beside them makes a twelfth.

### M9 — consolidate without renumbering: dropped by M1 (§9, F16)

- **Why:** P13 holds permission rails, guard design rules, deletion case law, the pre-push
  rail and the branch model. P6 is inside P0. P8 and P9 are one mechanism. P20 follows from P3
  and the incident bar.
- **Constraint:** §3's reference counts. Renumbering would touch shipped scripts and every
  adopter's citations.
- **Options, the running session choosing (§2, item 8):** (a) move only the branch model out
  of P13 under a new number at the end, and move the Windows spelling detail to the guard's
  header, which is already the authority on coverage; (b) also merge the pairs, leaving the
  old numbers as one-line pointers; (c) no change. Recommendation: (a).
- **Pass owed:** rule review, at the strongest tier.
- **Acceptance:** the full ladder green; every moved sentence appears at its destination; no
  number changes meaning.
- **Why dropped:** `amh.conf` and every adopter's copy cite P13 for the branch model, so moving
  it breaks their citations or leaves a pointer that saves nothing, and moving the Windows
  spelling detail into the guard's header churns a shipped script and its manifest for no
  reduction in what a session must read.

## 6. What this read hands to other plans

Recommendations only. Each belongs to the plan or queue item named, and none is a unit here.

- **Order across plans.** The research-gaps plan's evidence units (H5, H6a, H7) and its
  sandbox units (H4a, H4b) ahead of further guard arms, where a sandbox runs. 46 of volume D's
  first 72 rows concern the rails or redaction, and 20 of 45 changelog sections mention them.
  The owner dropped the cross-plan order item, G1 proposing the order (**DD-132**). Every
  research-gaps unit is done or parked, and M4b closes the research-gaps leftovers item.
- **The live plans' archive lines.** Under M3b the build-output plan drops "the session that
  merges the train archives it"; that edit is M3b's, not its own.
- **A stopping rule for guard arms.** M8b was proposed to supply it and is dropped (§7;
  **DD-138**).
- **H2's first candidate.** The constitution and its seed describe guard coverage in detail,
  and the seed is copied once while the scripts upgrade, so an adopter's constitution comes to
  describe an older guard. The obligation can stay and the coverage can live in the header.
- **The adaptation notes say the owner's touchpoints are "exactly three".** Here the owner
  also approves units, launches reviewers and subject runs, and decides versions. Whether that
  sentence is a goal or a description is the owner's to say; M3 is what would move practice
  toward it.

## 7. Parked

- **The subagent rail refuses a page fetch once** on a host that fetches through an agent
  type. Observed once (§3.1). One blocked turn per fetch; reopens if it costs a session more
  than that.
- **Full-ladder time, 790 s on 2026-11-10;** the ladder-throughput plan has since recorded its
  own figures (**DD-128**). No incident. Reopens if a session is recorded skipping the full
  ladder for its cost.
- **M8b, M8d and M9, dropped by M1** (§9, F16; **DD-138**). M8b reopens if a rail other than
  the command guard meets a proposal the incident bar cannot decide; M8d if two copies of the
  threshold sentence are found saying different things; M9 if a session is recorded misreading
  P13 for its length.
- **The constitutions' "tens of kilobytes" for a ledger volume at its cap,** in `AGENTS.md`
  and the seed's, which volume D outgrew at 214 of its 800 lines (M5b, **DD-147**). Reopens
  when a unit next edits either constitution's ledger-retrieval sentence, or an adopter reports
  reading a volume whole on the strength of that figure. No fork: it asks the owner for nothing
  and blocks no unit, since the rule the figure gives a reason for stands.

## 8. Not verified

- Anything about the downstream repository beyond §2 item 3's read of its clone at `f3938e3`.
- That a compression pass would fail to land. §3 measures the room; M2 runs the fold.
- Which rule opened each queue item. §3 counts headings and does not classify them.
- Anything on Windows or macOS, and any host but Claude Code on the web.
- Every remedy. Each is a design, not measured code.
- The reading of P2 in M7 is this session's, checked by no reviewer. M1's reviewer read the
  plan against §2 item 7 only.
- §4.1's classification is the reviewer's, read back against the headings, not against the
  sessions that opened them.
- That Tideo's queue stays small *because* of its item form. §3.2 compares one snapshot of
  each; neither queue's history was measured for it.
- How each live plan began. §1, item 7 reads each plan's own account of its origin; no chat
  record was consulted.

## 9. M1: review of rev 3 and how rev 4 answers it

Gemini 4 Neon at `-e high`, read-only, on a snapshot of `8312737`, verdict: revise, then adopt
every unit but M8b, M8d and M9. "Replayed" means this session ran the command and got the same
result; "read back" means it read the cited source.

| Finding | Re-checked by | Rev 4 |
|---|---|---|
| F1 (P1): M3b's acceptance grep matches this plan's own text | Replayed: the grep prints four lines of this plan | Grep anchored to status lines |
| F2 (P1): "a pass cannot land" no longer holds | Replayed: §3.3 | §3.3 added, §3.2 marked historical; M2 folds from `db69953` too, `ffdb33f` being unreachable |
| F3 (P1): the Windows item and the 11-item count are stale | Replayed: the queue's headings; read back **DD-134** | §2 item 5, M4b's Why and row; M4b clears the "(Owner queue)" pointers |
| F4 (P1): M3(a)'s one-item-per-plan control conflicts with **DD-137**; a count hides a fork | Read back: **DD-137**, `docs/STATE.md` | M3(a) leaves the item's form to Carbon; two gaming answers added |
| F5 (P1): routes through M3(b), (c), (d) and (a) | Read back: **Session discipline** 10, P13 | Four gaming answers added |
| F6 (P1): self-parking an approved unit; nobody makes M3b(c)'s commit; the tripwire matches any line | Read back: `scripts/ladder.sh` line 1593 | Two gaming answers added to M3b |
| F7 (P1): M4 omits the owner's idea, names the wrong seed file, and leaves the rung open to an unmarked paragraph | Read back: seed `docs/PROTOCOLS.md` lines 353 and 354, seed runbook headings, `amh.conf` | Option (g); ledger rows dropped as a procedure's home; rung notes; acceptance names the seed's `docs/PROTOCOLS.md` and both configs |
| F8 (P1): M5a's seed target does not exist | Read back: seed runbook headings | Retargeted to the seed's `AGENTS.md`; Carbon decides before the work |
| F9 (P1): M5b's pass contradicts **Session discipline** 10 | Read back: item 10 | Strongest-tier pass whatever the choice |
| F10 (P1): M6 hands its list to a decision that is closed | Read back: `scripts/ladder.sh`'s `mktemp` check; no queue item | M6 routes by §2 item 4; §1 corrected |
| F11 (P1): M7's options exceed §2 item 7 | Read back: §2 item 7, **DD-130** | M7 narrowed to the owner's answer |
| F12 (P2): §4 against the history; M3 does not cut the first rule | Read back against the headings; not against the sessions | §4.1 added; §4's last paragraph corrected |
| F13 (P2): M3, M3b and M4 cannot share one pass | Read back: **Rule-review protocol**, "a unit is what one reviewer saw" | Each gets its own pass |
| F14 (P2): stale figures across §1, §3, §6, §7, §8; M3b's heading names a declined rule | Replayed: §3.3 | §3.3, §6, §7, §8 and M3b updated |
| F15 (P2): M3 omits the bundle and the Upgrading note | Read back: the principle playbook | M3's Touch and Acceptance |
| F16 (P2): M8b, M8d and M9 fail P0 | Read back: P13's incident-bar paragraph, `amh.conf`'s topology comment | Dropped, each with a reopening condition in §7; M8a and M8c get binary acceptance |
| F17 (P3): the unit-prefix list is stale | Read back: `docs/plans/`, `docs/history/` | Corrected |

Not taken from the review: M2 dropping its own history classification. §4.1 covers only
2026-11-10 on, and M2 extends it.
