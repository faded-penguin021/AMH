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
Adopted harness version: **AMH 18.0.2** — see `harness/VERSION`, the copy that counts.

## Current state

Release state: `scripts/session-start.sh` probes the declared version's tag every session.
`docs/LEDGER_D.md` is the live ledger volume.

Live plans, each in `docs/plans/`, where a unit starts only on the owner's explicit approval of
that unit, given for it or in advance when the plan was adopted:

- `2026-11-04-spill-guard-borrowings.md`, adopted, ten findings, none parked: F1 to F8 fixed as
  units S1b, S1c, S2b, S1d, S6d, S1e, S6e and S6f, F9 and F10 moved to the gap plan.
  S1, S1b, S2, S1c, S2b, S6a, S1d, S6d, S1e, S6e and S6f done; S3, the last, approved, to run under the
  plan runner, with its own review, its forks decided by Gemini 4 Carbon; a finding about shell
  parsing goes to the gap plan, one about a credential shape is added there as an approved unit (its
  §2, items 4 to 9; **DD-176**, **DD-179**, **DD-187**). S4, S5, S6b and S6c deferred.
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

**OPEN — tag `amh-v18.0.2` once the train carrying it merges** (Cut a harness release:
tagging is the owner's step). Check: `git ls-remote --tags origin amh-v18.0.2` — no output means
open.

**OPEN (2026-12-06) — continue measuring the constitution's cost, or close the question?**
(**DD-169**, **DD-170**). Two pilot replays found no correctness effect, spend ×1.7 and ×8.1, and
the ledger's value unmeasured. Options: (a) a middle arm (minimal rule file plus the guard rung)
and units whose right answer rests on a ledger row; (b) close at DD-170. Recommendation: (a),
the middle arm first, because it is cheapest and could keep the hygiene without most of the spend.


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

- 2026-12-24 — **Spill-guard plan S6f: a redirection behind a command, glued to an operand or between
  an option and its value, no longer hides the hook file or the deletion from its one-time advisory;
  in PowerShell it still does, the gap plan's finding F6; folded into the unreleased 18.0.2** (**DD-188**).
- 2026-12-24 — **The spill-guard plan got an end point: S6f, then S3; its shell-parsing findings F9 and
  F10 moved to the gap plan as proposed units G15 and G16** (**DD-187**).
- 2026-12-24 — **Spill-guard plan S6e: `>|x`, `>&log`, `{fd}>log` and an `&>log` inside a command no
  longer hide the command from every rail of the command guard; an unquoted substitution in front of the
  subcommand (`git -C $(pwd) push --force`), which still does, is the gap plan's finding F5, unit G16; folded into the unreleased 18.0.2** (**DD-186**).
- 2026-12-24 — **Spill-guard plan S1e: an escaped blank or quote in an input redirection's target no
  longer hides a secret file from the command guard; a quote inside the target's name, and an escaped
  blank in the home directory of an `.npmrc`, which still do, are the gap plan's finding F4, unit G15; folded into the unreleased 18.0.2** (**DD-185**).
- 2026-12-24 — **Spill-guard plan S6d: a redirection in front of a command no longer hides it from the
  interpreter and hook-file advisories or from the ladder-`tail` warning; `>|`, `>&file` and `{fd}>` in
  front of a command and `&>file` inside one, which take it past every rail, and a redirection glued to an operand are the plan's
  findings F7 and F8, units S6e and S6f; folded into the unreleased 18.0.2** (**DD-184**).
- 2026-12-24 — **Spill-guard plan S1d: an escaped quote inside a `$'…'` word no longer hides the rest
  of the command from the command guard; where the guard may misplace such a word it reads the command
  both ways and the stricter verdict wins; an escaped blank or quote in a redirection's target, which hides
  a secret file, is the plan's finding F6, unit S1e; folded into the unreleased 18.0.2** (**DD-183**).
- 2026-12-24 — **Spill-guard plan S6a: the command guard reads past the options of `sudo`, `nice`,
  `time`, `command`, `exec`, `nohup` and `builtin`, so `sudo -u root rm -rf /` gets the verdict `rm -rf /`
  gets; a redirection in front of a command, which hides it from two advisories, is the plan's
  finding F5, unit S6d; folded into the unreleased 18.0.2** (**DD-182**).
- 2026-12-24 — **Spill-guard plan S2b: `redact.sh` redacts a private key's body behind `git grep` on a
  revision, context lines without a number, and a path with a blank or a colon, where the key's header
  line starts with the same text; folded into the unreleased 18.0.2** (**DD-181**).
- 2026-12-24 — **Spill-guard plan S1c: a credential typed as a `$'…'` word is recognised in a refusal,
  the advisory state and its report, or its name is withheld; no rail judges by the decoded text; an escaped quote in
  such a word hiding the rest of the command is the plan's finding F4, unit S1d; folded into the
  unreleased 18.0.2** (**DD-180**).
- 2026-12-24 — **The spill-guard plan's findings run as units instead of queueing: F2 and F3 are
  units S1c and S2b, and later ones are approved in advance** (**DD-179**).
- 2026-12-24 — **Spill-guard plan S2: `redact.sh` redacts a private key's body when `grep`, `cat -n`,
  `nl` or a diff puts a prefix on each line, a grep location counting only behind a header line that
  starts with one; three shapes outside that grammar listed as the plan's finding F3; folded into the
  unreleased 18.0.2** (**DD-178**).
- 2026-12-24 — **Spill-guard plan S1b: the destructive advisory's state files, its report and the
  ladder's repeat of it no longer hold a token from a deletion's target; a line that was filtered
  is keyed on a digest; folded into the unreleased 18.0.2** (**DD-177**).
- 2026-12-24 — **The spill-guard plan made ready for the plan runner: S1b approved to run first,
  forks to Gemini 4 Carbon, each unit's review, done marker and close spelled out** (**DD-176**).
- 2026-12-22 — **The command guard judges PowerShell commands, commands with a heredoc and hosts
  with no Python 3 where bash cannot write a temporary file: the gap plan's finding F3, fixed;
  folded into the unreleased 18.0.2** (**DD-175**).
- 2026-12-22 — **`redact.sh` and the output-redaction hook keep working where bash cannot write a
  temporary file, and `redact.sh` refuses when its pattern list is empty or incomplete; folded into the unreleased
  18.0.2. DD-165 superseded; the same defect in the command guard is the gap
  plan's finding F3** (**DD-174**).
- 2026-12-22 — **Spill-guard plan S1: a command guard refusal no longer repeats a token: every
  name from the command goes whole through `redact.sh` before it is shown, and is withheld when
  the filter fails; drafted as PATCH 18.0.2. The runbook's Antigravity paragraph names the
  stand-down exits as the gap plan's finding F2. The `amh-v18.0.1` queue item closed, the tag
  seen on `origin` at `a67aeae` that day** (**DD-173**).
- 2026-12-14 — **The shipped suite's no-cap queue-item case stops failing when a fixture's random HEAD
  hash holds `800`: its needle counts the digits only where no hex digit touches them;
  folded into the unreleased 18.0.1 at the owner's choice** (**DD-172**).
- 2026-12-14 — **The scenario-04 arm builder checks scenario 03's world out with git and copies
  it with `cp`, so its refused link survives a host `tar` that saves outward links as files; a
  selftest case builds the arm under such a stand-in `tar`. DD-168 superseded; a macOS-only
  link-target comparison in an older case parked** (**DD-171**).
- 2026-12-06 — **Two pilot replays of the constitution-cost question: no correctness effect,
  spend ×1.7 and ×8.1, the ladder catching hygiene only; the queue item now asks whether to
  continue** (**DD-170**).
- 2026-12-06 — **The Freehand preprint (arXiv 2612.02442) read against AMH, and a git-only look
  at a downstream repository's history: overhead measured, correctness not; a controlled replay
  queued for the owner** (**DD-169**).
- 2026-12-06 — **The shipped suite's PATH shims no longer loop on a wrapper that runs "the next
  one on PATH": a shim for a script chains to the next copy through a one-file directory, and a
  chain of only scripts exits 127; drafted as PATCH 18.0.1, a per-case wall-clock bound and compiled wrappers parked.
  The `amh-v18.0.0` queue item closed, the tag seen on `origin` at `d0ed26e` that day**
  (**DD-166**, **DD-167**; the conformance self-test's failure under a host `tar` stand-in parked,
  **DD-168**).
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
