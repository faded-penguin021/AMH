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
  `2026-11-10-command-guard-gap-review-g9a-corpus.txt`. 21 findings listed: ten with an approved unit, four
  parked and seven fixed.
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

- 2026-12-26 — **Command-guard gap plan G19: `cmd /c "rd,/s,/q,C:\"`, `cmd //c"rd …"` no longer hide a deletion, `\*` there is denied for good, and `echo "${x:-"a <<EOF"}"`
  is not refused; three misreadings found beside them are unit G25** (**DD-222**).
- 2026-12-26 — **Command-guard gap plan G18b: in PowerShell an empty here-string, `-Path:C:\` in front of a pipe, `\*` and
  `\Users`, and `pwsh -Exec Bypass -Command` no longer hide a deletion from the command guard; two misses found beside them are unit G24** (**DD-221**).
- 2026-12-26 — **Command-guard gap plan G18a: a redirection in a PowerShell command, glued, in front or `2>&1`, no longer
  hides the command or its target from the command guard** (**DD-220**).
- 2026-12-26 — **Command-guard gap plan G9a: `rm -r` is judged as `rm -rf` is, a Windows path under a second `git -C` is
  read as it stands, and `python3.12` and `pypy3` are interpreters like `python3`** (**DD-219**).
- 2026-12-26 — **The long-escape fixture's time limit is 60 seconds, not 30: a slow CI host took 30, and the same commit passed on a rerun.**
- 2026-12-26 — **Command-guard gap plan G17: a quote left open inside backticks ends with them, so it no longer hides the
  rest of the command from the command guard; a miss found beside it, a line end escaped at the very end, is unit G23** (**DD-218**).
- 2026-12-26 — **Command-guard gap plan G20: a git option whose value is the next word, `--attr-source HEAD` for one, no
  longer hides the verb from the command guard** (**DD-217**).
- 2026-12-26 — **Command-guard gap plan G16: an unquoted `$(…)`, `<(…)`, `>(…)` or backtick pair no longer hides the words
  behind it from the command guard** (**DD-216**).
- 2026-12-26 — **The command guard's self-test no longer spends the session's own `.env` advisory** (**DD-215**).
- 2026-12-26 — **Command-guard gap plan G2: the pre-push rail refuses a forced push over a remote tip the clone never
  fetched, no longer needs the guard's execute bit, and `session-start.sh` updates a hook AMH wrote** (**DD-214**).
- 2026-12-26 — **The command-guard gap plan adopted, every unit of it, and made ready for the plan runner: forks to Gemini 4
  Carbon, every review Neon's, findings F9 to F11 now units G20 to G22; its Owner-queue item is closed** (**DD-213**).
- 2026-12-26 — **The finished cc-safety-net plan moved to `docs/history/`, its reports and corpora with it; its outcomes
  are ledger rows** (**DD-196** to **DD-212**).
- 2026-12-25 — **Cc-safety-net plan N7b, its last unit: the command guard judges the string behind `bash -c` as a command of
  its own, two levels deep; the plan is finished** (**DD-210** to **DD-212**).
- 2026-12-25 — **Cc-safety-net plan N7a: `shell_string` in the command guard extracts the program behind `bash -c`
  with its inner quotes kept; no rail reads it yet, so no verdict changes** (**DD-209**).
- 2026-12-25 — **Cc-safety-net plan N9b: `git stash clear`, `git reflog delete`, `git reflog expire` with an immediate
  expiry and `git gc --prune=now` get a one-time advisory** (**DD-208**).
- 2026-12-25 — **Cc-safety-net plan N9a: `dd` and `mkfs` on a device, and `rsync --delete` onto a destination that is
  unknown, `/` or a home directory, get a one-time advisory** (**DD-207**).
- 2026-12-25 — **Cc-safety-net plan N5: `git checkout -- .`, `git checkout -f` with no revision and
  `--pathspec-from-file` get the one-time advisory `git restore .` gets** (**DD-206**).
- 2026-12-25 — **Cc-safety-net plan N2a: `git -C repo reset --hard`, with no revision, gets the one-time advisory the
  bare command gets, and `git -C . reset --hard HEAD~1` no longer does** (**DD-205**).
- 2026-12-25 — **Cc-safety-net plan N4b: the login and token files of other coding agents and command-line tools, 29
  entries, are refused by the command guard and the Claude adapter's `Read` rails** (**DD-204**).
- 2026-12-25 — **Cc-safety-net plan N6b: `curl` or `wget` of a cloud metadata path that returns a credential is
  refused** (**DD-203**).
- 2026-12-25 — **Cc-safety-net plan N3: a listed secret file that `curl`, `wget`, `scp` or `rsync` sends or fetches is
  refused, as a copy by `cp` was** (**DD-202**).
- 2026-12-25 — **Cc-safety-net plan N4a: 40 entries for credential stores checked against vendor sources, 29 admitted for the
  command guard and 11 deferred** (**DD-201**).
- 2026-12-25 — **Cc-safety-net plan N6a: the metadata endpoints that return a credential, from vendor sources, and
  the public reports of an agent reading one** (**DD-200**).
- 2026-12-25 — **Cc-safety-net plan N2: its verdict table run against the command guard, 2,571 of 6,983 rows
  compared; two defects in reading git's options, one now unit N2a, one the gap plan's F9** (**DD-199**).
- 2026-12-25 — **G1, one Neon review of the cc-safety-net plan and the command-guard gap plan, folded into both:
  the first is rev 3 with N4 split and N6b, N9a and N9b promoted, the second rev 2, for the owner to
  decide** (**DD-198**).
- 2026-12-25 — **The cc-safety-net plan adopted and made ready for the plan runner: G1 first, then N2 to
  N7b, forks to Gemini 4 Carbon; Neon reviews and Codex is not used; the command-guard gap plan stays
  a draft** (**DD-196**, **DD-197**).
- 2026-12-24 — **Constitution-cost queue item closed on the owner's answer: the next replay round is not
  run and the full constitution stays; what the replay left unsettled stays unsettled** (**DD-195**).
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
