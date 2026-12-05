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
  nothing approved; the gap plan lists 2 findings, both proposed units, and the cc-safety-net plan
  none; G1, one review of both, comes first, and the gap plan's Status carries it.
- `2026-11-22-build-output-secret-scan.md`: a draft, no findings listed, B0 done; only B1, its gpt-6-astra `-e high`
  review, is approved (owner, 2026-11-22), and the plan runner runs it (its Status).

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

- 2026-12-05 — **Descriptive prose brought up to 18.0.0: the README's size claim and its
  `light`-era "Start smaller" section, its repo map and CI line, the bundle's reach, the
  placeholder kinds, the shipped-script count, the CONTRIBUTING legislation list, and no fixed
  count of owner touchpoints** (no ledger
  row: prose repair, no rule changed).
- 2026-12-04 — **CI's Linux job lints with shellcheck's `stable` release, as the session
  bootstrap does, and asserts it is the one on PATH; DD-162 closed** (**DD-164**).
- 2026-12-04 — **The shipped scripts lint clean under shellcheck 0.12.0: the 18 SC2337 sites read
  a process substitution and the SC2115 site a required name, none of them a live defect by
  measurement, riding 18.0.0; a here-string in `redact.sh`'s runtime parked** (**DD-163**,
  **DD-165**).
- 2026-12-04 — **The 18.0.0 train's first CI run fixed: M6c's `real-<tool>` fixtures become
  wrapper scripts, a uutils `sort` refusing its symlinked name, and the archived M2 replay's five
  directives also name SC2329, the owner's call; shellcheck 0.12.0's findings on `main` parked**
  (**DD-161**, **DD-162**).
- 2026-12-04 — **The queue-cycle plan retired: its M8c mark followed, the plan and its three
  replay scripts with their outputs moved whole to `docs/history/`, its line dropped** (no
  ledger row: no decision; its parked units and findings are **DD-156** to **DD-160**).
- 2026-12-04 — **Queue-cycle plan M8c: P3 says a check has three answers, clean, dirty and
  did-not-look, and the third never prints as the first, riding 18.0.0; the plan is finished and
  its parked units and findings left as ledger rows** (**DD-156** to **DD-160**).
- 2026-12-04 — **Queue-cycle plan M7: P2 names the store its table leaves out, the session's
  context window, the analogy and its corollaries unchanged, riding 18.0.0** (**DD-155**).
- 2026-12-04 — **Queue-cycle plan M6e: the required-section body test, the session bootstrap's
  state size, the rollover's size figure and the repo-local append-only guard's row bytes read a
  CRLF file as its LF twin, the shipped half riding 18.0.0** (**DD-154**).
- 2026-12-04 — **Queue-cycle plan M8a: P3 states the rule P3, P13 and P17 cited as "P20's
  companion": prose must not imply a check no guard or rail performs, riding 18.0.0**
  (**DD-153**).
- 2026-12-04 — **Queue-cycle plan M6d: the sentence counter, the protected sections' bytes and
  a new ledger row's bytes count a CRLF file as its LF twin, riding 18.0.0; four CRLF readings
  left go to an appended M6e** (**DD-152**).
- 2026-12-04 — **Queue-cycle plan M6c: the placeholder and ledger append-only guards fail a
  listing they could not take and a file they could not read, and check an untracked volume and
  a repository's first rows; repo-local, nothing ships** (**DD-151**).
- 2026-12-04 — **Queue-cycle plan M6b: the landing check, the secret scan and the advisories
  name what they did where they ended in silence, and the size rung reads CRLF as LF, riding
  18.0.0** (**DD-150**).
- 2026-12-04 — **Queue-cycle plan M6a: the new-ledger-row rung prints a verdict at every end,
  measures every row before a first commit and fails a failed read, riding 18.0.0** (**DD-149**).
- 2026-12-04 — **Queue-cycle plan M6: the checks that can end without a verdict listed, with
  `2026-11-10-queue-cycle-m6-replay.sh` and its output `2026-11-10-queue-cycle-m6-replay.out`
  beside the plan; five that can do so over
  a defect go to three appended units, M6a to M6c, and the commit windows stay; no rule changed**
  (**DD-148**).
- 2026-12-04 — **Queue-cycle plan M5b: the ledger's rollover boundary stays 800 lines, measured
  against volume D's one-line rows by `2026-11-10-queue-cycle-m5b-replay.sh`, its output
  `2026-11-10-queue-cycle-m5b-replay.out` beside the plan; P2 no longer says the cap keeps a
  search cheap, riding 18.0.0; the constitutions' "tens of kilobytes" parked** (**DD-146**,
  **DD-147**).
- 2026-12-04 — **Queue-cycle plan M5a: a topical ledger search prints one headline line per
  matching row across the volume chain, wrapped rows included, before any row is read whole;
  this runbook only** (**DD-145**).
- 2026-12-04 — **Queue-cycle plan M4b: the Owner queue triaged — G1 into both command-guard
  plans' Status, B1 into the build-output plan's, the backtick-quote and stand-down-exit
  decisions into the gap plan's findings list as F1 and F2, the research-gaps leftovers parked
  in the ledger; the release tag stays** (**DD-137**, **DD-144**).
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
