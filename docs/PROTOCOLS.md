# PROTOCOLS — what binds every session

The procedures every session in this repository works under, whatever its task: `AGENTS.md`
sends every session here, and the change-type playbooks in `docs/RUNBOOK.md` route into these
sections. Editing this file is legislation — it is in `RULE_FILES`, and every change goes
through the **Rule-review protocol** below; the runbook's self-adaptation does not reach it.
The task-specific half — the module map, the playbooks, the host rails, CI triage — is in
`docs/RUNBOOK.md`.

## Session discipline (BINDING for every session)

1. **Strictly sequential.** No parallel subagents; one unit of work at a time. This includes
   review passes: the protocols below permit exactly ONE reviewer at a time, and it BLOCKS —
   you do not keep editing while it runs. Fanning out several reviewers because the tooling
   makes it easy is the exact failure this rule names (D-009).
2. **Small, shippable units.** About one focused hour, independently shippable, each with a
   hard **binary** acceptance check — never "looks right".
3. **Checkpoint invariant.** Every unit ends: STATE changelog line → acceptance green →
   commit → commit-metadata check → push. The changelog line comes FIRST so the ladder verifies
   the tree that is committed, not one a later edit changed. The check after the commit is
   `scripts/ladder.sh --guards-only`: its poison-token and author-identity rungs read commits
   in `origin/<default>..HEAD`, so the run before the commit cannot see the commit being made,
   and the git-native pre-push rail judges refs, never messages or identities. A failure there
   is fixed by amending the unpushed commit and running the check again; a WARN that either rung
   checked NOTHING (no `origin/<default>` to compare against) means the check did not happen —
   fetch the reference the warning names and re-run, or report that it did not run. Never start
   a second unit on top of an uncommitted first. Assume the session dies at any moment; an
   interrupted session must lose at most the unit in flight.
4. **You are the last reviewer.** The review protocols below are mandatory. There is no
   stronger pass behind you.
5. **Multi-unit work** persists an owner-approved plan file plus a STATE checklist; segments
   run sequentially and each ends shippable. When a plan retires (below), move it whole to
   `docs/history/` if it is worth retaining; otherwise delete it. Its durable outcomes live in changelog lines
   and ledger rows either way. Code cites ledger rows, never plans: an archived plan is a
   historical record, not permanent memory. **And no ledger row may cite a plan's PATH** — not
   in backticks, not as a link, not as a bare filename. A plan is provisional context, not
   permanent evidence, and the citation goes dead the moment the plan retires, in a row that can
   never be repaired. Record what the plan DELIVERED in the row; name the plan in prose if you
   must refer to it, in a form no path guard resolves. **A legacy citation does NOT pin its
   plan.** A row's immutability covers the row's text, not the lifetime or location of a file it
   names: the row keeps its historical wording and the plan completes the archive-or-delete step
   like any other. `scripts/guards/path-refs.sh` implements that — a citation must resolve in the
   tree where its row is authored, and a target that moves or disappears afterwards is historical
   path drift. On a checkout too shallow to show the commit that introduced the citing row, and
   with no default-branch baseline carrying it, that guard WARNs rather than guessing; a
   full-history checkout (CI uses `fetch-depth: 0`) answers it.

   **A plan retires on its own trigger, never on the forge's.** It is finished once every unit
   it holds is done, parked or declined. A unit on `main` or in a tag counts as done. Parked
   means set aside with a condition a session could observe that reopens it, and a unit the owner
   deferred on a stated condition counts; declined is the owner's. A unit stopped at a blocker or
   a fork (items 6 and 7), or parked unreviewed under the **Rule-review protocol**, waits on the
   owner and is not parked: it keeps the plan live, and so does a unit nobody has decided, an
   open draft's above all. Only the owner moves an approved unit to parked or declined, so no
   session retires a plan early. A finding's proposed unit the owner has not approved is a
   finding, which the closing triage below parks. The commit that settles the last unit retires
   the plan, after that triage: each parked unit becomes one ledger row naming its reopening
   condition, a declined unit keeps the record of its decline — a ledger row and, where one is
   due, a Decided non-items line, which owes its own pass — and the plan, with any file beside it
   that serves only that plan, is archived or deleted and its line dropped from
   `docs/STATE.md`. No merge, tag or release gates that, and the retirement travels in the train
   like any other change. **Leftovers do not pin a plan:** a reopened unit starts a new plan.
   **A plan a runner drives waits one commit,** where the runner reads each unit's done marker
   in the file: the last unit's commit makes the triage and the rows above and marks the plan
   finished on its `docs/STATE.md` line, and the next session that commits on a branch whose
   state file carries that mark moves the file and drops the line first, as a checkpoint of its
   own (item 3). A session the owner confined to other work leaves the mark for the next.
   Prose-only: whether every unit is settled is a judgement no check makes (P3), and the
   plan-orphan tripwire, which matches a plan's file name anywhere in `docs/STATE.md`, cannot see
   a retirement that was missed.

   **A plan keeps its own findings; the Owner queue does not.** What a plan's unit finds outside
   its scope is triaged in this order, and the first test it meets decides it:
   1. **What cannot wait, or only the owner can do, goes to the Owner queue at once:** a leaked
      credential, a red default branch, a blocker that survives a second retry (item 6), a fork
      that blocks the unit in flight, any of item 7's four fork kinds, and an external action
      only the owner can take, such as a merge, a tag or a forge setting, with its `Check:`.
   2. **A defect is fixed in the unit, unasked, only inside the plan's fix class.** The default
      class, which the owner may narrow or widen when adopting the plan and no session may widen:
      the script's own header or a ledger row states the behaviour, and that text predates the
      finding — a row written to state it does not count; a fixture reproducing the defect is
      seen failing first (item 13); nothing widens — a new list member, arm or judged surface
      is a widening (P13), never a defect; and the change is PATCH. The fix lands before the
      unit's pass runs, so that pass covers it, and a file the fix touches makes the unit owe
      the pass that file owes. A fix no pass would cover is not made unasked: a finding made
      after the unit's one pass has reported, which cannot be repeated (**Rule-review
      protocol**), or in a unit that owes no pass and touches no file that owes one, goes to
      step 3.
   3. **Everything else goes to the plan's findings list**, each entry with its disposition and
      a sentence saying why it is none of item 7's four fork kinds. The disposition is a proposed
      unit, which runs only on the owner's approval of it like any other unit, unless the owner's
      adoption of the plan approved such units in advance, and which owes the pass its change
      earns (item 10); or parked, with a condition that reopens it which a session could observe.
      A pass the unit owes that has not yet reported checks each sentence; the plan's closing
      triage reads the rest. A finding is never an Owner-queue item by default, and the list
      holds findings, not state.

   The plan's line in `docs/STATE.md` states how many findings its list holds, proposed and
   parked, as the plan file stands in the tree, and the unit that changes the list changes the
   count; the final chat message repeats each live plan's count beside the Owner queue. The
   count is a disclosure, never a target. **A measuring unit states beforehand the result that
   triggers its fix**, and the owner approves the trigger with the plan, both or neither; a
   trigger that does not fire still owes the planned fix's pass (item 10). The trigger rule
   binds a plan when it is adopted and does not reopen units already approved. **A plan closes
   by triage:** each finding on its list is fixed, declined into the ledger as a non-item, or
   left parked in a ledger row that carries its reopening condition, since the plan itself is
   archived or deleted; the closing chat message lists every finding not fixed. Declining is
   the owner's; a session fixes inside the class or parks. None becomes an Owner-queue item by
   default. Prose-only: no check can show that sessions follow this default, and nothing
   compares a count with its list.
6. **Recovery (bounded).** If the unit in flight has gone wrong: reset to the last green
   checkpoint, re-run the ladder to confirm green, re-attempt smaller — recording any durable
   lesson first. Recovery is not infinite: if the SAME blocker survives a second
   reset-and-retry with no real progress, stop. Reset once more to green (never end a unit
   red), record the blocker in the Owner queue, then close it like any unit — ladder, commit,
   commit-metadata check, push (item 3) — so the record survives session death, and end the
   unit. A gate that will not go green is either a real fix you are missing
   — diagnose it, do not just re-run it — or an owner fork. Neither is solved by burning the
   usage window. The stop is for a genuinely stuck blocker, never cover for abandoning a
   failure you could diagnose. Pushed checkpoints are immutable.
7. **Ask, don't assume.** Forks that are (a) irreversible or expensive to unwind, (b)
   user-visible behaviour with no spec to appeal to, (c) version-semantics ambiguous, or (d)
   process-reshaping are the OWNER's: stop at the last green checkpoint, record the fork with
   options and your recommendation under STATE → Owner queue → Open questions, then move to
   independent work. Genuinely unsure whether something is a fork? Treat it as one —
   escalation costs the owner one read; a wrong guess can cost a segment. Routine engineering
   judgement inside a unit's stated scope is NOT a fork. **A finding that is none of the four is
   not a fork, and it is not queued:** a plan's unit triages it under item 5, into the plan. A
   unit that belongs to no plan triages it the same way, with the ledger in the plan's place: a
   defect inside the default fix class is fixed under item 5's step 2, with no plan to widen
   the class; anything else gets a ledger row stating the
   condition that reopens it, with a Changelog pointer, and reaches the Owner queue only when it
   asks the owner for an action or a choice (**DD-043**). **An item's form:** one decision — the
   fork, its options, a recommendation — or one owner action, dated, with at most one `Check:`;
   a procedure it needs lives in the runbook or a plan section and its evidence in a plan section
   or a ledger row, and the item names where. Only the size is a rung: a new or changed item past
   `STATE_QUEUE_ITEM_SENTENCE_CAP` or `STATE_QUEUE_ITEM_BYTE_CAP` fails it (**DD-143**); the
   rest of the form is prose-only, being meaning. The final chat message restates the
   Owner queue — **each item tested first, never copied forward.** Run the `Check:` command an
   item carries and read its OUTPUT against the resolution the item states — not its exit
   status, which is a property of the command and says nothing about the item (a check written
   to detect the unresolved condition exits 0 precisely when the item is still open). Resolved
   means done in this session: delete it and record the outcome, rather than restating it with a
   caveat. An item with no check is restated as *unverified*, naming who settles it —
   **`Check:` is deliberately NOT a required field**, so its absence is information rather than
   an omission: it means no command settles this, which is worth knowing before you repeat the
   item to a human (**D-014**). Nothing
   enforces this and nothing may: a gate consuming "I checked" is the D-014 shape (DA-011).
8. **Verification disclosure.** Every commit body states which ladder rungs actually ran and
   names what could NOT be verified locally. The post-commit metadata check cannot be disclosed
   in the commit it judges; report it where the session reports its outcome. Disclosure of real
   actions, addressed to a human
   — never something a gate consumes (D-014).
9. **Establish coverage before reporting an absence.** Before you report that something does
   not exist or never happened, establish that the command you ran could have seen it, and say
   which artifact you searched. The tell is available before the claim: a local artifact was
   read and its answer reported as a property of the repository. `MERGE_MODE=branch-train` plus
   squash-merge means a whole train arrives as ONE commit and the branches are pruned, so the
   intermediate session commits are gone. `git log`, `git show`, `blame` and `tag` still show
   each merged snapshot and what changed between them — real evidence of what a merge
   delivered — but not what happened inside a train, in what order or why, and a search of them
   cannot establish that something never happened. For those questions the ledger and the STATE
   changelog are the surviving record (**DA-002**, **DA-003**). A pre-execution rail on `git
   log` was considered and declined: the defect is
   the generalisation drawn from the output, which no such rail can see. What was accepted
   instead is a line in the session banner — but that line reaches you only if your harness
   ran `scripts/session-start.sh`. Both first-class adapters wire that bootstrap; adapters
   without lifecycle-hook support still depend on this prose-only discipline.
10. **A unit owes the review of what it was set to change, never only that of the diff it
   ends with.** Decide which pass the unit owes — the adversarial pass, the rule-review pass,
   or a review its plan names — from the change it was planned or asked to make, before the
   work starts. A unit framed as evaluating whether to make a change owes that change's pass,
   because its outcome is that decision, and an asked unit's change is the ask as the owner
   wrote it, not the session's paraphrase of it. Keep the pass when the unit ends smaller, and
   above all when it concludes the change is not needed: the reviewer then gets what the unit
   was set to change, the conclusion and the evidence it rests on — the attempt, the
   measurement — but, as with a diff, not the author's argument for it; it works at the tier
   the planned change would have earned and replays that evidence first (item 11). "No code
   changed, so no review" is the shape to watch for. "Not needed" is the cheapest outcome a
   unit can reach, and if it also removed the review that would test it, doing less would be a
   route past every gate — the laundering of re-reviewing until a pass comes back clean,
   reached by shrinking instead (**DD-050**). Concluding "not needed" is an outcome the pass tests;
   redefining what a unit of an owner-approved plan was set to change is the owner's call
   (item 5). A unit that stops at a blocker (item 6) or a fork (item 7) has concluded nothing:
   it parks, and its pass waits with it. The commit body says what the unit was set to change
   and which pass that owed (item 8) — a disclosure nothing consumes. "A unit is what one
   reviewer saw" counts passes; this item says which pass is owed. The acceptance ladder still
   follows the tree — a docs-only result runs `--guards-only` — because the ladder checks what was
   committed, while the pass checks a judgement. Prose-only: which pass a unit owes is decided
   from intent, which no guard can read.
11. **A decision says whether its evidence was measured, estimated or reported.** A ledger row,
   commit message or report that rests a decision on a number or an outcome — a diff size, a
   line count, "it came out longer", "it does not reproduce" — says how it got it: measured,
   naming the command, with its input kept where the reviewer can reach it until the pass
   reports; estimated by reading; or reported by someone else, naming who. A past tense is a
   measurement claim: "it came out longer" asserts that an attempt was built. A measurement
   nobody can replay reads as an estimate. A ledger row outlives every session branch, so it
   carries the number and the command themselves and names no branch, as item 5 rules for a
   plan's path. Where a pass is owed its reviewer replays what it can (item 10); elsewhere the
   reader is the only check. Prose-only, and it must stay so — nothing in the artifacts tells
   an estimate from a measurement, and a required "measured:" field would be filled either
   way (**D-014**); the sentence stays a disclosure because nothing consumes it (**DD-050**).
12. **A branch that outlives its squash merge is merged, never rebased.** Under
   `MERGE_MODE=branch-train` the forge squashes a train into one new commit, so a session branch
   that keeps going afterwards no longer contains the default branch and the forge reports it as
   diverged. A rebase would rewrite pushed history and need a force-push, and both are hard
   boundaries. Find the branch's last commit the squash carried: if
   `git diff <that commit> origin/<default>` prints nothing, the branch already holds all of it,
   and `git merge -s ours origin/<default>` records that with no file changed. If it prints
   anything, run an ordinary `git merge origin/<default>` and resolve it. Either way a plain push
   follows, and `git merge-base --is-ancestor origin/<default> HEAD` exiting 0 confirms it.
13. **A fix's fixture is written before the fix, and existing fixtures are frozen for the
   fix.** (a) For a defect in anything a suite here covers (the shipped suite, `scripts/tests/`,
   `conformance/selftest.sh`), write the fixture that reproduces it and run the suite against
   the unchanged code before any fix is written. It must fail for the reason the report names:
   a failure on a typo or an unrelated assertion has reproduced nothing. Then write the fix.
   The fixture committed is the fixture that was seen failing: one edited after the fix was
   written is run against the unfixed code again, which is the stash check the playbooks
   already require and this item does not replace. The failing fixture is never committed on
   its own; the unit ends green, with the fixture and the fix in one commit (item 3). Where a
   defect cannot be reproduced in a fixture, the commit body says so and says what was done
   instead. (b) A fixture that existed before the fix is not the fix's to change. Changing,
   skipping, loosening or deleting one is a second decision, and that includes its helpers and
   anything that decides whether it runs. A fixture changed to make way for a fix is covered
   whichever unit changes it. That unit owes the rule-review pass, which a guard-fixture diff
   owes already and which this item extends to every suite named in (a). The reviewer gets the
   old fixture, the new one, and the defect report as it was received (or the reproduction,
   where the session found the defect itself), and judges whether the old fixture was wrong by
   the rule it tests, never by the fix. Where the unit already owes that pass, it is the same
   pass. Adding a fixture is not covered. The reason for both: a fixture written after the fix
   is written from the fix, and the stash demonstration (**D-008**) does not tell the two
   apart, because such a fixture fails without the fix too. The same session may write both.
   Order keeps the fixture from asserting whatever the fix's code happens to do; it does not
   keep the fixture from sharing the session's diagnosis. Prose-only: nothing records the
   order, and no guard reads the diff for a changed fixture. The commit body says the fixture
   was seen failing first and names any existing fixture the unit changed, a disclosure nothing
   consumes (item 8, **DD-073**).

## Adversarial review protocol (MANDATORY for diffs the fixtures cannot see)

The fixture suite sees guard *verdicts*. It does not see: shell quoting and word-splitting,
`set -u` interactions, hook payload parsing, filesystem edge cases (spaces and non-ASCII in
names, empty files, binaries), git-state edge cases (no remote, shallow clone, detached HEAD,
first commit), or terminal output that could leak a value. A diff touching those areas gets a
second, hostile read of the FULL diff after the ladder is green — in a **fresh context**
(subagent or clean invocation) given the diff, this checklist and tree access, but NOT the
author's reasoning. The context that wrote a diff is anchored on its own rationale. Scale the
reviewer's model tier to the diff. Self-review is the fallback only where no fresh context
can be spawned. A unit set to make such a change owes this pass even when it ends without one;
the reviewer then reviews its conclusion (**Session discipline** 10).

Hunt these classes concretely. The first five are real bugs already shipped in this repo,
with their ledger rows; the last two are carried from the harness's own history and have not
(yet) bitten here — marked as such, because a checklist that overstates its provenance invites
the reader to discount all of it:

- **`local` list expansion order** — `local s=$1 n=${#s}` expands `${#s}` *before* `s` is
  assigned, so it explodes under `set -u`. Split the declaration (D-006).
- **Matching a word anywhere instead of in position** — scanning every token for `push`
  flagged `git commit -m "never git push --force"`. Match the subcommand, not the word (D-007).
- **A stored literal that makes a file fail its own scan** — secret-shaped fixtures must be
  generated at runtime (D-004).
- **Value leakage in a diagnostic** — a guard that reports *what* it matched instead of
  *where* defeats itself. Report file and position only.
- **Silent skips that look like passes** — a word-split file list drops names with spaces; an
  absent tool "skips" instead of failing in CI; a missing ref makes a guard vacuous.
- **Fail-closed rails** — a guard that blocks on malformed INPUT gets disabled, not fixed.
  Rails fail open on an odd command; the layers beneath them catch what leaks through. The
  direction reverses for the guard's OWN failure: when a scanner cannot read the command at
  all, nothing was judged, and reporting that as clean is the worse error (**DC-002**; P3's
  three answers). Ask which of the two a new arm is about — "your input is strange" fails
  open, "I did not manage to look" fails closed.
- **Guard/prose lockstep** *(inherited, not yet seen here)* — a constant in a script and the
  number stated in prose must move together. When they disagree the code says what the system
  DOES; it does not settle what the value SHOULD be (see the constitution's ground-truth
  note).

Verdict goes in the commit body ("adversarial pass: clean"). Understand exactly what that
string is: prose for a human reader, checked by nothing, and **not** evidence the pass
happened — an agent that skipped the review can type it just as easily. Write it anyway, and
write it honestly: the attestation ban forbids *machinery* built on a self-report, not a
disclosure nothing consumes (D-014). If a guard, a CI step or a merge checklist ever starts
requiring the string, that is the violation — delete the requirement, not the sentence.
Findings get fixed before the commit and ledgered if durable, and the ladder runs again on the
corrected tree before that commit (Session discipline 3); when a class becomes
mechanically testable, encode it as a fixture and retire it from this list — the pass holds
only what the fixtures cannot see.

## Rule-review protocol (MANDATORY for binding-rule and guard diffs)

Diffs changing this harness's legislation — `AGENTS.md`, this file,
`CONTRIBUTING.md`, guard semantics **and** their fixture suite, the rail scripts, the session
bootstrap, ledger preambles, adapter permission rails, and anything under
`harness/templates/` — get the same fresh-context pass at the **strongest available tier
regardless of diff size**; a three-line rule edit can carry a semantic bomb. A unit set to
change legislation owes the pass even when it ends without a diff (**Session discipline** 10).
**No self-review
fallback:** a session that cannot spawn a fresh context parks the rule change for the human.
"Cannot" means *capability* — no subagent mechanism, no clean invocation available. It does
NOT mean a standing instruction told you not to spawn one: that is a policy the owner can
lift, so ASK before parking, and record the answer. Treating a policy as a capability limit
would park every legislation change forever while the runbook's playbooks still expect the unit to
finish. **Three bounds on the pass** — they are what keep it a gate instead of a process that eats the
unit (D-015):

- **Concurrency: one reviewer at a time, blocking.** A review is a gate, not a background job;
  fanning out several is the parallel-subagent failure the session discipline forbids (D-009).
  You do not keep editing while it runs.
- **Iteration: ONE pass per unit.** Triage the findings, apply them, re-run the LADDER on the
  corrected tree (a check, not a second review), ship. Do NOT review the
  corrected diff again — re-running until a pass comes back clean turns the gate into a loop
  that launders a diff into looking approved, and each lap costs a whole context for shrinking
  returns. Fixes too large to ship unreviewed mean the unit was too big.

  **Three bounds on what "a unit" may mean, because the sentence above was Goodhart-open for as
  long as it stood alone (D-018, closed by D-035).** "Split it" is an instruction about what to
  do NEXT TIME, and read as permission it lets a session relabel a corrected diff as a fresh
  unit and claim a second pass — the exact laundering the paragraph forbids.

  - **A unit is what one reviewer saw.** Not what you meant to build, and not what the commit
    message calls it: the unit is the diff you handed to the pass. Everything descended from
    that diff — the fixes for its findings, the fixes for those fixes — belongs to the same
    unit permanently, however large it grows or however different it ends up looking.
  - **Splitting is a decision made BEFORE the pass, never after seeing its findings.** You may
    divide work into two units and give each its own pass, decided while both are unreviewed.
    Once findings exist, that route is closed: if the corrections are too big to ship
    unreviewed, they are too big to ship. "The fixes turned out large" is evidence the unit
    was misjudged, not a licence.

    **Parking is the exit, and it has to be executable or this bound is a trap** — with (a)
    forbidding a second pass and this clause forbidding the ship, a session that could not
    park would have no legal move at all. So parking overrides the hold: **commit the work
    and push it**, with the commit body saying plainly that the unit is unreviewed and why,
    and put it in the Owner queue naming the branch. Uncommitted work cannot be parked, and
    losing it is worse than a branch that says what it is. The owner may then authorise a
    fresh pass on the parked unit — that is the ONE way a unit gets a second reviewer, it is
    the owner's to grant and never the session's to assume, and the grant goes in the ledger.
  - **A pass that did not report is not a pass.** If the reviewer died, was killed, or returned
    nothing because it never ran, the unit is unreviewed and its replacement is that unit's
    FIRST pass, not a second one. Judge this from the artifact and never from the reviewer's
    own say-so: a completion marker is a self-report, and P3 bans machinery that consumes one.
    Before treating a reviewer as dead, confirm it has actually stopped — a live pass mid-run
    looks identical to a stalled one from the outside, and replacing it while it works gives
    you two reviewers editing under each other, which the concurrency bound above forbids.

  **Ask each pass for falsifiable claims, and replay them.** "I checked the coverage" is
  unfalsifiable and worth nothing; "I deleted this branch and the suite stayed green" is a
  claim you can re-run in the time it takes to read it. Ask for findings in that form, replay
  the ones a decision rests on, and treat what survives replay as the finding — a mutation that
  silently failed to change the file reports exactly as green as a fixture that cannot fail.
- **Depth: one level of meta.** The reviewer reports, the session triages, the human
  arbitrates. Nobody reviews the reviewer.

**Spawning the reviewer is not a question for the owner.** It is what this protocol already
requires, so do not ask permission each time — spawn it, and escalate the *diff's substance*
if something genuinely needs a human. (The "ask before parking" clause above is narrower: it
applies only when a standing instruction appears to forbid subagents outright.)

**Codex invocation.** In a Codex repository that installs the project-scoped custom agent,
select `amh-rule-reviewer` for this pass and give it the actual uncommitted diff; it will inspect
the applicable rule sources and fixtures in the tree. This is a convenience, not a new review
standard: any genuinely fresh context at the strongest available tier remains valid, including
for agents that do not support Codex profiles. A live parent permission override can propagate
to subagents and broaden the runtime sandbox; the reviewer's own instructions still forbid
edits even in that case. The result remains human-readable prose, and no guard, script, or
decision procedure may consume a “review complete” statement as evidence.

**While the pass is in flight the diff stays green, uncommitted and unpushed.** A harness that
prompts for a commit on every idle turn does not override the gate: hold, say so once, and do
not re-explain every turn. Green-but-reviewed-pending is a normal state, not a stall — the
checkpoint invariant budgets for losing exactly the unit in flight, and the ladder's own
warning says the pass happens BEFORE the commit. The hold lifts the moment the pass reports:
triage, apply, re-run the ladder on the corrected tree, commit — applying findings changes the
tree, so the checkpoint's "the tree verified is the tree committed" reopens.

Routine `docs/STATE.md` edits are exempt, EXCEPT its rule-bearing sections — Decided
non-items, the Owner-queue **Protected section** preamble, and the length-guard pointer, which
asserts its own binding force. Its compression rules moved to **Working-memory compression**
below and its Owner-queue test rules to **Session discipline** 7 above; both destinations are
inside `RULE_FILES`, which the sections left behind still are not.

The reviewer hunts these rule bug classes:

- **rule contradiction** — the new rule against an existing binding rule; and, for a ledger
  pointer, whether the verb describes the real relationship — `Superseded by` on a row whose
  principle still stands misdirects every later reader, and the guard checks only the form;
- **prose/guard lockstep drift** — a number or behaviour in prose diverging from the constant
  or logic that enforces it;
- **Goodhart-ability** — the rule can be satisfied while defeating its intent (the STATE
  micro-trim hole is the worked example: it is why the landing check exists);
- **enforcement asymmetry** — prose implies a check no guard performs. Say "prose-only", or
  add the check;
- **citation validity** — cited ledger rows exist AND actually support the claim. The
  citation guard scans configured implementation paths, not doc prose, so the "actually supports" half is checked only
  here;
- **agent-agnosticism regression** — the rule silently assumes one agent's machinery,
  filenames or environment variables.

**Scope of the tripwire vs scope of the protocol.** `RULE_FILES` in `amh.conf` is
file-granular, so the two do not coincide — and pretending they do is how a rule quietly stops
binding:

- `docs/STATE.md` and `docs/LEDGER.md` are **not** in `RULE_FILES` even though their preambles
  are legislation. They change in nearly every unit and the tripwire cannot fire on a section;
  warn fatigue would kill it. Their rule-bearing sections are **prose-only** — you are on your
  own there.
- `docs/PROTOCOLS.md` is listed and every line of it is legislation, so the warning is never a
  false positive there.
- `docs/RUNBOOK.md` **is** listed wholesale, so fixing a stale playbook — which its
  self-adaptation rule *requires* in the same change — trips the warning. Accepted false
  positive: the alternative is section-granularity this tooling does not have. Say in the
  commit that the diff was operational, and move on.
- `amh.conf` is listed because it defines the thresholds, the poison tokens and `RULE_FILES`
  itself. A scope list that excludes the file defining the scope list is not a scope list.

The tripwire only *surfaces* that this protocol applies; reviewer attention is the
enforcement. One level of meta only: the reviewer reports, the session triages, the human
arbitrates. Nobody reviews the reviewer.

**On the size of the constitution.** No byte cap governs `AGENTS.md`: the defect is kind, not
size, and a cap over live legislation would only invite shaving rules to make room for kept
narrative. What stands in is a reader, not a check — the `RULE_FILES` advisory is a local,
WARN-only, uncommitted-diff-only courtesy that says the protocol applies; the reviewer is the
enforcement.

## Incident: leaked credential

Before an incident, know the rail's shape: `scripts/command-guard.sh` carries a consolidated
**what this guard does NOT catch** block in its header — interpreters outside its enumerated
reader list, wrappers it does not strip, `eval`-constructed and encoded commands, heredocs and
window limits. Read it there rather than reconstructing it from the scanners, and treat a green
check as "no mistake this scanner recognises", never as proof a command was safe. An agent whose
harness provides no pre-execution hook has no command rail at all.

Containment outranks the checkpoint invariant.

1. **Stop.** Never repeat the value again — not in STATE, the ledger, chat or a diff. Refer
   to it by key name only.
2. **Owner queue immediately:** key name, where it landed (SHA / file / log), exposure
   window. Push nothing new containing it.
3. **The owner rotates the credential FIRST.** Rotation is what ends the exposure; the value
   stays burned even after cleanup.
4. **Then** the owner decides on a history rewrite — the one sanctioned exception to
   never-rewriting-pushed-history, scoped to removing the secret, **owner-executed, never by
   an agent**. The force-push rail stays in place for agents; the owner lifts it for
   themselves.
5. **Afterward:** a concise ledger row capturing the durable lesson, not the whole incident
   narrative; archive a larger narrative under `docs/history/` and point to it from the
   `docs/STATE.md` changelog. If a guard or deny rail could have caught it, add one with a
   fixture.

## Acceptance ladder

**One command: `scripts/ladder.sh`** — fast pre-flight guards, then the full verification set.
CI invokes this exact script, so there is no hand-maintained lockstep between what the agent
runs and what CI runs. `--guards-only` covers docs-only changes in seconds.

| Configuration key | Behavioral category | Action point |
|---|---|---|
| `STATE_WARN_KB` | trigger | crossing it makes compression mandatory |
| `STATE_HARD_KB` | rejection boundary | crossing it fails the state-size rung |
| `STATE_COMPRESS_TO_KB`, `STATE_COMPRESS_TO_SENTENCES` | post-action ceiling | a compression result must satisfy both |
| `STATE_EDIT_DELTA_BYTES` | trigger | a shrink at or above it is treated as a compression pass |
| `STATE_QUEUE_ITEM_SENTENCE_CAP`, `STATE_QUEUE_ITEM_BYTE_CAP` | rejection boundary | crossing either rejects a new or changed Owner-queue item |
| `STATE_QUEUE_ITEM_PATTERN` | item boundary | a match opens an Owner-queue item at a paragraph's start, or on any line when it ends in a blank, as a list marker does |
| `STATE_PROTECTED_SECTIONS` | measurement only | each FAIL naming the post-action ceilings reports what those sections hold |
| `LEDGER_ROW_SENTENCE_CAP`, `LEDGER_ROW_CHAR_CAP` | rejection boundary | crossing either rejects a new row |
| `LEDGER_LINE_CAP` | rollover boundary | a later row starts a new volume |
| live-ledger byte size | measurement only | the rung reports it and never judges it |

At every authoring action point, boundaries determine when machinery intervenes, not how much
content an author should produce.

**What the working-memory size rung prints — and what it deliberately does not.** It names
whichever of `STATE_WARN_KB`, the two post-compression ceiling keys and `STATE_HARD_KB` a verdict **turns on**,
and nothing on a verdict that turns on none: the rejection boundary and the post-action ceilings on the hard-cap fail, the
compression trigger and the post-action ceilings on the over-cap warn, the post-action ceilings on each landing fail, and **no threshold at
all** on the plain `ok`, which reports the file's size and stops. The landing `ok` likewise
reports how far **below the post-action ceilings** it landed, in bytes and in sentences, rather than the
ceiling — a measurement, not a score, since a file gutted to stubs prints a large one and passes.
Read the units off those verdicts rather than assuming one: the caps are byte sizes, and the
ceiling is a byte size AND a sentence count that a landing satisfies together. Together they are a binary post-compression acceptance check: passing establishes only that
`docs/STATE.md` is not obviously oversized. It does not establish concision, correct scope,
information quality, or that the file is well-compressed, and it provides no size to write toward (**DC-003**, corrected by **DC-044**). This is 8.0.0's change and it reverses part
of what 5.2.1 said:
that release was cut to record that the landing line names the post-action ceilings, which was true and is now
deliberately not, because the anchor turned out to cost more than the description bought
(**DB-040**). Every verdict that does print a configured value prints it **verbatim**; only the
landing lines add arithmetic — in bytes where the size keys are in KB, and in sentences beside
it. A printed number is still
never a value to copy into prose — quoting one back makes a fourth copy of a config key, the
drift class **DB-022** names and no guard here catches (**DB-025**) — and the source to read a
threshold from is `amh.conf`, which is now the answer for every threshold on a green run rather
than for the post-action ceilings alone.  Two exceptions keep this honest rather than wider than it is: the boot
banner still prints the state file's size against the **compression trigger**, on purpose, because it is read
before a session writes; and the small-edit-above-the-cap `ok` names `STATE_EDIT_DELTA_BYTES`,
the threshold that verdict turns on. Each FAIL that names the post-action ceilings also says how
much of them the sections in `STATE_PROTECTED_SECTIONS` hold and what that leaves, and when
those sections alone fill either ceiling, that no fold can reach them and relief is the owner's
(**Working-memory compression**) — always inside the FAIL, never as a WARN of its own. This paragraph lives here rather than in `docs/STATE.md`
because a description of a guard's output is not working memory and should not be charged to a
byte cap (owner, 2026-08-11, **DB-029**). The rules it used to sit beside have since followed it
here — see **Working-memory compression** below; what remains in the state file is a pointer.
It describes the
three size verdicts of `guard_state_size`, its landing `ok` and what its ceiling FAILs add, and
not the rung's other lines; read the function when it and this disagree.

## Working-memory compression

The rules for compressing `docs/STATE.md`. They live here, and not in the file they govern,
because they are legislation rather than working memory: a block that changes only by the
rule-review protocol was being charged against a byte cap whose whole purpose is to force
*volatile* content out. Measured rather than estimated, since the measurement is the half a
later reader can audit (**DB-023**, **DB-025**): the length-guard preamble was 1,865 bytes and
the Owner-queue preamble 634, so 2,499 of the post-action ceilings’ 9,216 went to text no
compression pass may touch — a bit over a quarter, and the same defect **DB-028** measured at
a fifth for the length-guard block alone. Owner, 2026-08-25, on the precedent of **DB-029**,
which moved the guard-output description into **Acceptance ladder** above on 2026-08-11. This
does not widen that grant: relocating a passage out of working memory stays the owner's call,
one grant at a time.

**The destination is what separates this from repeal.** The ledger and `docs/history/` would
have been repeal — they are retrieval storage nobody reads whole, and a live rule there binds
nothing (AMH P2). This file is reachable from the constitution's progressive-disclosure list
and binds every session, and `scripts/guards/doc-navigation.sh` checks the pointer/heading
pair — including the pointer left behind in `docs/STATE.md`, which is what **DB-029** could not
say of the first relocation ("the pointer left behind is prose only"). Be exact about the rest,
because overstating enforcement is itself the **D-010** class: this file is in `RULE_FILES` and
`docs/STATE.md` is not, but that tripwire is a local, WARN-only, uncommitted-diff-only courtesy
CI never runs — a reader, not a gate. And the move did cost something real: the read that used
to be unavoidable because the rules sat in the file you were editing. The pointer is weaker
than that. The guard keeps it from vanishing, not from being ignored.

**Thresholds.** `STATE_WARN_KB`, both post-compression ceiling keys and `STATE_HARD_KB` live in
`amh.conf`, deliberately **not** restated here as numbers: nothing checks this prose against
the config, so a restated number is a drift class no guard covers (**DB-022**). Which of them
the size rung prints, and why a number it printed is never a copy to quote back, are in
**Acceptance ladder** above.

**When to compress.** Compress by lifecycle, not by file size: as soon as a stage is complete,
fold its narrative and route its durable lessons even when the file remains below the compression trigger.
The compression trigger is only the point above which a compression pass is mandatory before further
substantive work; the rejection boundary remains a byte-only failure boundary. A typo fix above the soft
cap is allowed and still owes the pass (**D-027**).

Here, boundaries determine when machinery intervenes, not how much content an author should
produce.

**How far.** After compression, this file contains only current state, unresolved Owner-queue
items, immediate operational gotchas, and concise Changelog pointers. The configured byte and
sentence values are post-compression acceptance ceilings, satisfied together (**DC-003**), not
instructions about how much prose to retain. Passing both establishes only that the result is not
obviously oversized; it does not establish concision, correct scope, information quality, or that
the file is well-compressed. There is no reward for keeping text merely because
space remains, no preferred landing size, and no need to add, preserve or reshape content to
approach either ceiling. A substantially smaller file is equally successful — and often better
— when it retains everything live.

**How.** Decide each fold by whether the stage is complete, never by proximity to a number.
Fold completed stages into concise Changelog pointer lines, move durable lessons to the ledger
before deleting their narrative, and retain only immediate operational gotchas. Do not merge sentences, replace punctuation, remove useful qualifiers, or otherwise rewrite
solely to change either counter. If a draft approaches a limit, reconsider whether it contains
multiple ledger lessons, debugging chronology, completed state, or material that belongs in
history. Never shave clauses until the guard goes quiet, and never cut text into another file — moving a passage OUT
is not compression, it is the owner's call, and it has now been granted exactly twice: the
guard-output description (owner, 2026-08-11) and this section (owner, 2026-08-25).
A pass may compress an open Owner-queue item's prose and never drops one: the decision or owner
action it asks for, its date, its `Check:` and the pointer to where its detail lives all survive,
and an item compressed until it no longer asks anything has been dropped. Closing an item stays
the owner's (**Session discipline** 7).

**When folding cannot land.** If folding every completed stage and compressing open items' prose
still leaves this file above either post-action ceiling, the fold has run out: stop substantive
work and ask the owner for relief. Restore the file to its last green state rather than commit a
pass that cannot land, then put the ask in the Owner queue with what a fold could and could not
remove; that edit only grows the file, which the landing check never fails. If the file is past
the rejection boundary even so, no green commit exists: say so in the final chat message and
commit nothing further. Do not shave to get under. The ceilings' FAIL says how much of them the protected sections
(`STATE_PROTECTED_SECTIONS`) hold and, when they alone fill a ceiling, that relief is the owner's;
its figure counts only those sections, so a smaller remainder can still be too little, and the
judgement is yours (**DD-143**).

**What may be in `Current state` at all — the content rule beside the size rule.** Compression
decides how much survives; this decides what is eligible. Three categories, and only the first is
unqualified truth here:

1. **Repository-controlled** — true of the checked-out tree until another repository change alters
   it: the version the tree declares, implemented behaviour, tracked active work, the live ledger
   volume — the VOLUME, never its latest row id, which every append moves and no sentence
   follows. This is what `Current state` is for.
2. **World-controlled** — can change with no change to the tree: whether a branch merged, whether a
   remote tag or release exists, PR and CI status, deployments, remote branches, forge protection
   settings. Never cached here as current truth.
3. **Historical observation** — a past external fact kept because it is still useful, scoped in the
   sentence to when or where it was observed so it cannot read as present status.

Apply the test before writing a sentence: *would it still be accurate if this same commit were
cloned tomorrow, under another branch name, after forge state had moved?* If not, route it. Where
a live probe already computes the fact, point at the probe rather than copying its output —
`scripts/session-start.sh` prints the release-tag state every session, so the state file names the
probe and not its last answer. Where a session cannot inspect the setting (branch protection, a
remote's configuration), state the expectation or the unresolved owner action without claiming to
have observed it. Where the resolution is an external action, it belongs in the Owner queue with
its `Check:`, not in `Current state`.

Two limits, so this is not read wider than it is. The scope is `Current state`; it does not reach
the Changelog or the ledger pointers, which are historical storage by construction — a dated line
calling a train "unreleased" records when it was written, and no session owes a re-validation of
what a past row said. And it
is **prose-only** — no guard reads a State sentence for temporal validity, none is proposed, and
making startup or a rung grep this file for forbidden phrases is a decided non-item, because the
discriminator is meaning and P3 forbids building a gate on that.

**What the ladder does not check.** It checks sizes, structure, repeated headings (**D-034**) and
the size of a new or changed Owner-queue item (**DD-143**), and nothing else — not whether what
survived is any good, not whether what survived is still *true*, not whether an item asks one
thing, and not whether you dropped an open Owner-queue item. Never drop one.
