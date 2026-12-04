#!/usr/bin/env bash
# M6 of docs/plans/2026-11-10-queue-cycle-and-memory-tiers.md: which checks can end without
# printing `ok`, `skip`, `WARN` or `FAIL`. Each case below plants one condition in a throwaway
# copy of this repository and prints what the ladder (or the one guard) said about it, beside a
# control where the same defect is seen. Usage, from the repository root:
#
#   bash docs/plans/2026-11-10-queue-cycle-m6-replay.sh
#
# Nothing here touches this checkout: every case works in its own clone or `git archive` export
# under one `mktemp -d`, which the EXIT trap removes. Clones take the committed HEAD, so the
# figures are those of the commit checked out, and origin/main is fetched into each clone from
# this checkout's own remote-tracking ref (case 8 leaves it out on purpose). Commits made inside
# a clone use whatever git identity the host already has; nothing prints it. Run as a user who
# cannot read a mode-000 file, or cases 6 and 11b show nothing. About fifteen ladder runs, ten seconds each.
#
# The committed output is 2026-11-10-queue-cycle-m6-replay.out beside it.
set -uo pipefail
export LC_ALL=C

src=$(git rev-parse --show-toplevel) || exit 1
if ! work=$(mktemp -d) || [ -z "$work" ] || [ ! -d "$work" ]; then
	printf 'no scratch directory could be created — this replay ran NOTHING\n'
	exit 1
fi
trap 'chmod -R u+rwX "$work" 2>/dev/null; rm -rf "$work"' EXIT

clone() { # <name> [no-main]
	git clone -q "$src" "$work/$1" || exit 1
	[ "${2:-}" = no-main ] && return 0
	git -C "$work/$1" fetch -q "$src" '+refs/remotes/origin/main:refs/remotes/origin/main' || exit 1
}
export_tree() { # <name> — the committed tree, with no .git
	mkdir -p "$work/$1" && git -C "$src" archive HEAD | tar -x -C "$work/$1" || exit 1
}
commit() { # <repo> <message>
	git -C "$1" add -A && git -C "$1" -c commit.gpgsign=false commit -q -m "$2" || exit 1
}
ladder() { # <repo> — guards-only, output to <repo>.log, exit status to <repo>.rc
	(cd "$1" && scripts/ladder.sh --guards-only >"$1.log" 2>&1)
	printf '%s' "$?" >"$1.rc"
}
show() { # <repo> <section heading> — that section of the last run, and the run's exit status
	awk -v h="▸ $2" '$0 == h { p = 1; print; next } p && /^▸ / { exit } p' "$1.log"
	printf '   (ladder exit %s)\n' "$(cat "$1.rc")"
}
long_row() { # a 13-sentence row, against LEDGER_ROW_SENTENCE_CAP=6
	printf '\n- DD-900: **A planted row for the M6 replay.**'
	local w
	for w in two three four five six seven eight nine ten eleven twelve thirteen; do
		printf ' Sentence %s is here.' "$w"
	done
	printf '\n'
}
LEDGER=docs/LEDGER_D.md
ROWS='Permanent memory: ledger file cap'
STATE='Working memory: docs/STATE.md size band (hysteresis)'

printf '== base: %s\n' "$(git -C "$src" rev-parse --short HEAD)"

printf '\n== 1. control: a long row, uncommitted (scripts/ladder.sh guard_new_ledger_row_lengths)\n'
clone c1
long_row >>"$work/c1/$LEDGER"
ladder "$work/c1"
show "$work/c1" "$ROWS"

printf '\n== 2. the same row, committed (line 748: no uncommitted ledger change, so return)\n'
commit "$work/c1" 'M6 replay: a long row'
ladder "$work/c1"
show "$work/c1" "$ROWS"

printf '\n== 3. the same row, no commit yet in the repository (line 736)\n'
export_tree c3
git -C "$work/c3" init -q || exit 1
long_row >>"$work/c3/$LEDGER"
ladder "$work/c3"
show "$work/c3" "$ROWS"

printf '\n== 4. the same row, uncommitted, both row caps 0 in amh.conf (line 735)\n'
clone c4
printf 'LEDGER_ROW_SENTENCE_CAP=0\nLEDGER_ROW_CHAR_CAP=0\n' >>"$work/c4/amh.conf"
long_row >>"$work/c4/$LEDGER"
ladder "$work/c4"
show "$work/c4" "$ROWS"

printf '\n== 5. the ledger changed, no new row: a blank line appended (line 806)\n'
clone c5
printf '\n' >>"$work/c5/$LEDGER"
ladder "$work/c5"
show "$work/c5" "$ROWS"

printf '\n== 6. the long row, uncommitted, an earlier volume unreadable (line 766)\n'
clone c6
long_row >>"$work/c6/$LEDGER"
chmod 000 "$work/c6/docs/LEDGER_C.md"
ladder "$work/c6"
show "$work/c6" "$ROWS"
printf '   other FAIL lines in that run:\n'
grep -F '   FAIL' "$work/c6.log" | cut -c1-120 | sed 's/^/   /'

printf '\n== 7. a compression that crossed below the trigger and did not land (guard_state_size)\n'
clone c7
for i in $(seq 1 80); do
	printf 'Padding sentence %d is here for the replay only.\n' "$i"
done >>"$work/c7/docs/STATE.md"
commit "$work/c7" 'M6 replay: state over the trigger'
printf '   state at HEAD: %s bytes\n' "$(wc -c <"$work/c7/docs/STATE.md" | tr -d ' ')"
git -C "$work/c7" checkout -q HEAD~1 -- docs/STATE.md || exit 1
commit "$work/c7" 'M6 replay: an unlanded compression'
printf '   state after the shrink: %s bytes\n' "$(wc -c <"$work/c7/docs/STATE.md" | tr -d ' ')"
printf '   7a. control, run on the commit that shrank it:\n'
ladder "$work/c7"
show "$work/c7" "$STATE"
printf '   7b. one more commit, touching another file (line 313):\n'
printf 'x\n' >"$work/c7/m6-replay.txt"
commit "$work/c7" 'M6 replay: an unrelated commit'
ladder "$work/c7"
show "$work/c7" "$STATE"

printf '   7c. the same two commits on a CRLF checkout (core.autocrlf=true), run on the shrinking commit (line 308):\n'
clone c7c
for i in $(seq 1 80); do
	printf 'Padding sentence %d is here for the replay only.\n' "$i"
done >>"$work/c7c/docs/STATE.md"
commit "$work/c7c" 'M6 replay: state over the trigger'
git -C "$work/c7c" checkout -q HEAD~1 -- docs/STATE.md || exit 1
commit "$work/c7c" 'M6 replay: an unlanded compression'
git -C "$work/c7c" config core.autocrlf true
sed 's/$/\r/' "$work/c7c/docs/STATE.md" >"$work/c7c.state" && mv "$work/c7c.state" "$work/c7c/docs/STATE.md"
printf '   git status lines for the state file: %s\n' "$(git -C "$work/c7c" status --porcelain -- docs/STATE.md | wc -l | tr -d ' ')"
ladder "$work/c7c"
show "$work/c7c" "$STATE"

printf '\n== 8. local advisories after another rung warned (line 1919): no origin/main\n'
clone c8 no-main
ladder "$work/c8"
show "$work/c8" 'Local advisories (not run in CI)'
printf '   WARN lines in that run: %s\n' "$(grep -c '   WARN' "$work/c8.log")"

# Built here so this file carries no placeholder of its own for the guard to find.
placeholder='{''{M6_REPLAY}}'
printf '\n== 9. an unfilled placeholder in a live file (scripts/guards/placeholder-integrity.sh line 66)\n'
clone c9
printf '\nPlanted for the replay: %s\n' "$placeholder" >>"$work/c9/README.md"
printf '   9a. control, in a git checkout:\n'
(cd "$work/c9" && bash scripts/guards/placeholder-integrity.sh 2>&1; printf '   (exit %s)\n' "$?") | sed 's/^/   /'
export_tree c9x
printf '\nPlanted for the replay: %s\n' "$placeholder" >>"$work/c9x/README.md"
printf '   9b. the same file in an export with no .git:\n'
(cd "$work/c9x" && bash scripts/guards/placeholder-integrity.sh 2>&1; printf '   (exit %s)\n' "$?") | sed 's/^/   /'

printf '\n== 10. a new row that names a plan file (scripts/guards/ledger-append-only.sh lines 347-354)\n'
clone c10
# shellcheck disable=SC2016 # the backticks are Markdown, written literally
plan_row='**A planted row for the M6 replay.** It cites `docs/plans/2026-11-10-queue-cycle-and-memory-tiers.md` as its evidence.'
printf '\n- DD-900: %s\n' "$plan_row" >>"$work/c10/$LEDGER"
printf '   10a. control, the row appended to the live volume:\n'
(cd "$work/c10" && bash scripts/guards/ledger-append-only.sh 2>&1 | cut -c1-120; printf '\n   (exit %s)\n' "${PIPESTATUS[0]}") | sed 's/^/   /'
git -C "$work/c10" checkout -q -- "$LEDGER" || exit 1
printf '# DEVIATIONS & DISCOVERIES LEDGER — volume E (DE-001…)\n\n- DE-001: %s\n' "$plan_row" >"$work/c10/docs/LEDGER_E.md"
printf '   10b. the same row as the first of a new, untracked volume, as a rollover makes it:\n'
(cd "$work/c10" && bash scripts/guards/ledger-append-only.sh 2>&1 | cut -c1-120; printf '\n   (exit %s)\n' "${PIPESTATUS[0]}") | sed 's/^/   /'

printf '\n== 11. a credential-shaped string in a tracked file nobody can read (scripts/ladder.sh line 1099)\n'
clone c11
# Built at run time, the way the ladder builds its own canary, so this file carries no such string.
canary=AKIA$(head -c 4096 /dev/urandom | LC_ALL=C tr -dc 'A-Z0-9' | head -c 16)
printf 'planted for the replay: %s\n' "$canary" >"$work/c11/m6-replay.txt"
commit "$work/c11" 'M6 replay: a planted string'
printf '   11a. control, the file readable:\n'
ladder "$work/c11"
show "$work/c11" 'Secret-shape scan (the redaction filter IS the scan)' | cut -c1-90
chmod 000 "$work/c11/m6-replay.txt"
printf '   11b. the same file at mode 000:\n'
ladder "$work/c11"
show "$work/c11" 'Secret-shape scan (the redaction filter IS the scan)' | cut -c1-90

printf '\n== 12. the plan-citing row before any commit (scripts/guards/ledger-append-only.sh lines 342-345)\n'
export_tree c12
git -C "$work/c12" init -q || exit 1
printf '\n- DD-900: %s\n' "$plan_row" >>"$work/c12/$LEDGER"
(cd "$work/c12" && bash scripts/guards/ledger-append-only.sh 2>&1 | cut -c1-120; printf '   (exit %s)\n' "${PIPESTATUS[0]}") | sed 's/^/   /'

printf '\n== 13. the long row, uncommitted, with a corrupt index (line 748; ledger-append-only.sh line 347)\n'
clone c13
long_row >>"$work/c13/$LEDGER"
printf 'JUNKJUNKJUNK' >"$work/c13/.git/index"
ladder "$work/c13"
show "$work/c13" "$ROWS" | grep -v '^error\|^fatal'
grep -F 'ledger-append-only.sh' "$work/c13.log" | cut -c1-120
