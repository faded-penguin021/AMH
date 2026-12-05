#!/usr/bin/env bash
# Repo-local guard: placeholders are documented, and none survive in live files.
#
# Two failure modes, both real for a repo that ships templates:
#   1. A template gains a {{PLACEHOLDER}} nobody documents, so an adopter ships it
#      unfilled — the template's own instructions are the only place they would have
#      learned it existed.
#   2. This repo copies a template into its own live tree and leaves a placeholder in
#      it, which means the reference instance is not actually instantiated.
#
# Checks CODE against a documented set — it never parses prose to decide what is true.

set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." || exit 1

DOC=harness/PLACEHOLDERS.md
TEMPLATES=harness/templates
fails=0

if [ ! -f "$DOC" ]; then
	printf '%s is missing — placeholders would be undocumented by construction\n' "$DOC"
	exit 1
fi

# Checked: with these empty, both lists below were written to a path nobody made, read back as
# empty, and compared equal — the green line over an undocumented placeholder (DD-072).
documented=''
used=''
errs=''
listing=''
listing_o=''
live=''
hits=''
scratch_ok() { # scratch_ok <var>: makes one temporary file into <var>, and checks it is there
	local f
	f=$(mktemp) && [ -n "$f" ] && [ -f "$f" ] || return 1
	printf -v "$1" '%s' "$f"
}
cleanup() { rm -f -- ${documented:+"$documented"} ${used:+"$used"} ${errs:+"$errs"} \
	${listing:+"$listing"} ${listing_o:+"$listing_o"} ${live:+"$live"} ${hits:+"$hits"}; }
trap cleanup EXIT
if ! scratch_ok documented || ! scratch_ok used || ! scratch_ok errs ||
	! scratch_ok listing || ! scratch_ok listing_o || ! scratch_ok live || ! scratch_ok hits; then
	printf 'placeholder-integrity: no temporary file could be created — this guard checked NOTHING\n'
	exit 1
fi

# A file grep could not read is a file this guard did not look at. Every content pass sends
# grep's complaints to $errs, and a complaint, or a status above 1, fails the guard naming
# what was missed: discarded, an unreadable template or live file read as one with no
# placeholder in it, and the green line below said so (DD-148).
unread() { # unread <what> <status>
	printf 'placeholder-integrity: grep could not read %s (exit %s) — what it could not read was not checked:\n' "$1" "$2"
	sed 's/^/  /' "$errs"
	fails=$((fails + 1))
}

# Documented names: the leading `| \`NAME\` |` cell of each table row. Slash-separated
# cells (`QUESTION` / `DOC_PATH`) count as several names.
# shellcheck disable=SC2016 # the backticks belong to the sed script — it matches markdown
# code spans in the table cells. Expanding them would run the cell text as a command.
sed -n 's/^| *`\([^`]*\)`\( *\/ *`\([^`]*\)`\)* *|.*/\1 \3/p' "$DOC" | tr ' ' '\n' | grep -v '^$' | sort -u >"$documented"
rcs=("${PIPESTATUS[@]}")
# Read, not assumed: an unreadable $DOC left the documented list empty, which over a template set
# with no placeholder printed the green line, and otherwise blamed every placeholder on a missing
# row. `grep -v`'s 1 means only that the table yielded no name, which the comparison then reports.
if [ "${rcs[0]}" -ne 0 ] || [ "${rcs[1]}" -ne 0 ] || [ "${rcs[2]}" -gt 1 ] || [ "${rcs[3]}" -ne 0 ]; then
	printf 'placeholder-integrity: could not read the documented names from %s (sed %s, tr %s, grep %s, sort %s) — this guard checked NOTHING\n' \
		"$DOC" "${rcs[0]}" "${rcs[1]}" "${rcs[2]}" "${rcs[3]}"
	exit 1
fi

# `-I` and `LC_ALL=C` here for the reason the live-file pass below states: a binary template
# asset — an icon, a font — makes grep print its binary-file notice INSTEAD of the match, on
# stdout for grep <= 3.4, and `sed 's/[{}]//g'` passes that straight through as a placeholder
# NAME that `harness/PLACEHOLDERS.md` cannot document. Three greps read file content in this
# guard and all three carry the flags; the first draft of this fix carried two.
LC_ALL=C grep -rIhoE '\{\{[A-Z_][A-Z0-9_]*\}\}' "$TEMPLATES" 2>"$errs" |
	sed 's/[{}]//g' | sort -u >"$used"
rcs=("${PIPESTATUS[@]}")
# grep's 1 is "no match", which a template set may truthfully be; above 1, or any complaint,
# is a file it did not read. `sed` or `sort` failing leaves $used short, so either fails too.
if [ "${rcs[0]}" -gt 1 ] || [ -s "$errs" ]; then
	unread "every file under $TEMPLATES" "${rcs[0]}"
elif [ "${rcs[1]}" -ne 0 ] || [ "${rcs[2]}" -ne 0 ]; then
	printf 'placeholder-integrity: the template placeholder list could not be built (sed %s, sort %s) — this guard checked NOTHING\n' \
		"${rcs[1]}" "${rcs[2]}"
	exit 1
fi

undocumented=$(comm -23 "$used" "$documented")
if [ -n "$undocumented" ]; then
	printf 'used in %s but not documented in %s: %s\n' \
		"$TEMPLATES" "$DOC" "$(printf '%s' "$undocumented" | tr '\n' ' ')"
	fails=$((fails + 1))
fi

# Live files: this repo's OWN instance — the files that had to be instantiated. Everything
# under harness/ is the distributed product: templates carry placeholders by definition, the
# prose explains the convention, and the generated bundle inlines the templates verbatim.
# `PLACEHOLDER` and `X` are the generic words prose uses for a slot in general ("these
# carry {{PLACEHOLDER}}s", "every {{X}} is documented"), never an unfilled slot. Exempting
# the two metasyntactic names keeps this guard pointed at whole DIRECTORIES it cannot see
# into; excluding a directory to let one document through would be a standing hole for
# every file later put there.
#
# The listings' status and their emptiness are both read, as `path-refs.sh` reads its own: with
# `|| true` a failed listing — an export with no `.git`, a corrupt index, a `safe.directory`
# refusal — and an empty one both read as "none left unfilled" (DD-148). NUL-
# separated with `core.quotePath` off, so a path with a non-ASCII byte is listed as it is
# named instead of as a C-quoted string no file answers to. Tracked and untracked files are
# listed apart, because a file this guard cannot read splits on that line, as below.
git -c core.quotePath=false ls-files -c -z >"$listing"
rc=$?
if [ "$rc" -ne 0 ]; then
	printf 'placeholder-integrity: the tracked-file listing FAILED (exit %s) — this guard checked NOTHING\n' "$rc"
	exit 1
fi
git -c core.quotePath=false ls-files -o --exclude-standard -z >"$listing_o"
rc=$?
if [ "$rc" -ne 0 ]; then
	printf 'placeholder-integrity: the untracked-file listing FAILED (exit %s) — this guard checked NOTHING\n' "$rc"
	exit 1
fi
live_count=0
skipped=''
take_listing() { # take_listing <listing> <tracked: 1|0>
	local p
	while IFS= read -r -d '' p; do
		case $p in
		harness/* | scripts/guards/placeholder-integrity.sh) continue ;;
		esac
		# `-f`, because `git ls-files` answers from the INDEX: a tracked file deleted with
		# plain `rm` is still listed and has nothing left to fill, and a submodule or a link to
		# a directory is not a file to read.
		[ -f "$p" ] || continue
		# A file that cannot be READ splits as `path-refs.sh` splits it. A tracked one fails:
		# it is in the tree being verified, and nothing about it was checked. An untracked one
		# is skipped and named on every exit, never silently: Claude Code's sandbox leaves
		# unreadable placeholders in the tree, and every sandboxed ladder run failed on one
		# (DD-088); a session that cannot read a file cannot commit it either.
		if ! cat -- "$p" >/dev/null 2>&1; then
			if [ "$2" -eq 1 ]; then
				printf 'placeholder-integrity: could not read tracked file %s — it was checked for NOTHING\n' "$p"
				fails=$((fails + 1))
			else
				skipped="$skipped $p"
			fi
			continue
		fi
		printf '%s\0' "$p" >>"$live"
		live_count=$((live_count + 1))
	done <"$1"
}
take_listing "$listing" 1
take_listing "$listing_o" 0
if [ "$live_count" -eq 0 ] && [ "$fails" -eq 0 ]; then
	printf 'placeholder-integrity: the live-file listing named no readable file outside harness/ — this guard checked NOTHING\n'
	exit 1
fi

# `-I` on both passes, for the reason the ladder's citation rung carries it (AMH ledger row
# DC031): a binary file that matches makes grep print `Binary file <path> matches` instead of
# the match, on STDOUT for grep <= 3.4 — so the inner pass reads that notice as a token that
# is not `{{PLACEHOLDER}}` or `{{X}}`, and this guard reports an unfilled placeholder in a
# file nobody can fill. A binary file has no placeholder for a human to instantiate, so
# skipping one loses nothing this guard was ever checking.
#
# `LC_ALL=C` with it, because `-I` alone does not settle WHICH files are binary: grep before
# 3.5 — the versions this flag is here for — also classifies a file as binary on an encoding
# error in the current locale, so under a UTF-8 locale a Latin-1 text file would be skipped
# and its unfilled placeholder would go unseen. Under `C` the question is the NUL byte on
# every host, which is how the ladder's secret scan asks it.
#
# `xargs` folds every grep status from 1 to 125 into one of its own — 123 for GNU, 1 for BSD
# and busybox — so "no match in this batch" and "could not read a file" share a status there;
# grep's complaint on stderr is what tells them apart. Above 123 is xargs reporting a grep it
# could not run or that died, and any xargs error of its own lands on stderr too. $errs is
# emptied first: the template pass above may have left a complaint in it.
: >"$errs"
rc=0
[ "$live_count" -eq 0 ] ||
	LC_ALL=C xargs -0 grep -I -lE '\{\{[A-Z_][A-Z0-9_]*\}\}' -- <"$live" >"$hits" 2>"$errs" || rc=$?
if [ -s "$errs" ] || [ "$rc" -gt 123 ]; then
	unread 'every live file' "$rc"
fi
leftover=''
while IFS= read -r f; do
	# Captured, then matched: `| grep -qv` exits at the first unfilled slot, and under
	# `pipefail` the writer's EPIPE then reads as "every slot exempt" (DD-110).
	toks=$(LC_ALL=C grep -I -ohE '\{\{[A-Z_][A-Z0-9_]*\}\}' -- "$f" 2>"$errs")
	rc=$?
	if [ "$rc" -gt 1 ] || [ -s "$errs" ]; then
		unread "$f a second time" "$rc"
	elif [ "$rc" -eq 0 ] && grep -qvE '^\{\{(PLACEHOLDER|X)\}\}$' <<<"$toks"; then
		leftover="$leftover $f"
	fi
done <"$hits"
if [ -n "$leftover" ]; then
	printf 'unfilled placeholder(s) in live files:%s\n' "$leftover"
	fails=$((fails + 1))
fi

# Named on every exit, as `path-refs.sh` names its own (DD-089): a red run that hid them would
# leave the next one to find them. On the green line itself, because the ladder shows a passing
# guard's output there.
note=''
[ -z "$skipped" ] || note="; untracked file(s) that could not be read and were not checked:$skipped"
if [ "$fails" -ne 0 ]; then
	[ -z "$note" ] || printf '%s\n' "${note#; }"
	exit 1
fi
printf '%s placeholder(s) documented, none left unfilled%s\n' "$(wc -l <"$used" | tr -d ' ')" "$note"
