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
Adopted harness version: **AMH 18.1.0** — see `harness/VERSION`, the copy that counts.

## Current state

Release state: `scripts/session-start.sh` probes the declared version's tag every session.
`docs/LEDGER_D.md` is the live ledger volume.

Live plans, each in `docs/plans/`, where a unit starts only on the owner's explicit approval of
that unit, given for it or in advance when the plan was adopted:

- `2026-11-10-command-guard-gap-review.md` and `2026-11-09-cc-safety-net-borrowings.md`: drafts,
  nothing approved; the gap plan lists 6 findings, five proposed units and one fixed, and the cc-safety-net plan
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

**OPEN — tag `amh-v18.1.0` once the train carrying it merges** (Cut a harness release:
tagging is the owner's step). Check: `git ls-remote --tags origin amh-v18.1.0` — no output means
open.

**OPEN (2026-12-24) — constitution cost: is the fresh-context review what earns the spend?** (**DD-195**).
The middle arm cost 10% and 16% of the full arm's extra spend, but only the full arm, whose reviewer
caught one of the cases, met one unit's requirement. Options: (a) three runs each of the middle arm,
the middle arm plus one review, and the full arm on that unit, about $50 at list price (estimated);
(b) close at DD-195 and change nothing. Recommendation: (a), because one run per arm proves neither.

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

- 2026-12-24 — **Constitution replay, middle arm: 10% and 16% of the extra spend, guards green, the claim
  not shown; the kit and results are in `docs/history/2026-12-24-constitution-replay/`** (**DD-195**).
- 2026-12-24 — **The finished spill-guard plan moved to `docs/history/`; its outcomes are ledger rows** (**DD-173** to
  **DD-194**).
- 2026-12-24 — **Spill-guard plan S3b, its last unit: `redact.sh` recognises Slack's `xapp-`,
  `xoxe.xapp-` and `xwfp-` tokens, a bare `xapp-` only with a number behind it; the plan is
  finished and its four deferred units are ledger rows** (**DD-190** to **DD-194**).
- 2026-12-24 — **Spill-guard plan S3: `redact.sh` recognises `ABIA`, `ACCA`, `xoxe-` and the OpenAI key with
  a marker in it, and leaves DNA alone; Slack's `xapp-` and `xwfp-`, still missed, are the plan's finding
  F11, unit S3b; the unreleased draft goes from 18.0.2 to MINOR 18.1.0** (**DD-189**).
- 2026-12-22 through 2026-12-24 — **The 18.0.2 draft, folded: spill-guard plan S1, S1b, S1c, S1d, S1e,
  S2, S2b, S6a, S6d, S6e and S6f, the two fixes for hosts where bash cannot write a temporary file, the
  owner's advance approval of finding units and its end point, and the `amh-v18.0.1` queue item
  closed** (**DD-173** to **DD-188**).
- 2026-12-06 through 2026-12-14 — **The 18.0.1 train, folded: PATH shims that loop on a wrapper, a
  flaking queue-item case, scenario 04 under a host `tar` stand-in, the Freehand preprint and the two
  replays behind the open queue item on the constitution's cost, and the `amh-v18.0.0` queue item
  closed** (**DD-166** to **DD-172**).
- 2026-11-26 through 2026-12-05 — **The 18.0.0 train, folded, and the descriptive prose brought
  up to it afterwards: the queue-cycle plan rev 2 to M8c (a finding's default triage, a plan
  retiring on its own trigger, bounded Owner-queue items, checks that never end in silence, CRLF
  read as LF), the shipped suite's Windows harness fixes, shellcheck 0.12.0 with its CI pin, the
  owner's declines of M3(e), M3b(d) and the Gemini CLI live probe, and the `amh-v17.1.0` queue
  item closed** (**DD-130** to **DD-165**; the plan and its replays in `docs/history/`).
- 2026-11-23 through 2026-12-02 — **The 17.1.0 train, folded: the Gemini CLI and Antigravity
  adapter plan A0 to A5 with its live probes, re-probe and fixes, and the ladder-throughput
  plan T0 to T3** (**DD-111** to **DD-129**; both plans in `docs/history/`).
- 2026-11-22 — **Build-output secret scan, B0: a draft plan committed for a ladder rung that runs
  the secret scan over the build output an adopter names, a Resend redaction class and a seed
  sentence on client-exposed variables; B1, its review, is queued** (no ledger row: nothing is
  decided yet).
- 2026-07-25 through 2026-11-19 — **Everything before that, folded.** Founding through the
  17.0.0 draft, the research-gaps plan and its H4b follow-ups, the PR #75 review fixes and the
  pipefail race (**DD-001** to **DD-110**, **DC-020** to **DC-044**, and the volumes before
  them; `docs/history/`).
