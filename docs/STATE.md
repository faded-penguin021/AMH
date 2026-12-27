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

- `2026-11-10-command-guard-gap-review.md`: rev 3, every unit of its §4.1 approved (owner, 2026-12-26, **DD-213**) and run by the
  plan runner in its §4 order; its Status names the next unit. G9a's commands are in
  `2026-11-10-command-guard-gap-review-g9a-corpus.txt`. 22 findings listed: eight with an approved unit, five
  parked and nine fixed.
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

**OPEN — decide whether a disk device or a mirroring `rsync` may be denied for good** (2026-12-25). The command
guard gives `dd` and `mkfs` on a device, and `rsync --delete` onto `/` or a home directory, a one-time advisory
(**DD-207**); a review asked for a permanent denial, which **DD-018** and **DD-106** keep to the present spellings.
Options: keep the advisory, or extend the permanent list to one group or both. Recommended: extend it to `rsync` only:
67 of 754 public commands write a device, often as the task itself, and none mirrors onto `/` or a home directory.
Check: `scripts/command-guard.sh --machine --command 'rsync -a --delete src/ /'` — exit 0 means open.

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

- 2026-12-27 — **Command-guard gap plan G5a: a leading slash, a query string or `http://` no longer gets a forge call past
  the rail that denies its plain spelling; F22 filed as unit G26** (**DD-227**).
- 2026-12-26 — **Command-guard gap plan G21: a private key or an env file behind a backslashed Windows path no longer passes, and
  a search for `process\.env` still does** (**DD-226**).
- 2026-12-26 — **Two faults of G3 that only CI showed: the no-Python reader lost a carriage return on Git Bash, and a
  python3 that exits unread put a pipe error on the hook's stderr** (**DD-225**).
- 2026-12-26 — **Command-guard gap plan G15: a quote inside the name of a redirection's target, or an escaped blank in a
  home directory's name, no longer hides a secret file** (**DD-224**).
- 2026-12-26 — **Command-guard gap plan G3: the hook refuses a shell call whose command it cannot read, and a lone surrogate
  or a description that is the word `command` no longer hides one** (**DD-223**).
- 2026-12-26 — **The command-guard gap plan adopted, every unit of it, and its first eight code units, folded: G2, G16, G20,
  G17, G9a, G18a, G18b and G19, with their findings filed as units G20 to G25; the self-test no longer spends the
  session's `.env` advisory, and the long-escape fixture's limit is 60 seconds** (**DD-213** to **DD-222**).
- 2026-12-25 through 2026-12-26 — **The cc-safety-net plan, folded: G1's review of both guard plans, units N2 to N9b, and
  the plan moved to `docs/history/` with its reports and corpora** (**DD-196** to **DD-212**).
- 2026-12-22 through 2026-12-24 — **The 18.0.2 draft that became MINOR 18.1.0, folded: the spill-guard plan, finished and moved to
  `docs/history/`, the two fixes for hosts where bash cannot write a temporary file, the owner's advance approval of finding
  units and its end point, and the `amh-v18.0.1` queue item closed; the constitution replay's middle arm did not show the
  claim, and the owner closed that item with the full constitution kept** (**DD-173** to **DD-195**; the replay kit in
  `docs/history/2026-12-24-constitution-replay/`).
- 2026-12-06 through 2026-12-14 — **The 18.0.1 train, folded: PATH shims that loop on a wrapper, a
  flaking queue-item case, scenario 04 under a host `tar` stand-in, the Freehand preprint and the two
  replays behind the queue item on the constitution's cost, and the `amh-v18.0.0` queue item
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
