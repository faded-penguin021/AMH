# STATE — project state & session memory

> **Length guard.** Thresholds are in `amh.conf`; the rules for compressing this file are
> `docs/PROTOCOLS.md` → **Working-memory compression**, and they bind whether or not you follow
> this pointer. Read them before any edit that takes this file over the compression trigger.
>
> **Tree-relative.** That same section says what may be in `Current state` at all — the Changelog
> and ledger pointers below are historical storage and are exempt: what stays true of the
> checked-out tree, never world-controlled status (merged, tagged, released, PR and CI state,
> deployments, remote branches, forge settings) as current truth. Point at a live probe instead
> of storing its last answer, route an unresolved external action to the Owner queue, and scope a
> retained past observation to when it was observed. Prose-only — no guard judges it.

## Project

The AMH meta-repository — source of truth for the harness and its reference instance, which runs
byte-identical copies of the scripts it ships; `AGENTS.md` describes both and is read in full
every session.
Adopted harness version: **AMH 18.0.0** — see `harness/VERSION`, the copy that counts.

## Current state

Release state: `scripts/session-start.sh` probes the declared version's tag every session.
`docs/LEDGER_D.md` is the live ledger volume.

Live plans, each in `docs/plans/`, where a unit starts only on the owner's explicit approval of
that unit, given for it or in advance when the plan was adopted:

- `2026-11-04-spill-guard-borrowings.md`, adopted, no findings listed: S1, S2, S6a and S3 approved on 2026-11-10, to
  run in that order, each with its own review and its version settled when its behaviour is
  final (its §2, items 4 and 5); S4, S5, S6b and S6c deferred.
- `2026-11-10-command-guard-gap-review.md` and `2026-11-09-cc-safety-net-borrowings.md`: drafts,
  nothing approved, no findings listed in either; G1, one review of both, comes first (Owner queue).
- `2026-11-10-queue-cycle-and-memory-tiers.md`, rev 4, adopted, 3 findings listed, all parked (its §7): M1,
  its review, M2, its measurement, M3, the finding triage, M3b, the retirement trigger, and M4, the queue-item bound, are done, and every unit runs but M8b, M8d and M9, which it advised against (**DD-138**). The plan runner runs
  it on this branch, with Gemini 4 Carbon deciding its forks and no unit adding to the Owner
  queue (**DD-137**).
- `2026-11-22-build-output-secret-scan.md`: a draft, no findings listed, B0 done; only B1, its gpt-6-astra `-e high`
  review, is approved (owner, 2026-11-22), and the plan runner runs it (Owner queue).

Operational gotchas:

- A poison token in a squash-merge message suppresses the release commit's CI run entirely. Edit
  the squash message before merging; the guard checks branch commits, not the forge's message
  (**DC-040**).
- Nothing checks that every version with a changelog entry got a tag, so a merged release can
  sit untagged with every rung green (**DA-010**); `git ls-remote --tags origin` settles one.

## Owner queue

> **Protected section.** Never delete it, and never silently drop items during compression.
> Items leave only when done, answered or triaged — then delete the item and record the outcome
> as a Changelog line or a ledger row. An item's form, how to test it before restating it, and
> why the final chat message must: `docs/PROTOCOLS.md` → **Session discipline** 7.

**OPEN — decide whether to plan a fix for a quote inside backticks.** Bash ends a backtick
substitution at the first unescaped backtick, quotes or not, while every walker in the command
guard reads a `'` inside one as opening a string that hides the rest; no plan covers it, the
guard's header names it, and it reaches heredoc bodies too (**DD-059**).
Check: `scripts/command-guard.sh --command "echo \`echo 'x\`; printenv"` — exit 0 means open.

**OPEN — the research-gaps plan's remaining decisions; the plan itself is archived in
`docs/history/`.** Whether P6 admits retiring a compensation stays open until one is proposed,
with H5's classification as input (**DD-082**). H8 stays parked: measure an adopter verification
or output failure, reopened only on a recorded adopter incident or an explicit owner exception to
the incident bar. Its advice was one step in `harness/templates/AMH-ADOPT.md` §4 and the seed
`verify.sh` comments that exercises the product as a user would, with green output short and
failures loud; a reopened H8 gets a new plan and keeps strongest-tier rule review. No check
settles it.

**OPEN — run G1, one gpt-6-astra `-e high` review of both command-guard plans,
`docs/plans/2026-11-10-command-guard-gap-review.md` and
`docs/plans/2026-11-09-cc-safety-net-borrowings.md`, then decide adoption of both together and
which units** (owner, 2026-11-10, with N1's mandate, the gap plan's §2, item 2).
Check: `scripts/command-guard.sh --command 'rm -r ~'` — exit 0 means that gap is still open.

**OPEN — run B1, one gpt-6-astra `-e high` review of
`docs/plans/2026-11-22-build-output-secret-scan.md`, then decide on rev 2** (owner, 2026-11-22).
The review's first question is whether the incident bar admits the plan at all (its §2, item 2).
No check settles it.

**OPEN — decide whether the command guard's stand-down exits answer Antigravity.** An unreadable
payload or an early exit answers nothing, which that host takes as allow (owner, 2026-11-25: its
own item). Check: `printf '%s' '{"toolCall":' | scripts/command-guard.sh` — exit 0 with no
output means open.

**OPEN — tag `amh-v18.0.0` once the train carrying it merges** (Cut a harness release:
tagging is the owner's step). Check: `git ls-remote --tags origin amh-v18.0.0` — no output means
open.



## Decided non-items (don't re-litigate without new evidence)

A pointer index, not an argument: **read the cited row before reopening any of these**, because
the row is where the reasoning lives and these lines are deliberately too short to re-litigate
from.

- **Pre-3.0.0:** templated shipped scripts, assurance levels, a packaged CLI, broad
  doc-fact/link guards, section-granular `RULE_FILES`, machine-consumed self-attestations, a
  `git log` rail under branch-train, failing ledger caps, hook-invocation detection, a shipped
  config-schema guard, a `BRANCH_PREFIX` push check (**D-002**, **D-010**, **D-014**, **D-023**,
  **DA-001**, **DA-003**, **DA-022**).
- **RFCs:** capability/profile/probe machinery and a second setup extension (**DA-024**); run
  receipts, transport, CI artifact and status tool (**DA-025**); five provenance-defective
  scenarios and their YAML/oracle/report machinery (**DA-026**).
- **Later:** the top-decile warning (**DB-040**, **DC-003** the adopted alternative); a
  constitution byte cap (**DB-038**); a Python-write advisory (**DC-007**); the 2026-08-10 review
  proposals (**DB-024**); a guard that opens a file to classify it (**DB-027**); a configurable
  ledger-id prefix (**DC-015**); ledger immutability across commits (**DC-020**); a guard that
  judges a State sentence's temporal validity (**DD-006**).
- **2026-11-19:** a payload-parser fix for a non-UTF-8 code page until a host can test it
  (**DD-069**); a guard for a fix that changes an existing test until an incident earns one
  (**DD-073**); a `find` arm for the permanent targets, N8 (**DD-018**); all three **DD-106**.
- **2026-12-03:** a Gemini CLI live probe, the CLI being deprecated (**DD-131**).

## Changelog

One line per shipped change or completed unit (newest first). Details live in the cited ledger
rows — this section is a pointer index, not a narrative.

- 2026-12-04 — **Queue-cycle plan M4: a new or changed Owner-queue item fails past 5 sentences or
  800 bytes, and each state-size ceiling FAIL says what the protected sections hold; the item's
  form in Session discipline 7, the seed, both configs and P9, riding 18.0.0** (**DD-143**).
- 2026-12-03 — **Queue-cycle plan M3b: a plan retires on its own trigger — the commit that
  settles its last unit archives it, no merge gating, a parked or declined unit leaving as a
  ledger row, a runner-driven plan one commit later — in Session discipline 5, the seed, P2 and
  P16, riding 18.0.0; the build-output plan's archive trigger reworded** (**DD-142**).
- 2026-12-03 — **Queue-cycle plan M3: a non-fork finding gets a default other than the Owner
  queue — the plan's findings list, a fix class chosen at adoption, triggers stated beforehand,
  and triage at a plan's close — in Session discipline 5 and 7, the seed and P8, P9 and P16;
  the 17.1.1 draft re-headed as MAJOR 18.0.0** (**DD-140**, **DD-141**).
- 2026-12-03 — **Queue-cycle plan M2: the state file's pressure and the queue's flow measured,
  with `2026-11-10-queue-cycle-m2-replay.sh` and its output `2026-11-10-queue-cycle-m2-replay.out`
  beside the plan; no rule changed** (**DD-139**).
- 2026-12-03 — **Queue-cycle plan M1: Neon's review folded as rev 4, re-taken figures and the
  queue's history added, M8b, M8d and M9 dropped** (**DD-138**).
- 2026-12-03 — **Queue-cycle plan handed to the plan runner: Carbon decides each fork, no unit
  adds to the Owner queue, M4b moves each queue item into the plan that carries it, and the M1
  item left the queue** (**DD-137**).
- 2026-12-03 — **The shipped suite's Windows harness defects fixed, drafted as PATCH 17.1.1:
  wrapper-script shims, strict native symlinks, a byte-exact `--json` decode and
  `core.longpaths` for two long-path cases; a native run of the final suite on Git Bash gave 300
  passed, 0 failed, so the Windows queue item closed. The unit's second rule-review pass breached
  "ONE pass per unit"** (**DD-134**, **DD-135**, **DD-136**).

- 2026-12-03 — **The Windows suite failures investigated: both causes seen are in the suite's own
  harness, the guard's no-Python path there still unmeasured; the queue item restated with them,
  and the finished 17.1.0 train's Changelog lines folded** (**DD-133**).
- 2026-12-03 — **N1's cross-plan order dropped, G1 proposing the order; the Windows exit-127
  item kept in the queue** (**DD-132**).
- 2026-12-03 — **The owner declined M3(e), M3b(d) and the Gemini CLI live probe; the probe item
  closed, Antigravity being probed already** (**DD-131**).
- 2026-12-03 — **Queue-cycle plan rev 3: the owner's answers to its §2, provisional adoption of
  every unit pending M1, and Tideo's Decided non-items move measured** (**DD-130**).
- 2026-12-03 — **Housekeeping: the `amh-v17.1.0` queue item closed, the tag seen on `origin` at
  `db69953` that day; the adapter and ladder-throughput plans archived to `docs/history/`; the
  queue-cycle plan's §2 item 11 and M4b table brought up to date** (no ledger row: no decision).
- 2026-11-23 through 2026-12-02 — **The 17.1.0 train, folded: the Gemini CLI and Antigravity
  adapter plan A0 to A5 with its live probes, re-probe and fixes, and the ladder-throughput
  plan T0 to T3** (**DD-111** to **DD-129**; both plans in `docs/history/`).
- 2026-11-26 — **Queue-cycle plan rev 2: the owner's four points on the queue's size, Tideo's
  item form, unapproved drafts and plans held live by a leftover, with re-taken measurements
  and two new units, M3b (a plan retires on its own trigger) and M4b (triage the open queue)**
  (no ledger row: nothing is decided yet).
- 2026-11-22 — **Build-output secret scan, B0: a draft plan committed for a ladder rung that runs
  the secret scan over the build output an adopter names, a Resend redaction class and a seed
  sentence on client-exposed variables; B1, its review, is queued** (no ledger row: nothing is
  decided yet).
- 2026-07-25 through 2026-11-19 — **Everything before that, folded.** Founding through the
  17.0.0 draft, the research-gaps plan and its H4b follow-ups, the PR #75 review fixes and the
  pipefail race (**DD-001** to **DD-110**, **DC-020** to **DC-044**, and the volumes before
  them; `docs/history/`).
