#!/usr/bin/env bash
# M2 of docs/plans/2026-11-10-queue-cycle-and-memory-tiers.md: measure the pressure and the flow.
# Read-only against this repository: every write goes to a throwaway clone under mktemp -d,
# removed on exit. Usage, from the repository root:
#
#   bash docs/plans/2026-11-10-queue-cycle-m2-replay.sh [--tideo <path-to-Tideo-clone>] [<commit>...]
#
# The committed output came from: --tideo <Tideo clone> 34f8f61 db69953
#
# Default commits: HEAD and db69953 (the 17.1.0 merge). Output goes to stdout; the committed
# output is 2026-11-10-queue-cycle-m2-replay.out beside it.
#
# Part 1 grows docs/STATE.md over the compression trigger the way ordinary work does, commits
# the grown file in the clone, folds only completed stages, and runs that clone's OWN
# guard_state_size and count_sentences from scripts/ladder.sh on the result: the landing
# verdict printed is the ladder's, not a re-implementation. Two growth shapes per commit:
#   changelog — copies of the tree's own Changelog entries, oldest first (a unit finished);
#   queue     — copies of the tree's median Owner-queue item (an item opened).
# The fold: every Changelog entry is a completed stage, so all of them become one pointer
# line; the Current state bullets fold_current_for names (per commit, judged by reading) are
# completed stages too; the preamble, Project, Owner queue and Decided non-items are left
# whole, as section 3 of the plan has it. No sentence is rewritten to move a counter.
#
# Part 2 lists every Owner-queue item heading each commit that touched docs/STATE.md opened
# or closed, over all history reachable from HEAD. A reworded heading shows as one close and
# one open. Squash merges hide whatever opened and closed inside one train.
#
# Part 3 (with --tideo) sizes Tideo's moved Decided non-items file over its history and lists
# every added line, on every ref since 2026-10-06, that names the decline list, so each can be
# read for whether it re-proposes a decline.
set -euo pipefail

tideo=''
commits=()
while [ $# -gt 0 ]; do
	case $1 in
	--tideo) tideo=$2; shift 2 ;;
	*) commits+=("$1"); shift ;;
	esac
done
[ ${#commits[@]} -gt 0 ] || commits=(HEAD db69953)

repo=$(git rev-parse --show-toplevel)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

# Completed-stage Current state bullets per commit, matched by a fixed string on the bullet's
# first line. db69953: the adapter and ladder-throughput plans, both finished (DD-117, DD-128).
fold_current_for() {
	case $1 in
	db69953*) printf '%s\n' '2026-11-23-antigravity-gemini-adapter.md' '2026-11-25-ladder-throughput.md' ;;
	esac
}

# Section byte and sentence table for a state file, using the given count_sentences.
section_table() { # <file>
	local f=$1 tmp=$work/sec
	rm -rf "$tmp"; mkdir -p "$tmp"
	awk -v d="$tmp" 'BEGIN{n=0; name="preamble"} /^## /{n++; name=$0} {print > (d "/" sprintf("%02d", n))} ' "$f"
	local s
	for s in "$tmp"/*; do
		printf '  %-58s %6s B %3s sentences\n' "$(head -1 "$s" | cut -c1-58 | sed 's/^## //;1s/^#.*/preamble/')" "$(wc -c <"$s")" "$(count_sentences "$s")"
	done
	printf '  %-58s %6s B %3s sentences\n' 'whole file' "$(wc -c <"$f")" "$(count_sentences "$f")"
}

# Prints the protected sections' total: preamble, Project, Owner queue, Decided non-items.
protected_total() { # <file>
	awk '/^## /{p = ($0 ~ /^## (Project|Owner queue|Decided non-items)/)} NR==1{p=1} p' "$1" >"$work/prot"
	printf '%s B and %s sentences' "$(wc -c <"$work/prot")" "$(count_sentences "$work/prot")"
}

grow() { # <file> <mode> <trigger-bytes> — append until the file is over the trigger
	local f=$1 mode=$2 trig=$3 i=0
	if [ "$mode" = changelog ]; then
		# The tree's own Changelog entries, oldest first, re-dated as replayed units.
		rm -f "$work"/e[0-9]*
		awk -v d="$work" '
			/^## Changelog/{c=1; next} /^## /{c=0}
			c && /^- /{n++; out=sprintf("%s/e%03d", d, n); print > out; next}
			c && n && /^  /{print > out}' "$f"
		local entries=("$work"/e[0-9]*)
		local n=${#entries[@]} k
		while [ "$(wc -c <"$f")" -le "$trig" ]; do
			k=$((n - 1 - i % n)) # oldest first
			# Insert after the Changelog intro paragraph, newest-first as the file orders it.
			sed 's/^- [0-9-]*\( through [0-9-]*\)\{0,1\} — /- 2026-12-31 — replayed: /' "${entries[$k]}" | sed '/^$/d' >"$work/new"
			awk -v nf="$work/new" '
				/^## Changelog/{c=1; print; next}
				c==1 && /^- /{while((getline l < nf)>0) print l; close(nf); c=2}
				{print}' "$f" >"$f.tmp" && mv "$f.tmp" "$f"
			i=$((i + 1))
		done
	else
		# The median open item by bytes, copied with a numbered heading.
		awk '/^## Owner queue/{q=1;next} /^## /{q=0} q' "$f" | awk 'BEGIN{RS=""} /^\*\*OPEN/{print length($0) "\t" NR}' \
			| sort -n >"$work/sizes"
		local m idx
		m=$(( ($(wc -l <"$work/sizes") + 1) / 2 ))
		idx=$(sed -n "${m}p" "$work/sizes" | cut -f2)
		awk '/^## Owner queue/{q=1;next} /^## /{q=0} q' "$f" | awk -v k="$idx" 'BEGIN{RS=""} NR==k{print}' >"$work/item"
		while [ "$(wc -c <"$f")" -le "$trig" ]; do
			i=$((i + 1))
			# An unchanged copy, so each addition is exactly the median item's bytes and sentences.
			cp "$work/item" "$work/new"
			awk -v nf="$work/new" '
				/^## Owner queue/{q=1}
				q && /^## / && !/^## Owner queue/{while((getline l < nf)>0) print l; close(nf); print ""; q=0}
				{print}' "$f" >"$f.tmp" && mv "$f.tmp" "$f"
		done
	fi
	printf '%s' "$i"
}

fold() { # <file> <commit> — fold completed stages only
	local f=$1 c=$2 pat
	# Changelog: keep the heading and its intro paragraph, collapse every entry into one line.
	local oldest newest
	newest=$(awk '/^## Changelog/{c=1;next} /^## /{c=0} c && /^- [0-9]/{print $2; exit}' "$f")
	oldest=$(awk '/^## Changelog/{c=1;next} /^## /{c=0} c && /^- [0-9]/{d=$2} END{print d}' "$f")
	awk -v o="$oldest" -v n="$newest" '
		/^## Changelog/{c=1; print; next}
		c && /^- /{if(!done){print "- " o " through " n " — **Everything, folded** (the ledger rows the folded lines cited; `docs/history/`)."; done=1}; skip=1; next}
		c && skip && /^  /{next}
		c && skip && /^$/{next}
		{skip=0; print}' "$f" >"$f.tmp" && mv "$f.tmp" "$f"
	# Current state: drop the completed-stage bullets named for this commit, continuations too.
	while IFS= read -r pat; do
		[ -n "$pat" ] || continue
		awk -v p="$pat" '
			/^## /{cs = ($0 == "## Current state")}
			cs && /^- / {drop = (index($0, p) > 0)}
			cs && drop && (/^- / || /^  /) {next}
			{drop=0; print}' "$f" >"$f.tmp" && mv "$f.tmp" "$f"
	done < <(fold_current_for "$c")
}

echo "# M2 replay — run $(date -u +%Y-%m-%dT%H:%MZ) from $(git -C "$repo" rev-parse --short HEAD), bash ${BASH_VERSION%%(*}"
echo
echo "## Part 1 — over the trigger, then a fold of completed stages only"

for c in "${commits[@]}"; do
	sha=$(git -C "$repo" rev-parse --short "$c^{commit}")
	for mode in changelog queue; do
		d=$work/clone-$sha-$mode
		git clone -q --no-hardlinks "$repo" "$d"
		(
			cd "$d"
			git checkout -q --detach "$sha"
			# This tree's own thresholds and its own landing check.
			eval "$(grep -E '^(STATE_FILE|STATE_COMPRESS_TO_KB|STATE_COMPRESS_TO_SENTENCES|STATE_WARN_KB|STATE_HARD_KB|STATE_EDIT_DELTA_BYTES)=' amh.conf)"
			fns=$(sed -n '/^count_sentences() {/,/^}/p; /^guard_state_size() {/,/^}/p' scripts/ladder.sh)
			case $fns in *'guard_state_size()'*'}'*) ;; *) echo "could not extract guard_state_size at $sha" >&2; exit 1 ;; esac
			eval "$fns"
			# The verdict functions guard_state_size calls; the eval'd body is what calls them.
			# shellcheck disable=SC2317,SC2329 # reached only through the eval'd guard_state_size
			section() { :; }
			# shellcheck disable=SC2317,SC2329 # reached only through the eval'd guard_state_size
			ok() { echo "  ladder: ok — $*"; }
			# shellcheck disable=SC2317,SC2329 # reached only through the eval'd guard_state_size
			warn() { echo "  ladder: WARN — $*"; }
			# shellcheck disable=SC2317,SC2329 # reached only through the eval'd guard_state_size
			fail() { echo "  ladder: FAIL — $*"; }
			# shellcheck disable=SC2317,SC2329 # reached only through the eval'd guard_state_size
			has_git() { return 0; }
			TMP=$d/.tmp; mkdir -p "$TMP"
			trig=$((STATE_WARN_KB * 1024))
			echo
			echo "### $sha, growth by $mode"
			echo "Before growth:"
			section_table "$STATE_FILE"
			echo "  protected (preamble, Project, Owner queue, Decided non-items): $(protected_total "$STATE_FILE")"
			added=$(grow "$STATE_FILE" "$mode" "$trig")
			echo "Grown by $added $mode addition(s) to $(wc -c <"$STATE_FILE") B, $(count_sentences "$STATE_FILE") sentences; committed in the clone. Ladder on the grown file:"
			git add "$STATE_FILE"
			git -c user.name=m2-replay -c user.email=m2-replay@invalid commit -q -m 'replay: grow' --no-verify
			guard_state_size || true # its early returns are non-zero and mean "nothing to judge"
			fold "$STATE_FILE" "$sha"
			echo "After the fold:"
			section_table "$STATE_FILE"
			echo "  protected: $(protected_total "$STATE_FILE")"
			b=$(wc -c <"$STATE_FILE"); s=$(count_sentences "$STATE_FILE")
			cb=$((STATE_COMPRESS_TO_KB * 1024)); cs=$STATE_COMPRESS_TO_SENTENCES
			echo "  out of the fold's reach: $(( b > cb ? b - cb : 0 )) B and $(( s > cs ? s - cs : 0 )) sentences over the landing ceilings ($cb B, $cs sentences)"
			echo "Landing check (this tree's guard_state_size, HEAD = the grown file):"
			guard_state_size || true # its early returns are non-zero and mean "nothing to judge"
		)
	done
	# Headroom: median items a fold of the ungrown tree could still absorb.
	d=$work/clone-$sha-changelog
	(
		cd "$d"
		git checkout -q -f --detach "$sha" # the changelog run left its fold in the tree
		eval "$(grep -E '^(STATE_COMPRESS_TO_KB|STATE_COMPRESS_TO_SENTENCES)=' amh.conf)"
		eval "$(sed -n '/^count_sentences() {/,/^}/p' scripts/ladder.sh)"
		eval "$(grep -E '^STATE_FILE=' amh.conf)"
		fold "$STATE_FILE" "$sha"
		b=$(wc -c <"$STATE_FILE"); s=$(count_sentences "$STATE_FILE")
		awk '/^## Owner queue/{q=1;next} /^## /{q=0} q' "$STATE_FILE" | awk 'BEGIN{RS=""} /^\*\*OPEN/{print length($0)+2}' | sort -n >"$work/sz"
		awk '/^## Owner queue/{q=1;next} /^## /{q=0} q' "$STATE_FILE" | awk 'BEGIN{RS=""} /^\*\*OPEN/{print}' >"$work/items"
		n=$(wc -l <"$work/sz"); med=$(sed -n "$(( (n + 1) / 2 ))p" "$work/sz")
		qs=$(count_sentences "$work/items")
		echo
		echo "### $sha, headroom of a fold with no growth"
		echo "  folded floor: $b B, $s sentences; $n open items, median $med B, $qs sentences across them"
		echo "  room under the ceilings: $(( STATE_COMPRESS_TO_KB * 1024 - b )) B and $(( STATE_COMPRESS_TO_SENTENCES - s )) sentences"
	)
done

echo
echo "## Part 2 — Owner-queue headings opened (+) and closed (-), per commit that touched docs/STATE.md"
echo "Item = a paragraph in the Owner queue starting **OPEN, or a top-level bullet; heading = its first 70 characters."
prev=$work/q-prev; : >"$prev"
git -C "$repo" log --reverse --format='%h %ad' --date=short -- docs/STATE.md | while read -r c dt; do
	git -C "$repo" show "$c:docs/STATE.md" \
		| awk '/^## Owner queue/{q=1;next} /^## /{q=0} q && !/^>/' \
		| awk 'BEGIN{RS=""} /^(\*\*OPEN|- )/{sub(/^\*\*OPEN[^A-Za-z`]*/,""); sub(/^- /,""); gsub(/\n/," "); print substr($0,1,70)}' \
		| sort -u >"$work/q-cur"
	o=$(comm -13 "$prev" "$work/q-cur"); x=$(comm -23 "$prev" "$work/q-cur")
	if [ -n "$o$x" ]; then
		echo "$dt $c open=$(wc -l <"$work/q-cur") state=$(git -C "$repo" show "$c:docs/STATE.md" | wc -c)B"
		[ -z "$o" ] || printf '%s\n' "$o" | sed 's/^/  + /'
		[ -z "$x" ] || printf '%s\n' "$x" | sed 's/^/  - /'
	fi
	cp "$work/q-cur" "$prev"
done

echo
echo "Release tags present in this clone (refs as last fetched), for each version a heading above asks to tag or publish:"
git -C "$repo" log --format=%h -- docs/STATE.md | while read -r c; do
	# shellcheck disable=SC2016 # the backticks are literal Markdown in the headings matched
	git -C "$repo" show "$c:docs/STATE.md" | awk '/^## Owner queue/{q=1;next} /^## /{q=0} q' \
		| grep -oE '^\*\*OPEN — (cut|publish|tag and publish|tag the drafted|tag `amh-v|`amh-v|decide when the)[^0-9]*[0-9]+\.[0-9]+\.[0-9]+' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+$' || :
done | sort -u -V | while read -r v; do
	if git -C "$repo" rev-parse -q --verify "refs/tags/amh-v$v" >/dev/null; then printf '  %s tagged\n' "$v"; else printf '  %s NO TAG\n' "$v"; fi
done

if [ -n "$tideo" ]; then
	echo
	echo "## Part 3 — Tideo's moved Decided non-items"
	f=docs/rebuild/DECIDED_NON_ITEMS.md
	git -C "$tideo" log --all --format='%h %ad' --date=short -- "$f" | while read -r c dt; do
		echo "  $dt $c $f: $(git -C "$tideo" show "$c:$f" 2>/dev/null | wc -c) B"
	done
	echo "  HEAD $(git -C "$tideo" rev-parse --short HEAD) $f: $(git -C "$tideo" show "HEAD:$f" | wc -c) B"
	echo "Every added line, on every ref since 2026-10-06, naming the decline list or a re-proposal (the file itself excluded):"
	git -C "$tideo" log --all --since=2026-10-06 --format='@@ %h %ad %s' --date=short -p -U0 -- . ":!$f" \
		| awk '/^@@ [0-9a-f]+ /{c=$2" "$3; next} /^\+[^+]/{print c" | "substr($0,2)}' \
		| grep -iE 'decided non-item|DECIDED_NON_ITEMS|re-?propos|which .{0,40}declines' \
		| sed 's/^/  /' | cut -c1-200 | sort -u
fi
