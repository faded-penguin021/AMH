#!/usr/bin/env bash
# M5b of docs/plans/2026-11-10-queue-cycle-and-memory-tiers.md: does the ledger's rollover
# boundary still mean anything? Read-only: it reads the working tree and `git show`s history,
# and writes nothing. Usage, from the repository root:
#
#   bash docs/plans/2026-11-10-queue-cycle-m5b-replay.sh
#
# The committed output is 2026-11-10-queue-cycle-m5b-replay.out beside it, taken on the tree of
# f66b6e0, the unit's base, before its own ledger row was appended; run later, every figure
# moves by the rows added since. It runs under LC_ALL=C so byte counts are bytes, and needs GNU
# date for its `-d` arithmetic.
#
# Part 1 sizes every volume of the chain: lines, bytes, rows, and the line the last row starts
#        on (what the rollover rung compares with LEDGER_LINE_CAP), then bytes per row, bytes
#        per line, and how many rows are one physical line.
# Part 2 sizes volume D at every commit reachable from HEAD that changed it. Squash merges on
#        main hide the commits inside a train, so the series is coarse where a train landed.
# Part 3 projects when volume D crosses the line cap, at its own lines and bytes per row so
#        far, and at two row rates. ESTIMATED: nothing here has rolled.
# Part 4 is what a topical search costs, per volume and over the chain the runbook's
#        headline-first example walks: whole matching rows (plain grep) against one headline
#        line per matching row (that example, copied from docs/RUNBOOK.md).
# Part 5 lists what in scripts/ and scripts/guards/ names the live volume, and what walks the chain.
set -euo pipefail
export LC_ALL=C

cap=$(sed -n 's/^LEDGER_LINE_CAP=//p' amh.conf)
row_re='^- D[A-Z]*-[0-9]+'
volumes=(docs/LEDGER.md docs/LEDGER_*.md)

# Rows per volume, one record per row: <file> <first line> <physical non-blank lines> <bytes>.
rows_of() {
	awk -v re="$row_re" '
		function out() { if (start) print FILENAME, start, n, b }
		$0 ~ re { out(); start = FNR; n = 0; b = 0 }
		start && NF { n++; b += length($0) + 1 }
		END { out() }
	' "$1"
}

echo "== M5b replay at $(git rev-parse --short HEAD), $(date -u +%F), LEDGER_LINE_CAP=$cap"
echo
echo "== Part 1: the volume chain"
printf '%-18s %6s %8s %5s %9s %8s %9s %9s\n' volume lines bytes rows last_row B/row B/line one-line
for f in "${volumes[@]}"; do
	lines=$(wc -l <"$f"); bytes=$(wc -c <"$f")
	rows_of "$f" >"${TMPDIR:-/tmp}/m5b.$$"
	rows=$(wc -l <"${TMPDIR:-/tmp}/m5b.$$")
	last=$(tail -1 "${TMPDIR:-/tmp}/m5b.$$" | cut -d' ' -f2)
	rowbytes=$(awk '{s += $4} END {print s}' "${TMPDIR:-/tmp}/m5b.$$")
	one=$(awk '$3 == 1' "${TMPDIR:-/tmp}/m5b.$$" | wc -l)
	printf '%-18s %6d %8d %5d %9d %8d %9d %9s\n' "$f" "$lines" "$bytes" "$rows" "$last" \
		$((rowbytes / rows)) $((bytes / lines)) "$one/$rows"
done
rm -f "${TMPDIR:-/tmp}/m5b.$$"
echo "(B/row counts only a row's own non-blank lines; B/line is the whole file's bytes over its lines.)"
echo
echo "== Part 2: volume D at each commit that changed it (date commit rows lines bytes last_row)"
git log --reverse --format='%ad %h' --date=short -- docs/LEDGER_D.md | while read -r d c; do
	git show "$c:docs/LEDGER_D.md" >"${TMPDIR:-/tmp}/m5b.$$" 2>/dev/null || continue
	r=$(grep -cE "$row_re" "${TMPDIR:-/tmp}/m5b.$$" || true)
	l=$(wc -l <"${TMPDIR:-/tmp}/m5b.$$"); b=$(wc -c <"${TMPDIR:-/tmp}/m5b.$$")
	lr=$(grep -nE "$row_re" "${TMPDIR:-/tmp}/m5b.$$" | tail -1 | cut -d: -f1)
	echo "$d $c $r $l $b ${lr:-none}"
done
rm -f "${TMPDIR:-/tmp}/m5b.$$"
echo
echo "== Part 3: when volume D crosses the cap (ESTIMATED)"
first=$(grep -nE "$row_re" docs/LEDGER_D.md | sed -n 1p | cut -d: -f1)
last=$(grep -nE "$row_re" docs/LEDGER_D.md | tail -1 | cut -d: -f1)
rows=$(grep -cE "$row_re" docs/LEDGER_D.md)
bytes=$(wc -c <docs/LEDGER_D.md)
pre=$(head -n $((first - 1)) docs/LEDGER_D.md | wc -c)
born=$(git log --reverse --format=%ad --date=short -- docs/LEDGER_D.md | sed -n 1p)
recent_from=$(date -u -d "$(git log -1 --format=%ad --date=short) - 30 days" +%F)
# The window runs from the OLDEST commit inside it, measured as that commit left the volume,
# never from its parent: a squash merge's parent can be a month older, and dividing its rows
# by 30 days would inflate the rate.
recent=$(git log --since="$recent_from" --format=%h -- docs/LEDGER_D.md | tail -1)
recent_from=$(git log -1 --format=%ad --date=short "$recent")
rows_then=$(git show "$recent:docs/LEDGER_D.md" | grep -cE "$row_re" || true)
last_then=$(git show "$recent:docs/LEDGER_D.md" | grep -nE "$row_re" | tail -1 | cut -d: -f1)
awk -v first="$first" -v last="$last" -v rows="$rows" -v bytes="$bytes" -v pre="$pre" \
	-v cap="$cap" -v born="$born" -v today="$(git log -1 --format=%ad --date=short)" \
	-v recent_from="$recent_from" -v rows_then="$rows_then" -v last_then="$last_then" '
	function days(a, b,   ca, cb) {
		gsub(/-/, " ", a); gsub(/-/, " ", b)
		return (mktime(b " 00 00 00") - mktime(a " 00 00 00")) / 86400
	}
	BEGIN {
		lpr = (last - first) / (rows - 1); bpr = (bytes - pre) / rows
		at = int((cap - first) / lpr) + 2
		printf "lines per row so far %.2f; bytes per row %d; preamble %d lines, %d B\n", lpr, bpr, first - 1, pre
		printf "a row starts past line %d at about row %d, the volume then about %d KB\n", cap, at, (pre + at * bpr) / 1024
		life = days(born, today); r1 = rows / life; r2 = (rows - rows_then) / days(recent_from, today)
		printf "rate over the volume'"'"'s life (%s to %s): %.2f rows/day -> about %d days to go\n", born, today, r1, (at - rows) / r1
		printf "rate over the last 30 days (from %s, the oldest change inside them): %.2f rows/day -> about %d days to go\n", recent_from, r2, (at - rows) / r2
		# The same projection at the lines per row of the last 30 days: the early rows wrapped.
		lpr2 = (last - last_then) / (rows - rows_then); at2 = rows + int((cap - last) / lpr2) + 1
		printf "at the same window'"'"'s %.2f lines per row: about row %d, about %d KB, about %d days at that rate\n", lpr2, at2, (pre + at2 * bpr) / 1024, (at2 - rows) / r2
	}'
echo "(awk mktime is a gawk/mawk extension; both are on this host.)"
echo
echo "== Part 4: what a topical search returns (bytes: whole rows | headline lines)"
headlines() {
	q=$1 awk '
	  function hit() {
	    if (row != "" && index(tolower(row), tolower(ENVIRON["q"]))) {
	      match(row, /D[A-Z]*-[0-9]+/); id = substr(row, RSTART, RLENGTH)
	      h = substr(row, index(row, ": ") + 2); j = index(substr(h, 3), "**")
	      print f ": " id ": " (substr(h, 1, 2) == "**" && j ? substr(h, 3, j - 1) : substr(h, 1, 120))
	    }
	    row = ""
	  }
	  { sub(/\r$/, "") }
	  /^- D[A-Z]*-[0-9]+/ { hit(); row = $0; f = FILENAME; next }
	  FNR == 1 { hit() }
	  row != "" && NF { sub(/^[ \t]+/, ""); row = row " " $0 }
	  END { hit() }
	' "${@:2}"
}
printf '%-15s' query; for f in "${volumes[@]}" chain; do printf ' %20s' "${f#docs/}"; done; echo
for q in Windows 'command guard' ledger rollover; do
	printf '%-15s' "$q"
	for f in "${volumes[@]}" chain; do
		set -- "$f"; [ "$f" = chain ] && set -- "${volumes[@]}"
		w=$({ grep -ihF -- "$q" "$@" || true; } | wc -c)
		h=$(headlines "$q" "$@" | wc -c)
		printf ' %20s' "$w|$h"
	done
	echo
done
echo "(whole rows: grep -iF prints matching physical lines, which in volume D are whole rows and"
echo " in the wrapped volumes are fragments, so the closed volumes' whole-row figures are low.)"
echo
echo "== Part 5: what in scripts/ and scripts/guards/ names the live volume, and what walks the chain"
grep -nE 'live_ledger|live_volume|chain_volumes|load_chain|worktree_chain_paths|materialize_head_chain' \
	scripts/*.sh scripts/guards/*.sh | grep -vE ':[[:space:]]*#' || true
echo "(ledger-append-only.sh names the live volume only to say where a NEW row belongs; it reads the chain."
echo " Not matched above: path-refs.sh's row_in_ref loads one committed volume to slice out one row,"
echo " for a row whose path no longer resolves, and keeps only that row.)"
