# PLAN — close the credential-handling gaps that measuring spill-guard exposed

> **Status: rev 2, committed 2026-11-04 (S0). Adopted by the owner the same day: S1, S2, S6a and
> S3 ride the release after 16.0.0 (moved there by the owner later that day), and S4, S5, S6b and
> S6c stay deferred (§2).** **The owner approved S1, S2, S6a and S3 together on 2026-11-10, to
> run in the order of §4.1, and approved S1b, §8's finding F1, on 2026-12-24, to run first.**
> Each is still reviewed separately (§2, item 4). Findings are in §8.
> **S1 is done (2026-12-22).**
> **S1b is done (2026-12-24).**
> **S2 is done (2026-12-24).**
> **S1c is done (2026-12-24).**
> **S2b is done (2026-12-24).**
> **S6a is done (2026-12-24).**
> **S1d is done (2026-12-24).**
> **S6d is done (2026-12-24).**
> **S1e is done (2026-12-24).**
> **S6e is done (2026-12-24).**
> **S6f is next, then S1f, S6g and S3; all four are approved, and no go-ahead is pending.**
> **A finding a unit makes becomes an approved unit of this plan and runs before S3 (§2, item 9;
> owner, 2026-12-24).** S1c, S2b, S1d, S6d, S1e, S6e, S6f, S1f and S6g are §8's findings F2, F3, F4,
> F5, F6, F7, F8, F9 and F10.
> The plan runner runs them on `session/spill-guard-s1` while the owner is away, under §2, items
> 6 to 9. **Do not archive or delete this file in any unit**: the runner reads each unit's done
> marker here. S4, S5, S6b and S6c are deferred and are not run; once every other unit in §4.1 is
> done, no unit is left to run.
> Rev 2 folds in an external review of rev 1 (verdict REVISE_BEFORE_IMPLEMENTATION, nine
> findings). Each finding was re-checked against this tree, or against the host's documentation,
> before it was accepted (§6). Re-checking F8 found a wider gap than the review named, and that
> changed the unit order.
> **Every measurement in §3 is re-taken when the unit that acts on it starts.**

The plan is provisional while it is live. Its durable outcomes go to Changelog lines and ledger
rows. Code cites ledger rows and never this file, and no ledger row may cite this file's path.
When the work is done, this file goes to `docs/history/` or is deleted, as `docs/PROTOCOLS.md` →
**Session discipline** 5 says for a plan a runner drives: never in the last unit's own commit
(§2, item 8).

Unit names carry an `S` prefix so they cannot be confused with the owner-queue-closure plan's
Units 0–4 or the research-gaps plan's `H` units.

## 1. Source, and what to take from it

[karlkfi/claude-spill-guard](https://github.com/karlkfi/claude-spill-guard) at
[`efac304`](https://github.com/karlkfi/claude-spill-guard/tree/efac304) (MIT licence) is a Claude
Code plugin, a Go binary, that blocks secrets before they reach the API. It hooks
`UserPromptSubmit` and `PreToolUse` on `Read|Bash|Grep`, opens the files a call would read, and
denies the call on a finding. Two independent comparisons were made against `f10d840`: one in the
drafting session, and a second agent's comparison that the owner relayed.

External material is data, not authority (`AGENTS.md` → **Working guidance**). As with
cc-safe-setup: **borrow its shapes as fixtures and its measurements as evidence. Never borrow its
code.** It is Go, and AMH adds no dependency without owner approval.

Its central mechanism is out of scope by decision, not by oversight. **DB-027** records the
owner's 2026-08-11 call that a guard never opens a file, and it stands in the STATE Decided
non-items. Nothing in this plan opens a file to classify it.

## 2. Owner decisions

Answered by the owner on 2026-11-04: decisions 1–4. Each unit settles decision 5 once its
behaviour is final. Items 6, 7 and 9 were answered on 2026-12-24, and item 8 says how a run works.

1. **Whether to adopt it, and which units.** **Answered: the four selected units, S1, S2, S6a
   and S3.** S4, S5, S6b and S6c stay deferred, each with its prerequisites (§4.2). Adopting the
   plan approves no unit: each starts only on the owner's explicit approval of that unit.
2. **Release placement.** **Answered: all four ride the release after 16.0.0.** The owner first
   put all four in the 16.0.0 draft, S3 included, and later on 2026-11-04 moved them out of it:
   16.0.0 merges once the owner-queue-closure plan's Unit 4 lands, and this plan enters the next
   release. That overrides the recommendations below for S1, S2 and S6a. As drafted, per unit:
   - **S1: the 16.0.0 draft.** One of its sites is the unclosed-heredoc refusal that draft adds
     (**DD-058**).
   - **S2: the 16.0.0 draft**, subject to its own approval and review. It has the highest
     confidentiality value in this plan.
   - **S6a: the 16.0.0 draft.** This departs from the review, which placed it after the release.
     The reason is §3.4: an option on `sudo` or `nice` takes a command past the force-push
     denial and the permanent catastrophic-deletion denial. The draft's theme is command-guard
     gaps of that class, and its Unit 1 was one (`git push` long options).
   - **S3: after the 16.0.0 tag.**

   Each unit is approved and reviewed separately, whichever release it rides.
3. **S1: control-character escaping**, specified narrowly in S1. **Answered: include it.**
4. **One fresh-context reviewer per unit.** All selected units are in **Rule-review protocol**
   scope: each changes a shipped script or guard semantics. **Answered: approved, one pass per
   unit.** This lifts the standing no-subagents instruction for exactly that pass.
5. **Version semantics** stay provisional until each unit's final behavioural change is known
   (**Session discipline** 7(c)). The unit then follows `CONTRIBUTING.md`, folds its entry into
   the changelog's top version while that has no tag on `origin`, and raises that version when
   its own change calls for more. An ambiguous call is a fork (item 6).
6. **Forks go to Gemini 4 Carbon, not to the owner** (owner, 2026-12-24), as **DD-137** arranged
   for an earlier plan. This covers the four fork kinds of `docs/PROTOCOLS.md` → **Session
   discipline** 7, for S1b, S2, S6a, S3 and the units item 9 adds, only.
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
     scope goes to §8 and becomes a unit under item 9, never to Carbon for approval.
7. **S3's OpenAI row, if no primary source documents the `T3BlbkFJ` marker: include it**, with
   the script calling it observed rather than documented (owner, 2026-12-24).
8. **How a unit runs under the plan runner.**
   - **Reviewer:** item 4's one pass is Gemini 4 Neon at `-e high` through `.orch/neon.sh`, with
     the rule-review mandate, run by the unit's own session, and it blocks. It is also the
     review the runner asks for before a commit: one pass, not two, and the corrected diff is not
     reviewed again. With no Neon quota the unit does not commit unreviewed work; it stops as the
     runner's brief says.
   - **Commit, never push.** The runner runs the full ladder itself and pushes only on green.
     The unit still runs the ladder before its commit and `--guards-only` after it.
   - **Done marker:** in the unit's commit, append `: done <date>` to the unit's heading, and add
     a line `> **<unit> is done (<date>).**` to the Status block, moving "next" along. Neither
     line may use the words the runner reads as waiting: parked, blocked, unreviewed, Owner
     queue, needs the owner, waits for or on the owner. A unit that did not finish says so
     with one of them, and why.
   - **The last unit's commit also closes the plan**, as **Session discipline** 5 says: triage §8,
     write one ledger row per deferred unit with its reopening condition from §4.2, and mark the
     plan finished on its `docs/STATE.md` line. The next session on the branch moves this file.
     The last unit is S3, unless S3 itself adds a unit under item 9: then that one closes instead.
9. **Findings become units; they do not queue** (owner, 2026-12-24). This is the approval in
   advance that **Session discipline** 5, step 3 allows, for this plan only.
   - A unit that makes a finding step 3 would list writes it to §8, and in the same commit adds it
     to §4.1 as a unit: a `####` heading named after the unit that found it with the next free
     letter, its scope, what must not change, fixtures and acceptance. It puts the unit into §4's
     execution order before S3, after the others there, moves the Status block's "next" line to
     match, and updates the count in `docs/STATE.md`. That unit is approved as written there.
   - Its forks go to Carbon in its own one call (item 6). It owes its own ledger row and its own
     one review pass (item 4), and it may add units the same way.
   - **What the session chose, not the owner, so that the run ends:** only a finding about this
     plan's subject becomes a unit, which is a credential shape the filter or the guard repeats or
     misses, or a way past a rail the plan's units touch. Anything else is parked in §8 with a
     condition a session could observe that reopens it. So is a finding that restates residue a
     unit documented and accepted, unless a new measurement shows an ordinary command reaching it.
   - Step 1 of **Session discipline** 5, item 6's list of what is not Carbon's, and the deferral of
     S4, S5, S6b and S6c all stand. A finding does not reopen a deferred unit.

## 3. What was measured

**Method, for every local reproduction (2026-11-04, `f10d840`):**
- Every token was synthetic and generated at runtime. None was stored or printed; only verdicts,
  counts and fragment lengths were recorded.
- Guard and filter processes executed; the candidate commands did not.
- Guard shapes went to `scripts/command-guard.sh --command` with fresh advisory-state files per
  shape. Each was run twice, so that **DENY** (refused both times), **ADV** (refused once, then
  allowed) and **ALLOW** could be told apart.
- Redaction shapes went through `scripts/redact.sh` on stdin.

**External measurements** come from spill-guard's own design document, are labelled as such, and
were not reproduced here.

### 3.1 Refusals that repeat their operand (local)

| Shape | Verdict | Token in the refusal |
|---|---|---|
| a reader on `<token>/.git-credentials` | DENY | whole |
| a reader on `<token>/id_rsa` | DENY | whole |
| a reader on `<token>/.env` | DENY | whole, in the reason given on the rerun |
| an unclosed heredoc whose delimiter contains the token | DENY | see the sweep below |
| a force push of a token-named branch; a push with the token in a remote URL; `printenv <token>` | DENY | no |

The heredoc refusal prints `${HEREDOC_OPEN_DELIM:0:40}` (`scripts/command-guard.sh` line 5521),
so it truncates *before* anything downstream could filter it. Sweep: a delimiter is N benign
characters followed by a 20-character AWS-shaped token. The refusal is then passed through
`redact.sh`, which is what a final-emission filter would do. The table gives the longest run of
token characters left afterwards:

| Benign prefix N | Token chars in the raw refusal | After `redact.sh` |
|---|---|---|
| 0, 10, 20 | 20 | marker printed; no fragment longer than 2 |
| 24 | 16 | **no marker; 16 characters left** |
| 30 | 10 | **no marker; 10 characters left** |
| 36 | 4 | no marker; 4 characters left (the public `AKIA` prefix) |

The 2-character residue in the first row is noise: two-letter runs such as `EO` occur in the
refusal's own prose. Scope of the problem: 61 of the guard's 93 `*_REASON=` assignments
interpolate a variable, and that delimiter is the only truncation inside an assignment.
Truncation upstream of the assignments is not yet inventoried.

**Severity.** A command string is model-composed, so its bytes had already crossed to the API
when the model emitted the call. The refusal adds a diagnostic copy, not a first disclosure. The
copy lands in the transcript, in a human's terminal and in CI logs, and PostToolUse redaction
never sees it, because a denied call has no tool result.

### 3.2 Private-key bodies under a line prefix (local)

The `private_key_body` stage (`KEY_BLOCK_BODY` in `scripts/redact.sh`) redacts only lines that
are entirely base64. Body lines left in the clear, of 5:

| Context | Left |
|---|---|
| plain; `+` diff lines; one-space diff context; 4-space indent; RFC 1421 encrypted headers | 0 |
| `-` diff lines (`git log -p` of a commit that removes a key) | 5 |
| `grep -rn` output (`path:N:`) and `grep -r` output (`path:`) | 5 |
| `cat -n` / `nl` output | 5 |

In every leaking row the header still prints `[REDACTED:private_key_block]`. That is a marker
claiming redaction over a live value, the failure **DB-027** is named after, in shapes its
fixtures never reached. `+` passes only because it is a base64 character. spill-guard fixtures
these shapes (`testdata/corpus/planted/private-key-block-in-*`).

### 3.3 Token shapes passed through unchanged (local)

- AWS `ABIA` and `ACCA` followed by 16 characters.
- Slack `xoxe-`.
- An OpenAI-shaped key whose body carries `-` or `_` outside the three named prefixes, with the
  `T3BlbkFJ` marker.

The `AKIA` and `xoxb-` controls were redacted. None of these families has yet been checked
against primary vendor documentation (S3, F5).

### 3.4 Wrapper options defeat the rails beneath them (local)

| Shape | Verdict | Same command, bare |
|---|---|---|
| `sudo -u root git push --force origin main` | ALLOW | DENY |
| `nice -n 5 git push --force origin main` | ALLOW | DENY (`nice git push …`) |
| `sudo -u root rm -rf /`, `nice -n 5 rm -rf /` | ALLOW | DENY |
| `nice -n 5 rm -rf ~`, `sudo -u root rm -rf "$HOME"` | ALLOW | DENY (`rm -rf ~`) |
| `nice -n 5 git clean -fdx`, `sudo -u root git reset --hard "$REF"` | ALLOW, no advisory | ADV |
| `nice -n 5 printenv`, `sudo -E printenv` | ALLOW | DENY |
| `nice -n 5 cat .env`, `sudo -u root cat .env` (after the `.env` advisory) | ALLOW | DENY |

The guard header's WRAPPERS bullet says that `sudo` and `nice` are stripped, and does not say
that an option defeats the strip. The git pre-push rail still judges a push's refs, however git
was invoked; nothing stands behind the deletion rail.

Also measured, and deferred to S6b and S6c: `timeout 5`, `stdbuf -o0` and `setsid` before
`cat .env` are ALLOWED; so are `cat kubeconfig` and `cat prod.kubeconfig`.

### 3.5 Hook surfaces (host documentation, fetched 2026-11-04; and external)

From Claude Code's hooks reference:
- A blocked prompt never reaches Claude, and the `reason` (or exit-2 stderr) is "Not added to
  context".
- By default the block message ends with `Original prompt:` and the submitted text, and that
  message is written to the session transcript on disk.
- `hookSpecificOutput.suppressOriginalPrompt: true` leaves the text out of the block message
  only. The text can still appear in the transcript and in prompt history. The reference states
  no minimum version for the field.
- `UserPromptSubmit` also fires on turns Claude Code starts on its own.
- Pasted content arrives expanded, inside `<pasted_content>` wrapper lines.
- Plain-text stdout on exit 0 is **added to Claude's context**.
- The default command-hook timeout is lowered to 30 s for this event.

External (spill-guard, Claude Code 2.1.238, darwin/arm64, not reproduced):
- `@path` in a prompt splices the file with only `UserPromptSubmit` firing.
- In a transcript study to 2026-09-04, `!` bash-mode entries carried no `tool_use`, so no
  `PreToolUse` or `PostToolUse` hook could have judged them. Whether `UserPromptSubmit` fired
  for them was left unsettled.

### 3.6 The output hook's stand-downs (local, read from the source)

`redact-tool-output.sh` stands down silently in three different kinds of situation:
- **Nothing to judge:** a payload that is not a `PostToolUse` event, or one with no string
  leaves.
- **Coverage lost:** a parse failure, the size, leaf and depth ceilings, the deadline, a shape
  mismatch, a missing python3.
- **NUL bytes:** any NUL byte in a leaf (line 200).

Only the last two kinds lose protection. A NUL stand-down does not establish UTF-16. **Not
verified:** how the host hands a hook UTF-16 output. Separately, `redact.sh` does not recognise
an AWS-shaped token encoded as UTF-16LE, UTF-16BE or UTF-16 with a BOM (local).

## 4. The units

Every code unit follows `docs/RUNBOOK.md` → **Change a shipped script**:
- the template first, `bash -n`, copy down, `scripts/build-manifest.sh`;
- a `--self-test` fixture shown to FAIL against the old script;
- the **Rule-review protocol** and the full `scripts/ladder.sh`;
- a STATE Changelog line and checklist tick, and a ledger row for a durable bug class or a rail
  change.

Fixture tokens are built at runtime, as `redact.sh`'s self-test already builds them.

Execution order: **S0 → S1 → S1b → S2 → S1c → S2b → S6a → S1d → S6d → S1e → S6e → S6f → S1f → S6g → S3**, all in the next untagged release. Each is a
separate unit with its own review, and each is approved (Status). Neither S4 nor S5 is a prerequisite for any of them.

### 4.1 Selected

#### S0 — commit this plan (administrative)

Commit this file with an Owner-queue item: "decide whether to adopt the spill-guard plan and each
decision in its §2". It approves no unit, and the per-unit approval rule stands.

#### S1 — refusal text does not repeat a supported credential shape (defect): done 2026-12-22

**The guarantee, scoped.** No shape `redact.sh` recognises, and no fragment of one, survives into
either output stream of a refusal or warning. No claim is made about credentials outside those
shapes; a regex filter cannot establish one.

**Sanitize whole values before any lossy step (F1).**
- At unit start, inventory every dynamic value in a reason: the 61 interpolating assignments, and
  any truncation or windowing upstream of them.
- Pass each value whole through the shared class list *before* truncation or any other lossy
  formatting. The heredoc delimiter is the measured case.
- A value too long to process whole within a stated bound is omitted, and the reason prints
  fixed text in its place.
- The heredoc refusal keeps its delimiter. Showing the word the guard read is that diagnostic's
  purpose.
- Elsewhere, an operand that adds nothing is dropped in favour of fixed text.

**A final emission filter, as defence in depth.** It runs at every print site: hook block/warn
(lines 5696, 5699), pre-push (5774), the spawn advisory (8625, fixed text today), and the
`--command` and `--powershell` arms (8656–8667). It runs only when there is a reason to print;
an allowed call that prints nothing never invokes it.

**Atomic fallback (F2).** The emission contract is:
1. capture the filter's stdout, bounded;
2. capture its stderr, and never forward it;
3. on success, emit the sanitized text;
4. on any failure (filter missing, non-zero exit, output over the bound), discard everything
   captured and emit a fixed diagnostic chosen by a trusted rule identifier;
5. in every case keep the original verdict, exit status and output channel.

Fixtures cover a missing filter, a non-zero exit after partial output, and failure under the
script's own `set -uo pipefail`. They exercise the hook entry point, the CLI and the git
pre-push entry point separately, because their exit semantics differ: git aborts a push on any
non-zero exit.

**Control-character escaping (owner decision 3).**
- Applied to dynamic values only, after credential detection, so escaping cannot split a token
  out of a pattern's reach.
- A dynamic newline or tab renders as a visible `\n` or `\t`; the diagnostic's own formatting
  newlines are untouched.
- Other C0 bytes and DEL render as `\xHH`.
- The bidi embedding, override and isolate controls (U+202A–U+202E, U+2066–U+2069) render as
  `\u{…}`, matched as their UTF-8 byte sequences because the guard runs with byte semantics.

**Tests (F3).** Three independent controls replace rev 1's universal marker requirement:
1. **Each refusal case** asserts its expected verdict and its stable diagnostic text, and that
   no prohibited fragment appears in either stream. A fragment is any run of 6 or more characters
   of the token's generated part; the measured prose noise is 2. Removing an unneeded operand
   passes this control by design.
2. **A sanitizer control:** a complete supported token, passed through the emission path,
   produces its class marker.
3. **A harness control:** output deliberately left unfiltered is caught by the leakage
   assertion. This proves that assertion can fail.

Marker assertions apply only where the contract keeps a sanitized operand, such as the heredoc
delimiter. Placement fixtures sweep the token across the truncation boundary as §3.1 did, and
include the longest open-ended families (`github_pat_`, the JWT shape).

**Acceptance.** Every §3.1 row shows no fragment, all three controls are green, and the existing
self-test matrix is otherwise unchanged.

#### S1b — the advisory report does not repeat a supported credential shape (defect): done 2026-12-24

This is §8's finding F1, approved by the owner on 2026-12-24. S1's guarantee stops at refusals
and warnings. `command-guard.sh --advisory-report` lists a deletion's targets as written, other
scripts repeat its output, and the state file behind it, with its `.resumed` sibling, stores the
same text.

**Scope.** The destructive advisory's signature in both files, and the report's output. No other
advisory category: the interpreter and hook-file tiers already store a digest.

**The guarantee.** No shape `redact.sh` recognises, and no fragment of one as S1's tests define
it, reaches either state file or the report. Reuse S1's filter and its rules: filter a value whole
before any lossy step, and withhold it when the filter fails. Add no second pattern list.

**What must not change.**
- Rearming is per target set. Two targets that differ only in their token redact to the same
  text, so that text alone must never be the key: one deletion would clear the other. Where the
  filter changed or withheld anything, the key also carries a digest of the original, never the
  original. With no digest tool the advisory fires again on every attempt, as the interpreter
  tier does.
- A rerun of the same deletion still clears, and `.resumed` still matches it.
- A line an older guard wrote is filtered when it is reported.
- A deletion with no token in it is recorded and reported exactly as before.
- The verdict never depends on the filter, and machine mode still records nothing.

**Fixtures.** Seen failing first against the current script, where they describe the defect:
- a token in a path is absent from both state files, from the report, and from the ladder's
  repeat of it;
- two deletions that differ only in the token each get their own advisory, and a rerun of each
  clears;
- a filter that is missing or exits non-zero leaks nothing and changes no verdict;
- a planted old-format line is filtered in the report.

**Acceptance.** Those fixtures pass, and the existing advisory fixtures pass unchanged.

#### S2 — private-key bodies under a line prefix (defect; highest confidentiality value): done 2026-12-24

**The accepted prefix grammar, explicit (F4).** A body line may carry, in this order and at most
one of each:
1. a grep location: `PATH:`, `PATH:N:` or `PATH-N-` (context lines), or a bare `N:` / `N-`,
   where `PATH` is one or more characters other than whitespace and `:`, and `N` is digits;
2. a line number: spaces, digits, then a tab (`cat -n`, `nl`);
3. a diff marker: exactly one `-`, `+` or space;
4. indentation: whitespace.

Nothing else. In particular there is no "anything before the final colon" rule. Windows drive
paths (`C:\…:N:`) fall outside item 1, and that is named as residue, not hidden.

**Kept as they are.**
- The BEGIN/END range anchor: git SHAs and sha256 lines are pure base64, and a bare pattern would
  redact every one.
- The sed delimiter invariant: no `|` or `&` in the pattern. If the grammar needs alternation,
  this one stage gets its own delimiter.
- An END marker is already matched as a substring, so a prefixed END closes the range. A
  fixture pins that.

**Fixtures, with independently built oracles.** Each fixture generates its body lines and
writes its expected output itself, never by applying the new pattern. It asserts that every
body line is gone and every non-body line is unchanged. Required cases:
- every prefix family above, including grep context lines and indentation;
- short final body lines and `=` / `==` padding, with no invented minimum length;
- several blocks in one stream; a block with no END; a prefixed END; and unrelated text after
  END, which survives;
- a realistic diff carrying a removed block and an added block together;
- clean controls inside and outside an open range: `key: value`, `host:port`,
  `file.go:12: error`, a git SHA and a sha256 manifest line.

**Residue, documented narrowly.** After an unmatched header, a later line that is a grep
location followed by one unbroken base64-alphabet word is redacted. This is the existing
unmatched-header residue extended by the grammar's prefixes, and nothing wider. Successful
redaction of complete blocks does not license suppression elsewhere in the stream.

**Acceptance.**
- The five leaking shapes of §3.2 redact 5 of 5, and fail against the old script.
- Every fixture above passes.
- The ladder's own secret scan stays green on this tree. That is necessary and not sufficient,
  because the tree may hold none of these shapes.

#### S1c — a credential typed as a `$'…'` word is recognised before it is stored or shown (defect): done 2026-12-24

This is §8's finding F2, approved under §2, item 9. S1 and S1b filter the words `split_words`
yields, and it decodes no escape inside `$'…'`. A bearer header typed with `\t` for its blanks, or
a private key typed with `\n` for its line ends, therefore reaches the filter in a form it does
not recognise.

**Measure first.** For each shape, record what a refusal, the state file, its `.resumed` sibling
and the report print today. F2 measured the advisory side only, not S1's refusals.

**Scope.** The text S1 and S1b hand to the filter, and nothing the guard judges with. The escapes
are the ones bash documents for `$'…'`: `\n`, `\t` and the other single letters, `\\`, `\'`, `\"`,
octal, `\x`, `\u`, `\U` and `\c`. One the guard does not decode withholds the name when the word
could hold a credential shape; it is never shown on the guess that it holds none.

**What must not change.**
- No verdict changes, in either direction. Using decoded text to judge a command is a widening,
  outside this unit: if it looks worth doing, it is a finding.
- A name with no credential shape in it is shown as S1 and S1b show it now, and control characters
  a decode produces are escaped as S1 escapes them.
- S1b's keys: two targets that differ only in their token keep an advisory each, and a rerun clears.
- No second pattern list, and no use of `eval` or any other expansion of the word by the shell.

**Fixtures.** Seen failing first where they describe the defect: both shapes above, on each surface
measured; the same with octal and `\x` escapes; `\'` inside the word; an unfinished escape; a
word that mixes quoting styles; and a clean `$'…'` word, unchanged. Each verdict is compared with
the one the old script gives.

**Acceptance.** Those fixtures pass, S1's and S1b's pass unchanged, and the header's accepted-miss
line about `$'a\tb'` says what is true afterwards.

#### S2b — private-key bodies behind three more grep locations (defect): done 2026-12-24

This is §8's finding F3, approved under §2, item 9. S2's grammar leaves a key's body in the clear
behind three locations.

**Scope, in this order of value.**
1. `PATH-` with no number: the context lines of `grep -r -A<n>`, `-B<n>` and `-C<n>` without `-n`.
2. `REV:PATH:`, with and without a line number, and its context form: `git grep` on a revision.
3. A path that holds a blank or a colon, behind either.

**Bounded as S2 is.** Each counts only in the range a located header line opens, never in the plain
one. No "anything before the final colon" rule. Prefer tying a body line's location to the one its
header line carries, if the filter can do that without a new dependency or a second pass; whether
it can is measured, not assumed. A third shape whose cost in clean text is too high is left out,
named as residue in the script's header with the measurement, and is not a finding again.

**What must not change.** S2's fixtures, clean controls included, and the filter's rule that it
prints one line for each line it reads: `command-guard.sh` relies on that.

**Fixtures.** Seen failing first, with S2's independently built oracles: each location above on a
generated key, from the real command where one prints it; short final lines and padding; an
unmatched header followed by ordinary located text; and in an open located range, the clean
controls S2 lists plus a hyphenated word, a date and a `a-b/c` path.

**Acceptance.** The first two shapes redact 5 of 5 and fail against the old script. The third does
too, or is residue as above.

#### S6a — options on the wrappers the guard already peels (defect): done 2026-12-24

**Scope.** Only wrappers the guard already strips, and only their option grammar: `sudo`, `nice`
and `time` first, with `command`, `builtin`, `exec` and `nohup` inventoried at unit start. No new
wrapper families (S6b), and no new file names (S6c).

**Grammar.** Specify each wrapper's options from its manual: which take a value, attached or
separate, and which run nothing (`sudo -l`, `sudo -v`, `command -v`). spill-guard's wrapper
table (`internal/readers/wrappers.go`) is a source of shapes to test, not of code.

**Fixtures.**
- Attached and separate values (`-uroot`, `-u root`, `--user=root`, `--user root`).
- `--`; nested wrappers (`sudo -u x nice -n 5 rm -rf ~`); missing values (a usage error that runs
  nothing, which fails open as `env` already does).
- Absolute executable paths (`/usr/bin/sudo -u root`).
- Benign arguments that resemble blocked commands (`sudo -u rm ls`, where `rm` is the user).
- **Every rail that walks wrappers**: secret-file reads, environment dumps, push, the
  destructive advisory, the catastrophic-target denial, the interpreter advisory and the
  data-plane tier. Each row of §3.4 must reach its bare verdict.

**Docs.** Correct the WRAPPERS bullet to say exactly what is peeled, and list the unsupported
forms precisely.

#### S1d — an escaped quote inside `$'…'` does not hide the rest of the command (defect): done 2026-12-24

This is §8's finding F4, approved under §2, item 9. The scanners end a `$'…'` word at its first
`'`, also where a backslash stands in front of it, which bash reads as part of the word. The
quote that really ends the word then opens one for the guard, and what follows is quoted text to it.

**Measure first.** Re-take F4's probes, on each rail and through the hook, and list every scanner
that walks quotes: `split_segments`, `split_words`, `strip_redirections`, `redirect_targets`,
`redirect_word`, `heredoc_walk`, `heredoc_word`, `join_continuations`, and any other found.

**Scope.** Where a `$'…'` word ends, in every one of those scanners, together: two that disagree
are a new miss. `$'` opens such a word only outside other quotes, so `"$'"` and `'a$'` stay as they are.

**What must not change.**
- No escape is decoded for a verdict. `$'\x2eenv'` stays the miss it is.
- A command with no `\'` inside `$'…'` gets the verdict, the advisory key and the text it gets now.
- PowerShell and `cmd.exe` text, which have no such quoting.
- S1c's handling of the words, which may become simpler once a word is no longer cut there.

**Fixtures.** Seen failing first: F4's three commands, a refusal and an advisory behind such a word,
the same word before a redirection, inside `$(…)` and before a heredoc. Controls: the same commands
quoted as data, and an apostrophe in a commit message with nothing after it, still allowed.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged, and the comments that
call this a known misread say what is true afterwards.

#### S6d — a redirection in front of the command does not hide it from two advisories (defect): done 2026-12-24

This is §8's finding F5, approved under §2, item 9. `leading_command` reads a segment's words with
its redirections still in them, so `2>/dev/null` in front of the command is taken for the command.
`check_segment` and, since **DD-067**, `is_destructive_segment` strip them first.

**Measure first.** Re-take F5's probes, and list every caller of `leading_command` and what each does
with the segment afterwards: `is_interpreter_deletion`, `is_hook_file_command` and
`warn_ladder_tail`. The first two split the segment again and start at `LEADING_INDEX`, so they must
see the same words.

**Scope.** Those callers, with the redirection before the command, between a prefix and its
command, and between an option and its value. No other rail, and no new interpreter, call or verb.

**What must not change.**
- The verdict, the advisory key and the text for a command with no redirection in front.
- The advisories' lists, and that each is a one-time advisory and never a denial.
- `2>&1 | tail` behind the ladder still warns: `warn_ladder_tail` relies on the bare
  file-descriptor segment that split leaves.

**Fixtures.** Seen failing first: F5's commands, with and without a prefix, and `<`, `>`, `2>` and a
target in quotes. Controls: the same text quoted as data, and a redirection whose target is named
`python3` or `rm`, in front of a harmless command.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S1e — an escaped blank or quote in a redirection's target does not hide the file (defect): done 2026-12-24

This is §8's finding F6, approved under §2, item 9. `redirect_word` reads no backslash outside
`$'…'`, but for one before `\` or `$`: an escaped blank ends the word there, and an escaped quote
opens a string, inside `"…"` too.

**Measure first.** Re-take F6's probes, with `--command` and through the hook, and compare where
`redirect_word`, `strip_redirections` and `split_words` end the same target.

**Scope.** Where the target word of an input redirection ends, as `split_segments`' backslash rule has it.

**What must not change.**
- The verdict and the text for a target with no backslash in it, and S1d's fixtures.
- What a refusal shows of the target goes through S1's filter, S1c's reading of `$'…'` included.
- The bound of CHAR_LOOKAHEAD characters, and that a cut target is not shown.

**Fixtures.** Seen failing first: F6's commands, and an escaped blank before a `;`. Controls: the same
text quoted as data, and an escaped blank in a target that names no secret file.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S6e — `>|`, `>&file`, `{fd}>` and a later `&>file` do not hide the command (defect): done 2026-12-24

This is §8's finding F7, approved under §2, item 9. `split_segments` splits at the `|` of `>|` and at
the `&` of `>&` where no digit or `-` follows, so the target's name begins the next segment and is
taken for the command. Of `{fd}>file` only `>file` is dropped, and `{fd}` is taken for the command.
It splits at the `&` of `&>file` too, which does no harm in front of everything, and behind a word cuts the
command in two (`sudo -u &>log root rm -rf /`).

**Measure first.** Re-take F7's probes, on each rail and through the hook, and list every place that
relies on the split: `warn_ladder_tail`, the comment and heredoc walkers, `strip_redirections` and
`redirect_targets`, and the PowerShell and `cmd.exe` walkers, which have their own.

**Scope.** Those four spellings, in front of the command, between a prefix and its command, and
between a command and its subcommand (`git >|x push --force`), on every rail that reads segments.

**What must not change.**
- `>&2`, `2>&1` and `<&0` are read as they are, `&>file` in front of everything too, and `cmd & next`, `a | b`,
  `a |& b` and `a||b` still split.
- The verdict, the advisory key and the text for a command with none of the four.
- `{a,b}` and `{ cmd; }` stay a brace expansion and a command group.

**Fixtures.** Seen failing first: F7's commands, a permanent denial, a push and a secret-file read
behind each spelling, with the target attached and separate. Controls: the same text quoted as data,
a pipe directly behind a redirection's target, and `echo {fd} >file`.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S6f — a redirection glued to an operand does not hide the hook from its advisory (defect)

This is §8's finding F8, approved under §2, item 9. Behind the command `leading_command` leaves
redirections as `split_words` yields them, because the target of one may be the hook (**DD-184**).
`.git/hooks/pre-push>/dev/null` is therefore one word that names no hook.

**Measure first.** Re-take F8's probes, for `rm`, `mv` and `chmod`, and for `python3 -c >log "…"`, whose
program text is not the word behind `-c`.

**Scope.** `is_hook_file_command` and `is_interpreter_deletion`, for a redirection behind the command.

**What must not change.**
- `rm x > .git/hooks/pre-push` is still advised, and each advisory stays one-time.
- The advisories' lists. `cat x >.git/hooks/pre-push` stays outside them: `cat` is not on the list.
- S6d's fixtures.

**Fixtures.** Seen failing first: F8's commands, with `>`, `2>`, `<` and a target in quotes. Controls:
the same text quoted as data, and a glued redirection on an operand that names no hook.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S1f — a quote or a backslash inside a file's name does not hide it (defect)

This is §8's finding F9, approved under §2, item 9. The secret-file rails compare a name that still
holds what bash removes. `redirect_targets` drops only a quote at either end of the target, so
`~/'.netrc'` is compared with a quote in it; `split_words` drops every quote and keeps the backslashes,
which `names_credential_store` reads as separators, so `/home/a\ b/.npmrc` is no home directory's file.

**Measure first.** Re-take F9's probes, with `--command` and through the hook, for a redirection's
target and for an operand, and list what else reads either name: the refusal's text and S1's filter.

**Scope.** The name of an input redirection's target, with the quotes inside it removed as
`split_words` removes them, and an escaped blank in a path in front of a home `.npmrc`, on both rails.

**What must not change.**
- No escape inside `$'…'` is decoded for a verdict: `$'\x2eenv'` stays the miss it is.
- A backslashed Windows path is still read with `/` for `\`, the PowerShell arm's included.
- Where a target ends (S1e), and the verdict for a name with neither a quote inside it nor a backslash.
- What a refusal shows goes through S1's filter, and a cut target is not shown.

**Fixtures.** Seen failing first: F9's commands, with `'` and `"`, for a key, an env file and a
credential store. Controls: the same text quoted as data, `id_rsa.pub` spelled with a quote in it,
and a project's `.npmrc` behind an escaped blank.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S6g — an unquoted substitution does not hide the words after it (defect)

This is §8's finding F10, approved under §2, item 9. `split_segments` ends a segment at `$(`, `` ` ``,
`<(` and `>(`, and at the `)` or `` ` `` that closes one, so the words behind a substitution begin a new segment:
in `git -C $(pwd) push --force origin main` the push is judged as a command named `push`.

**Measure first.** Re-take F10's probes, on each rail and through the hook, and list what relies on the
split: the inner command, which must still be judged, a subshell's `(`, and a `)` in a `case` arm.

**Scope.** The words of the command around an unquoted substitution, on every rail that reads
segments, with the inner command judged as now.

**What must not change.**
- The inner command's verdict, and that of `( cmd )`, a function's body and a `case` arm.
- A substitution in double quotes, whose inside no walker reads (the script's header names it).
- The verdict, the advisory key and the text for a command with no substitution.
- A deletion with a substitution among its targets is still advised.

**Fixtures.** Seen failing first: F10's commands, with each of the four spellings. Controls: the same
text quoted as data, `echo $(true) push --force`, and a legal push whose `-C` value is a substitution.

**Acceptance.** Those fixtures pass, every existing fixture passes unchanged.

#### S3 — four token shapes (rule widening)

- **Vendor verification first (F5).** Check each family against primary vendor documentation
  before calling it a current credential format. AWS publishes its identifier prefixes and Slack
  its token types. If no primary source documents the OpenAI marker, record it as observed
  rather than documented, and include it (§2, item 7).
- **Ordering (F5).** The marker-anchored OpenAI row goes ahead of the generic `sk-` row and of
  any row that could consume a prefix of the new token and leave its suffix in the clear.
  Overlap fixtures build a new-family token with a substring that would trigger an existing row
  on its own, and assert complete removal.
- **One shared vocabulary.** `redact.sh`'s pattern list stays the only list. S1 reuses it, and
  so would S5.
- **Fixtures.**
  - complete removal; overlength inputs, under the open-ended `{n,}` policy; adjacent
    punctuation;
  - clean near-matches: one character short, the prefix with no separator, and `ACCA` as an
    acronym in prose. `ACCA` is named as residue in the header, the way `ASIA` already is.

### 4.2 Deferred, each with prerequisites

None of these is run. Each reopens, as a new plan, on the owner's word or on a condition a
session can observe (worded by the session of 2026-12-24, not by the owner):
- **S4:** a session records a tool result that went out unredacted because the output hook stood
  down.
- **S5:** a credential is found in a submitted prompt.
- **S6b:** a guarded command is seen run under a wrapper the guard does not peel.
- **S6c:** a kubeconfig that holds a token is seen read by name.

#### S4 — record when the output hook does not look (deferred)

Useful observability, but it adds persistent state and closes no disclosure path. Before it is
reconsidered, the design must settle each of the following (F6):

- **States.** `not_applicable` (another event), `no_string_content` (no leaves) and
  `coverage_failure` (everything else in §3.6). Only the third is lost protection.
- **Limits, stated in the report's own text.**
  - A hook that never starts writes nothing, and neither does one the host times out or kills,
    or one whose log write fails.
  - A NUL count establishes NUL-bearing responses, not UTF-16 origin.
  - Zero records establishes neither coverage nor that the hook ran.
- **Data hygiene.** The tool name is mapped to a trusted constant or `unknown`, never recorded
  raw, because it is payload data. No payload byte and no path is recorded.
- **Storage.**
  - A private directory and mode 0600; refuse symlinks.
  - Concurrent appenders: one write per record, each under the atomic-append size.
  - Rotation and a reset path, a retention bound, and a stated scope (per uid and checkout,
    cumulative until reset).
- **Independence.** A reporting failure never changes a tool's result.
- **Wording.** "Reporting reads it; no acceptance or permission decision depends on it." The
  ladder and `--skip-report` do read it. **DA-024** stays satisfied because no decision does.

#### S5 — the prompt surface (deferred implementation)

A useful new surface, but rev 1 understated what the host echoes and what a blocking false
positive costs. Prerequisites (F7):

**Host contract, measured on each supported version.** Use the documented JSON block with
`hookSpecificOutput.suppressOriginalPrompt: true` (§3.5), and observe on a real host whether it
is honoured. Measure these separately:
- that the prompt is blocked;
- what the block message shows;
- what persists locally, in the transcript and in prompt history.

Suppression is not removal from disk, and the unit must not claim it is. Also decide how a
blocking hook treats turns the host starts on its own, and how it treats `<pasted_content>`
wrapper lines.

**Precision for blocking.** Under S5 a false positive tolerable in redaction becomes a rejected
request. Before approval, run the class list over ordinary prompts that discuss:
- credential formats;
- redaction markers;
- URLs with userinfo;
- a PEM header quoted as a question ("why does my file start with `-----BEGIN … PRIVATE
  KEY-----`?").

Report the block rate.

**Detection.** Count markers against `redact.sh --baseline`, as the output hook does
(**DD-016**), never raw input/output inequality.

**Output discipline.** Never print the prompt, or a filtered prompt, on stdout: on exit 0 the
host adds stdout to Claude's context. A fixed, class-only reason needs no dynamic sanitizing, so
it does not depend on S1's emitter.

**Failure.** No `onFailure: block`: a prompt hook that cannot start would refuse every prompt.
Any skip record covers only failures that code which actually started can observe, and S4 is
optional for S5.

**`@path` and `!` mode.**
- A probe of whether `Read(...)` deny rails stop an `@` mention is scoped to the spellings,
  versions and hosts it tested. One `@.env` probe does not establish that every attachment path
  honours every rail.
- The `!`-mode note in the limits prose is version-scoped: what spill-guard's study observed
  (§3.5), and that none of AMH's verified surfaces (the PreToolUse guard, the PostToolUse
  redaction, the pre-push rail) was established to see such an entry.

#### S6b — new wrapper families (deferred)

`timeout`, `stdbuf`, `setsid`, `ionice` and the rest of spill-guard's table. This widens a rail
rather than repairing an advertised one; it reopens after S6a, on evidence.

#### S6c — kubeconfig file names (deferred)

A kubeconfig that authenticates through an exec or OIDC plugin holds no token, so a blanket
name denial needs precision evidence first. Rev 1 supplied none.

## 5. Considered and not planned

- **Opening files to scan content before a read**: refused by **DB-027**. spill-guard is
  evidence in both directions, per its own design document: it sees `id_rsa.bak` and
  `deploy_key`, which AMH cannot see by name. But in one measured week, 94% of its blocks were
  inputs it could not resolve, after which it stopped blocking them. Reopen only with new
  evidence, on the owner's call.
- **Resolving variables, globs, loops and substitutions** for secret-file reads
  (`F=.env; cat "$F"`, `cat .e*`): the guard's design rule targets mistakes, not evasion. Reopen
  on an incident.
- **An override hatch** like `SPILL_GUARD_OVERRIDE=reason cmd`: that is a self-attestation
  satisfying a guard, which an `AGENTS.md` hard boundary forbids.
- **Allowing the careful `env` forms** (`env | cut -d= -f1`, `printenv PATH`): spill-guard
  argues that blocking them teaches carelessness, and AMH blocks them. This is a policy
  disagreement for the owner to reopen if wanted, not a gap.
- **Steering recursive grep through a filter**: it costs a turn per grep, and output redaction
  already sees grep output on a successful call. Reopen on an incident, or on S4's records if S4
  is built.
- **PII rules, entropy floors and placeholder allowlists**: precision matters to a blocking
  scanner. Over-redacting AWS's documentation example costs a redaction tool almost nothing. If
  S5 is built, its precision check is the place to revisit placeholders.
- **UTF-16 decoding in `redact.sh`**: there is no evidence yet that the host hands a hook UTF-16
  bytes (§3.6).

## 6. Review of rev 1 and how rev 2 answers it

| Finding | Re-checked | Outcome in rev 2 |
|---|---|---|
| F1 (HIGH): S1 filters after truncation | Reproduced. Wider than reported: 16 of 20 characters survive at prefix 24 (§3.1) | Values sanitized whole before lossy steps; bounded omission; final filter kept; guarantee scoped to supported shapes; fragment-based assertions |
| F2 (HIGH): non-atomic fallback | Accepted as a design requirement | Five-step emission contract; per-entry-point fixtures |
| F3 (MEDIUM): universal marker requirement rejects valid fixes | Accepted | Three independent controls; markers only where an operand is kept |
| F4 (HIGH): "ladder green" is not S2 acceptance | Accepted | Explicit grammar; independent oracles; full fixture list; residue narrowed |
| F5 (MEDIUM): S3 ordering and token extent | Accepted | Ordering rule; overlap fixtures; vendor verification first |
| F6 (MEDIUM): S4's records overclaim | Confirmed from the source: not every stand-down is lost coverage (§3.6) | Deferred, with the redesign as prerequisites; wording corrected |
| F7 (HIGH): S5 host semantics and precision | Confirmed from the hooks reference (§3.5); `suppressOriginalPrompt` exists, with no stated minimum version | Deferred; host contract, precision and failure-scope prerequisites; `@path` and `!` claims scoped |
| F8 (MEDIUM): S6 mixes expansions | Confirmed, and wider: the option gap defeats the push, catastrophic-deletion, destructive, dump and secret rails (§3.4) | Split into S6a, S6b and S6c; S6a raised in the order and recommended for 16.0.0 (departs from the review) |
| F9 (LOW): provenance and scope language | Accepted | Method wording corrected; external measurements labelled; S1 severity kept as duplication; no unit described as adopted; versions provisional |

## 7. Not verified

- How the host hands a hook UTF-16 output (§3.6).
- Whether `suppressOriginalPrompt` is honoured on any supported Claude Code version (§3.5).
- Whether `Read(...)` deny rails apply to an `@` mention, on any spelling or version.
- Every external measurement in §3.5, and spill-guard's 94% coverage-block figure.
- Truncation upstream of the 61 interpolating reason assignments (§3.1).

## 8. Findings

- **F1 (S1, 2026-12-22), approved as unit S1b (owner, 2026-12-24) and fixed there the same day.** `command-guard.sh --advisory-report`, which the
  session bootstrap prints, lists a deletion's targets as written, and its state file stores them
  so. A token in a path is therefore repeated there, outside S1's refusals and warnings. It is
  none of the four fork kinds: the change is reversible, the output is a diagnostic with a
  redaction rule to appeal to, the version is a PATCH like S1's, and no process changes.
- **F2 (S1b, 2026-12-24), approved as unit S1c (§2, item 9) and fixed there the same day.** `split_words` in `command-guard.sh` drops the quotes of a
  `$'…'` word and decodes none of its escapes. A bearer header typed as one such word, with `\t` for
  its blanks, is therefore not recognised, and a private key typed so, with `\n` for its line ends,
  loses its header only. The advisory record and report (S1b) repeat both, and a refusal (S1), which
  filters the same words, is expected to. The other token shapes hold no blank or line end.
- **F3 (S2, 2026-12-24), approved as unit S2b (§2, item 9) and fixed there the same day.** Three shapes outside S2's accepted grammar still print a key's body
  under the marker, measured or read from the pattern: `grep -r -A<n>` without `-n`, whose context
  lines are `PATH-` with no number (5 of 5 lines left); `git grep` on a revision, whose location is
  `REV:PATH:` (5 of 5 left); and a path with a blank or a colon in it. The first two are ordinary
  commands. Replay: run each on a generated key file and pipe it through
  `scripts/redact.sh`. Two ranges now separate a located header from a plain one, so widening the location is
  bounded to a stream whose header line starts with one. It is none of the four fork kinds: the
  change is reversible, the filter's own comments name the shapes, the version would be a PATCH
  like S2's, and no process changes.
- **F4 (S1c, 2026-12-24), approved as unit S1d (§2, item 9) and fixed there the same day.** A `\'` inside a `$'…'` word takes everything after
  that word past every rail. Measured with `--command`: `git push --force` is refused, and
  `git commit -m $'don\'t'; git push --force` exits 0, as do `… && rm -rf /`, a permanent denial, and
  `echo $'it\'s' && cat ~/.netrc`. With no `\'` in the word the first is refused. The script's
  comments name the misread as known, but not this result, and an apostrophe in a commit message is
  an ordinary command. It is none of the four fork kinds: the change is reversible, bash's own
  quoting is the spec, the version would be a PATCH as for the rail misses before it, and no process
  changes.
- **F5 (S6a, 2026-12-24), approved as unit S6d (§2, item 9) and fixed there the same day.** A redirection in front of the command hides
  it from the interpreter and hook-file advisories. Measured with `--command`:
  `python3 -c "shutil.rmtree(d)"` and `rm .git/hooks/pre-push` are each stopped once, and with
  `2>/dev/null` or `>/dev/null` in front exit 0, behind `sudo -u root` too. **DD-067** closed the same
  miss for the destructive rail and said the other rails already strip redirections; these two do
  not, and the script's header does not name it. It is none of the four fork kinds: the change is
  reversible, DD-067 is the precedent, the version would be a PATCH like S6a's, and no process
  changes.
- **F6 (S1d, 2026-12-24), approved as unit S1e (§2, item 9) and fixed there the same day.** An escaped blank or quote in the target
  of an input redirection hides a secret file from the read rail. Measured in the guard's own process:
  `cat < 'my dir/id_rsa'` is refused, and `cat < my\ dir/id_rsa`, `cat < it\'s/id_rsa x` and
  `cat < "a\" b/id_rsa" x` are allowed, before S1d and after it. A path with a blank in it is ordinary.
  It is none of the four fork kinds: the change is reversible, the backslash rule the other walkers
  follow is the precedent, the version would be a PATCH like S1d's, and no process changes.
- **F7 (S6d, 2026-12-24), approved as unit S6e (§2, item 9) and fixed there the same day.** Four spellings of a redirection in
  front of a command or inside it take it past every rail. Measured with `--command`: `git push --force origin main`
  and `rm -rf /`, a permanent denial, are refused, and `>|x git push --force origin main`, `>|x rm -rf /`,
  `>&log rm -rf /`, `>& log rm -rf /`, `{fd}>log rm -rf /`, `git >|x push --force origin main`,
  `git &>log push --force origin main` and `sudo -u &>log root rm -rf /` exit 0.
  `>file`, `2>&1`, `<>file` and an `&>file` in front of everything do not hide it. Bash runs all of them, and the script's
  header does not name the miss. It is none of the four fork kinds: the change is reversible, bash's own
  grammar is the spec, the version would be a PATCH like S6d's, and no process changes.
- **F8 (S6d, 2026-12-24), approved as unit S6f (§2, item 9).** A redirection glued to an operand hides it
  from the hook-file advisory. Measured with `--command`: `rm .git/hooks/pre-push` is stopped once, and
  `rm .git/hooks/pre-push>/dev/null` exits 0, before S6d and after it, as does
  `python3 -c 2>/dev/null "shutil.rmtree(d)"`, where the redirection stands between `-c` and its value.
  It is none of the four fork kinds: the change is reversible, DD-067 and DD-184 are the precedent, the
  version would be a PATCH like S6d's, and no process changes.
- **F9 (S1e, 2026-12-24), approved as unit S1f (§2, item 9).** A quote inside the name in an input
  redirection hides a secret file from the read rail. Measured with `--command`: `cat ~/'.netrc'` and
  `tr a b < "d"/id_rsa` are refused, and `tr a b < ~/'.netrc'`, `tr a b < "$HOME"/".netrc"` and
  `tr a b < d/"id_rsa"` exit 0, before S1e and after it. Of the same class, an escaped blank in a home
  directory's name hides its `.npmrc`, as an operand too: `cat '/home/a b/.npmrc'` is refused and
  `cat /home/a\ b/.npmrc` exits 0. Quoting part of a path is ordinary. A backslash inside the file's
  own name (`cat id\_rsa`) also passes and is evasion, not a mistake, as the script's header says of
  `r\m`. It is none of the four fork kinds: the change is reversible, `split_words` is the precedent,
  the version would be a PATCH like S1e's, and no process changes.
- **F10 (S6e, 2026-12-24), approved as unit S6g (§2, item 9).** An unquoted substitution hides the words
  after it. Measured with `--command`: `git -C "$(pwd)" push --force origin main` is refused, and
  `git -C $(pwd) push --force origin main`, the same with backticks, `cat $(true) ~/.netrc` and
  `git > >(tee log) push --force origin main` exit 0, before S6e and after it. The first is an ordinary
  command, and the script's header names only the substitution inside double quotes. It is none of the
  four fork kinds: the change is reversible, bash's own grammar is the spec, the version would be a PATCH
  like S6e's, and no process changes.
