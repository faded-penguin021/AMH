#!/usr/bin/env bash
# Fixture suite for this repo's OWN guards (scripts/guards/*.sh).
#
# The shipped fixture suite (scripts/test-ladder-guards.sh) is byte-compared against
# its template, so repo-local fixtures cannot live there — putting them there would
# contaminate the repo-agnostic artifact, which is the thing copy-drift.sh exists to
# prevent. They live here instead, run from scripts/verify.sh, which is the ladder's
# repo-owned extension point.
#
# Until this file existed, every repo-local guard shipped untested while the
# constitution demanded a fixture for each — the rule was unsatisfiable as written.
#
# Method: snapshot the working tree into a throwaway git repo, break exactly one
# thing, and assert the guard's verdict. Never mutate the real tree — a suite that
# leaves the repo dirty when interrupted is worse than no suite.

set -uo pipefail

sed_in_place() { # <sed-expression> <file>
	local expression=$1 file=$2 tmp="${2}.amh-sed.$$"
	sed "$expression" "$file" >"$tmp" || {
		rm -f "$tmp"
		return 1
	}
	cat "$tmp" >"$file" && rm -f "$tmp"
}

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
# Checked: an empty WORK puts every fixture at the filesystem root, and the suite would go on
# to report on trees it never built.
if ! WORK=$(mktemp -d) || [ -z "$WORK" ] || [ ! -d "$WORK" ]; then
	printf '%s: no scratch directory could be created — no fixture ran\n' "${0##*/}" >&2
	exit 1
fi
trap 'rm -rf "$WORK"' EXIT

export GIT_AUTHOR_NAME=amh-test GIT_AUTHOR_EMAIL=amh@test.invalid
export GIT_COMMITTER_NAME=amh-test GIT_COMMITTER_EMAIL=amh@test.invalid

PASSED=0
FAILED=0
EXPECT_PATH_PREFIX=

snapshot() { # snapshot <name> -> prints the path
	local d="$WORK/$1"
	mkdir -p "$d"
	(cd "$ROOT" && git ls-files -co --exclude-standard -z | tar -cf - --null -T -) |
		(cd "$d" && tar -xf -)
	(
		cd "$d" || exit 1
		# The throwaway repo models this repository's real topology — a session branch one
		# commit ahead of DEFAULT_BRANCH — and both halves are load-bearing for path-refs.sh:
		#
		#   `-b main` rather than git's configured default, or the default-branch baseline the
		#   guard falls back to when history cannot classify a citation would resolve on one
		#   developer's machine and not on another's.
		#
		#   The extra commit, because a baseline that resolves to the SAME COMMIT as HEAD tells
		#   the guard nothing beyond "this row is committed", and it declines to answer from one.
		#   A snapshot whose only branch was main would leave every fixture asserting the verdict
		#   for an uninformative baseline rather than a real one.
		git init -q -b main .
		git add -A
		git commit -qm snapshot
		git checkout -q -b session/fixture
		git commit -q --allow-empty -m 'session branch, one ahead of main'
	)
	printf '%s' "$d"
}

# Three verdicts, matching the ladder's repo-local contract: pass is exit 0, warn is exit 2
# whose output BEGINS with `WARN ` (anything else at exit 2 is a broken guard, which the
# ladder reports as a failure and so does this helper), and fail is any other non-zero exit.
# `fail` deliberately does not accept a marked warning: the ladder stays green on one, so a
# fixture that took it for a failure would assert the opposite of what an adopter sees.
is_marked_warn() { # is_marked_warn <rc> <output>
	[ "$1" -eq 2 ] && [ "$2" != "${2#WARN }" ]
}

expect() { # expect <pass|fail|warn> <name> <dir> <guard> [message-substring]
	local want=$1 name=$2 dir=$3 guard=$4 want_msg=${5:-}
	local out rc
	# EXPECT_PATH_PREFIX prepends one directory to PATH for a single case. It is how a guard's
	# reaction to a TOOL that misbehaves can be tested at all: a tree can be posed into yielding
	# an EMPTY listing, never a truncated one, so the shim has to sit on PATH. Empty for every
	# other case, and `${x:+}` keeps that safe under `set -u`.
	# shellcheck disable=SC2086  # $guard may carry arguments, e.g. "x.sh --tag v1"
	out=$(cd "$dir" && PATH="${EXPECT_PATH_PREFIX:+$EXPECT_PATH_PREFIX:}$PATH" bash scripts/guards/$guard 2>&1)
	rc=$?
	if [ "$want" = pass ] && [ "$rc" -ne 0 ]; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — expected pass, got %d\n%s\n' "$name" "$rc" "$out" >&2
	elif [ "$want" = warn ] && ! is_marked_warn "$rc" "$out"; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — expected a WARN-marked exit 2, got %d\n%s\n' "$name" "$rc" "$out" >&2
	elif [ "$want" = fail ] && { [ "$rc" -eq 0 ] || is_marked_warn "$rc" "$out"; }; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — expected failure, guard did not fail (exit %d)\n%s\n' "$name" "$rc" "$out" >&2
	elif [ -n "$want_msg" ] && ! grep -qF "$want_msg" <<<"$out"; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — verdict right but message never mentioned %s\n%s\n' "$name" "$want_msg" "$out" >&2
	else
		PASSED=$((PASSED + 1))
	fi
}

printf 'repo-local guard fixtures\n'

base=$(snapshot base)
expect pass "copy-drift: clean tree" "$base" copy-drift.sh
expect pass "dist-drift: clean tree" "$base" dist-drift.sh
expect pass "placeholder-integrity: clean tree" "$base" placeholder-integrity.sh
expect pass "version-lockstep: clean tree" "$base" version-lockstep.sh
# The count is pinned, and it is not decoration. This repository carries exactly one historical
# ledger path drift: committed row DC-033 names a plan that has since been archived to
# docs/history/. Every path-refs case below that asserts an exemption count therefore asserts
# ITS OWN plus this one, and this line is where a change to the repository's own drift is
# reported first — with a legible message — instead of as a puzzling off-by-one everywhere else.
expect pass "path-refs: clean tree" "$base" path-refs.sh \
	"1 historical ledger path drift exemption(s)"
expect pass "manifest-drift: clean tree" "$base" manifest-drift.sh
expect pass "adapter-set: clean tree" "$base" adapter-set.sh
expect pass "doc-navigation: clean tree" "$base" doc-navigation.sh
expect pass "config-schema: clean tree" "$base" config-schema.sh
expect pass "ledger-append-only: clean tree" "$base" ledger-append-only.sh
expect pass "shipped-citations: clean tree" "$base" shipped-citations.sh
expect pass "bearer-fixture-construction: current template" "$base" bearer-fixture-construction.sh

# --- bearer-fixture-construction --------------------------------------------
d=$(snapshot bearer_fixture_plain_alnum)
# shellcheck disable=SC2016  # mutate literal command substitutions in the fixture source.
sed_in_place 's/$(rand_upper 8)$(rand_alnum 32)/$(rand_alnum 40)/' \
	"$d/harness/templates/scripts/redact.sh"
expect fail "bearer-fixture-construction: unrestricted token cannot replace the guaranteed prefix" "$d" \
	bearer-fixture-construction.sh "D-024's fixture satisfied the production predicate only probabilistically"

d=$(snapshot bearer_fixture_reordered)
# shellcheck disable=SC2016  # mutate literal command substitutions in the fixture source.
sed_in_place 's/$(rand_upper 8)$(rand_alnum 32)/$(rand_alnum 32)$(rand_upper 8)/' \
	"$d/harness/templates/scripts/redact.sh"
expect fail "bearer-fixture-construction: guaranteed prefix cannot follow the unrestricted tail" "$d" \
	bearer-fixture-construction.sh "prefix-before-tail construction"

d=$(snapshot bearer_fixture_decoy)
# shellcheck disable=SC2016  # mutate literal command substitutions in the fixture source.
sed_in_place 's/"$(rand_upper 8)$(rand_alnum 32)")"/"$(rand_alnum 40)")" "$(rand_upper 8)$(rand_alnum 32)"/' \
	"$d/harness/templates/scripts/redact.sh"
expect fail "bearer-fixture-construction: a surplus argument cannot decoy the guard" "$d" \
	bearer-fixture-construction.sh "prefix-before-tail construction"

d=$(snapshot bearer_fixture_absent)
sed_in_place '/st_redacted bearer_header/d' "$d/harness/templates/scripts/redact.sh"
expect fail "bearer-fixture-construction: missing fixture checks nothing" "$d" \
	bearer-fixture-construction.sh "checked NOTHING"

d=$(snapshot bearer_fixture_duplicated)
duplicate=$(sed -n '/st_redacted bearer_header/p' "$d/harness/templates/scripts/redact.sh")
printf '%s\n' "$duplicate" >>"$d/harness/templates/scripts/redact.sh"
expect fail "bearer-fixture-construction: duplicate fixture is not accepted by first match" "$d" \
	bearer-fixture-construction.sh "expected exactly one"


# --- ledger-append-only -------------------------------------------------------
d=$(snapshot ledger_append_only_delete)
awk 'BEGIN { drop = 0 } /^- D-001 / { drop = 1 } /^- D-002 / { drop = 0 } !drop { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a committed row cannot be deleted" "$d" \
	ledger-append-only.sh "D-001 existed at HEAD but is missing"

d=$(snapshot ledger_append_only_staged_delete)
awk 'BEGIN { drop = 0 } /^- D-001 / { drop = 1 } /^- D-002 / { drop = 0 } !drop { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
(cd "$d" && git add docs/LEDGER.md)
expect fail "ledger-append-only: a staged committed-row deletion cannot bypass the guard" "$d" \
	ledger-append-only.sh "D-001 existed at HEAD but is missing"

d=$(snapshot ledger_append_only_rewrite)
sed '0,/This repository is both the harness/s//This repository WAS both the harness/' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a committed row cannot be rewritten" "$d" \
	ledger-append-only.sh "D-001 existed at HEAD and was edited"

d=$(snapshot ledger_append_only_superseded)
awk '/^- D-002 / && !done { print "  Superseded by DB-999."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: strict superseded pointer is allowed" "$d" ledger-append-only.sh

# The second pointer verb (owner, 2026-08-25). `Corrected by` is for the DB-014 shape: one
# detail stale under a principle that still stands, where supersession would misdirect the
# reader. The guard checks the FORM only — these fixtures pin the form, and nothing pins the
# choice of verb, which is reviewer territory by construction.
d=$(snapshot ledger_append_only_corrected)
awk '/^- D-002 / && !done { print "  Corrected by DB-999."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: strict corrected pointer is allowed" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_corrected_and_cited)
awk '/^- D-004: / { sub(":", " [cited]:") } /^- D-005/ { print "  Corrected by DB-999." } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: cited marker and strict corrected pointer may be added together" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_corrected_not_last)
awk '/^- D-002 / && !done { print "  Corrected by DB-999."; print "  trailing prose after the pointer."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a corrected pointer that is not the final line is a rewrite" "$d" \
	ledger-append-only.sh "existed at HEAD and was edited"

d=$(snapshot ledger_append_only_corrected_plus_prose)
awk '/^- D-002 / && !done { print "  Corrected by DB-999."; done = 1 } { sub(/harness/, "HARNESS"); print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a corrected pointer cannot smuggle a prose edit alongside it" "$d" \
	ledger-append-only.sh "existed at HEAD and was edited"

# The one-pointer limit, at the shape that used to evade it: the base row's pointer is not its
# last line, so a `tail -n 1` check saw no pointer and let the row gain a second one.
d=$(snapshot ledger_append_only_second_pointer_midrow)
awk '/^- D-002 / && !done { print "  Superseded by DB-998."; print "  prose keeping the pointer off the end."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
(cd "$d" && git add -A && git commit -qm "row whose pointer is not last")
# Same anchor as above on purpose: both appends land at the end of the SAME row, which is what
# makes this a second pointer rather than a first one on a neighbour.
awk '/^- D-002 / && !done { print "  Corrected by DB-999."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a row already carrying a mid-row pointer cannot gain a second" "$d" \
	ledger-append-only.sh "existed at HEAD and was edited"

d=$(snapshot ledger_append_only_corrected_malformed)
awk '/^- D-002 / && !done { print "  Corrected by DB-999"; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a corrected pointer missing its period is a rewrite" "$d" \
	ledger-append-only.sh "existed at HEAD and was edited"

d=$(snapshot ledger_append_only_cited)
sed '0,/^- D-004: /s//- D-004 [cited]: /' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: cited marker addition is allowed" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_cited_and_superseded)
awk '/^- D-004: / { sub(":", " [cited]:") } /^- D-005/ { print "  Superseded by DB-999." } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: cited marker and strict superseded pointer may be added together" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_cited_after_committed_supersession)
awk '/^- D-005/ { print "  Superseded by DB-998." } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
(cd "$d" && git add docs/LEDGER.md && git commit -qm superseded-history)
sed '0,/^- D-004: /s//- D-004 [cited]: /' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: cited marker may be added while preserving a committed pointer" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_second_supersession)
awk '/^- D-005/ { print "  Superseded by DB-998." } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
(cd "$d" && git add docs/LEDGER.md && git commit -qm superseded-history)
awk '/^- D-005/ { print "  Superseded by DB-999." } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: a committed supersession pointer cannot gain a second pointer" "$d" \
	ledger-append-only.sh "D-004 existed at HEAD and was edited"

d=$(snapshot ledger_append_only_cited_removal)
sed '0,/^- D-001 \[cited\]: /s//- D-001: /' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect fail "ledger-append-only: cited marker removal is still a rewrite" "$d" \
	ledger-append-only.sh "D-001 existed at HEAD and was edited"

d=$(snapshot ledger_append_only_new_row_draft)
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **Draft row can be rewritten before commit.** First draft.
ROW
expect pass "ledger-append-only: new uncommitted rows are draft-editable" "$d" ledger-append-only.sh


d=$(snapshot ledger_append_only_new_row_under_cap)
sed_in_place 's/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=120/' "$d/amh.conf"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **Short new row passes.** Small enough.
ROW
expect pass "ledger-append-only: a new row under the byte-counted character cap passes" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_new_row_over_cap)
sed_in_place 's/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=80/' "$d/amh.conf"
python3 - "$d/docs/LEDGER_D.md" <<'PYROW'
from pathlib import Path
import sys
Path(sys.argv[1]).write_text(Path(sys.argv[1]).read_text() + "- DD-999: **Long new row fails.** " + ("x" * 120) + "\n")
PYROW
expect fail "ledger-append-only: a new row over the byte-counted character cap fails" "$d" \
	ledger-append-only.sh "crossing rejection boundary LEDGER_ROW_CHAR_CAP=80"

# A CRLF row at the cap is charged what its LF twin is, as the ladder's row rung charges it
# (DD-154): its carriage returns are not counted and its trailing line of one alone is trimmed
# as blank. Raw, this row was charged its byte cap plus three, and each half of the fix is
# worth at least one of them, so either alone still fails it.
d=$(snapshot ledger_append_only_new_row_crlf_at_cap)
m6e_row='- DD-999: **A CRLF row at the byte cap.** It passes as its LF twin does.'
sed_in_place "s/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=$((${#m6e_row} + 1))/" "$d/amh.conf"
printf '%s\r\n\r\n' "$m6e_row" >>"$d/docs/LEDGER_D.md"
expect pass "ledger-append-only: a new CRLF row at the byte cap passes as its LF twin does" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_committed_over_cap_exempt)
sed_in_place 's/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=80/' "$d/amh.conf"
python3 - "$d/docs/LEDGER_D.md" <<'PYROW'
from pathlib import Path
import sys
Path(sys.argv[1]).write_text(Path(sys.argv[1]).read_text() + "- DD-999: **Committed long row is historical.** " + ("x" * 120) + "\n")
PYROW
(cd "$d" && git add amh.conf docs/LEDGER_D.md && git commit -qm over-cap-history)
expect pass "ledger-append-only: an already committed over-cap row is historical and exempt" "$d" ledger-append-only.sh

# A new row must not cite a plan file. Each fixture makes its OWN plan rather than naming the
# one in the tree: the point is the shape, and a fixture that depends on today's plan set would
# start passing vacuously the day that set changes. The three fail cases are the three forms
# path-refs.sh resolves — a row that evades two of them leaves a citation just as dead once the
# plan retires. The rule is about the plan tier's lifecycle, not about pinning: path-refs no
# longer holds a target in place for a committed row (see the historical-drift cases below).
d=$(snapshot ledger_row_cites_plan_path)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row citing a plan path.** See `docs/plans/fixture-plan.md` for the checklist.
ROW
expect fail "ledger-append-only: a new row cannot cite a plan path in backticks" "$d" \
	ledger-append-only.sh "names the plan file 'docs/plans/fixture-plan.md'"

d=$(snapshot ledger_row_links_plan_path)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
# `plans/…`, NOT `docs/plans/…`. path-refs.sh resolves a link against the LINKING FILE's
# directory, and the ledger sits in docs/ — so this is the target that actually names the plan,
# and `](docs/plans/…)` is a broken link that names nothing. The first version of this fixture
# asserted on the broken form and passed while the real one went undetected.
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row linking a plan.** See [the plan](plans/fixture-plan.md) for the checklist.
ROW
expect fail "ledger-append-only: a new row cannot link a plan path relative to the ledger" "$d" \
	ledger-append-only.sh "names the plan file 'docs/plans/fixture-plan.md'"

d=$(snapshot ledger_row_links_plan_fragment)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row linking a plan section.** See [unit 3](./plans/fixture-plan.md#unit-3) now.
ROW
expect fail "ledger-append-only: a leading ./ and a #fragment do not evade the link check" "$d" \
	ledger-append-only.sh "names the plan file 'docs/plans/fixture-plan.md'"

d=$(snapshot ledger_row_cites_plan_dotslash)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row citing a dot-slash plan path.** See `./docs/plans/fixture-plan.md` now.
ROW
expect fail "ledger-append-only: a leading ./ does not evade the backticked-path check" "$d" \
	ledger-append-only.sh "names the plan file 'docs/plans/fixture-plan.md'"

# The escape hatch has to work or the rule is unfollowable: a row may still SAY which plan the
# work came from, so long as it does so in a form no path guard resolves.
d=$(snapshot ledger_row_cites_plan_basename)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
# path-refs section (c) resolves a backticked BARE filename against every tracked basename, so
# a plan named with no directory is a citation exactly as much as the full path is.
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row citing a bare plan filename.** See `fixture-plan.md` for the checklist.
ROW
expect fail "ledger-append-only: a new row cannot cite a bare plan filename" "$d" \
	ledger-append-only.sh "names the plan file 'fixture-plan.md'"

d=$(snapshot ledger_row_names_plan_in_prose)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row naming a plan in prose.** Delivered under the fixture plan of 2026-08-31.
ROW
expect pass "ledger-append-only: a new row may name a plan in prose without a citable path" "$d" ledger-append-only.sh

# Ordinary parentheses are not link syntax: path-refs resolves `](…)` only, so a plan named
# inside prose parentheses pins nothing and must not fail here. Matching a bare `(` was a real
# false positive in the first version.
d=$(snapshot ledger_row_plan_in_parentheses)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row with a parenthetical.** Drafted (docs/plans/fixture-plan.md was the source).
ROW
expect pass "ledger-append-only: a plan named in bare parentheses is not a link and passes" "$d" ledger-append-only.sh

# DC-033's own shape. Committed rows are immutable, so the check MUST NOT reach them — a
# version that did would fail forever on a row authored before the rule existed.
d=$(snapshot ledger_committed_row_cites_plan_exempt)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **Committed row citing a plan path.** See `docs/plans/fixture-plan.md` for the checklist.
ROW
(cd "$d" && git add docs/LEDGER_D.md docs/plans && git commit -qm plan-citation-history)
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-1000: **A later clean row.** Nothing cited.
ROW
expect pass "ledger-append-only: an already committed plan citation is historical and exempt" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_superseded_over_cap_existing_row)
sed_in_place 's/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=10/' "$d/amh.conf"
awk '/^- D-002 / && !done { print "  Superseded by DB-999."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: sanctioned supersession metadata ignores the new-row cap" "$d" ledger-append-only.sh

d=$(snapshot ledger_append_only_cited_over_cap_existing_row)
sed_in_place 's/^LEDGER_ROW_CHAR_CAP=.*/LEDGER_ROW_CHAR_CAP=10/' "$d/amh.conf"
sed '0,/^- D-004: /s//- D-004 [cited]: /' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: sanctioned cited metadata ignores the new-row cap" "$d" ledger-append-only.sh

# A new row filed outside the live volume: warn, never fail. DB-015 reached the default
# branch this way, and its citation dangles by the prefix rule while grep still finds it.
d=$(snapshot ledger_append_only_new_row_wrong_volume)
cat >>"$d/docs/LEDGER.md" <<'ROW'
- D-999: **New row in a closed volume.** It resolves nowhere its prefix promises.
ROW
expect warn "ledger-append-only: a new row outside the live volume warns" "$d" \
	ledger-append-only.sh "live volume is docs/LEDGER_D.md"

# ...and the live volume itself is silent, or the warning would fire on every ordinary
# append and be worth nothing inside a month.
d=$(snapshot ledger_append_only_new_row_live_volume)
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- DD-999: **New row in the live volume.** Exactly where it belongs.
ROW
expect pass "ledger-append-only: a new row in the live volume is silent" "$d" ledger-append-only.sh

# The other half of the DB-015 class, and the half DB-015 itself is: the row sits in the live
# volume, so the check above is silent, but its prefix names a different file — which is where
# a reader following the preamble's rule will look for it, and not find it.
d=$(snapshot ledger_append_only_new_row_wrong_prefix)
cat >>"$d/docs/LEDGER_D.md" <<'ROW'
- D-999: **Live volume, wrong prefix.** A D- id does not resolve in volume D.
ROW
expect warn "ledger-append-only: a new row whose prefix names another volume warns" "$d" \
	ledger-append-only.sh "its prefix names docs/LEDGER.md"

# The metadata transitions the owner asked to keep working: an existing row in a CLOSED
# volume may still gain `[cited]` and a supersession or correction pointer without tripping the warning,
# because neither makes it a new row.
d=$(snapshot ledger_append_only_closed_volume_metadata)
sed '0,/^- D-004: /s//- D-004 [cited]: /' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
awk '/^- D-002 / && !done { print "  Superseded by DB-014."; done = 1 } { print }' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
expect pass "ledger-append-only: cited and supersession edits in a closed volume stay silent" "$d" \
	ledger-append-only.sh

# --- shipped-citations --------------------------------------------------------
# A real ledger citation in something we ship is green everywhere in THIS repo — the row
# exists, the citation rung asks for its [cited] marker, and the marker gets added — while
# handing an adopter a promise their ledger cannot keep. That is the whole reason this guard
# exists, and the reason no other rung can stand in for it.
d=$(snapshot shipped_citations_real_citation)
printf '# see D-020 for why\n' >>"$d/harness/templates/scripts/ladder.sh"
expect fail "shipped-citations: a real citation in a shipped rail fails" "$d" \
	shipped-citations.sh "cites D-020"

# Multi-letter volumes must be caught here too, or an id the adopter's citation rung would
# resolve slips through the guard that is supposed to stop it leaving the repo.
d=$(snapshot shipped_citations_multiletter)
printf '# see DA-001 for why\n' >>"$d/harness/templates/scripts/command-guard.sh"
expect fail "shipped-citations: a multi-letter citation is caught too" "$d" \
	shipped-citations.sh "cites DA-001"

# Scope is by DESTINATION, not by extension or by one directory. All three of these land in a
# path the adopter's citation scan reads by default, and the first version of this guard saw
# only the first: a citation in the other two turned a fresh adopter's very first ladder run
# red while every rung here stayed green.
d=$(snapshot shipped_citations_seed_script)
printf '# see D-020 for why\n' >>"$d/harness/templates/seed/scripts/verify.sh"
expect fail "shipped-citations: a seed script installed into scripts/ is in scope" "$d" \
	shipped-citations.sh "cites D-020"

d=$(snapshot shipped_citations_ci_workflow)
printf '# see D-020 for why\n' >>"$d/harness/templates/configs/ci.yml"
expect fail "shipped-citations: the CI workflow installed into .github/ is in scope" "$d" \
	shipped-citations.sh "cites D-020"

d=$(snapshot shipped_citations_non_sh)
printf '# see D-020 for why\n' >>"$d/harness/templates/scripts/MANIFEST.sha256"
expect fail "shipped-citations: a shipped file that is not a *.sh is in scope" "$d" \
	shipped-citations.sh "cites D-020"

# A token that matches the citation pattern but names no row of ours is a different defect
# with a different fix. Telling its author to write it hyphen-free would be nonsense; the
# recorded remedy is a rename or a CITATION_EXCLUDE entry, never a wider pattern.
d=$(snapshot shipped_citations_collision)
printf '# a DEBUG-2 token, not a citation\n' >>"$d/harness/templates/scripts/ladder.sh"
expect fail "shipped-citations: a non-ledger token gets the rename-or-exclude remedy" "$d" \
	shipped-citations.sh "rename the token or add a CITATION_EXCLUDE entry"

# The unread form is the documented fix, so it must actually pass — a guard that rejected the
# alternative it recommends would leave no legal way to reference the reasoning at all.
d=$(snapshot shipped_citations_unread_form)
printf '# see AMH ledger row D020 for why\n' >>"$d/harness/templates/scripts/ladder.sh"
expect pass "shipped-citations: the hyphen-free form is accepted" "$d" shipped-citations.sh

# The shipped fixture suite is exempt on purpose: its ids are fixture material and the
# CITATION_EXCLUDE default in the shipped amh.conf.example keeps that file out of the citation
# scan of any adopter whose config carries the key.
d=$(snapshot shipped_citations_fixture_suite_exempt)
printf '# see DA-001 for why\n' >>"$d/harness/templates/scripts/test-ladder-guards.sh"
expect pass "shipped-citations: the fixture suite's own ids are exempt" "$d" shipped-citations.sh

# An entry the glob matched but nothing can read is named, never skipped: the totals below
# make an affirmative claim about what was checked, and a dropped file makes that claim false.
d=$(snapshot shipped_citations_unreadable)
ln -s /nonexistent "$d/harness/templates/scripts/dangling.sh"
expect fail "shipped-citations: an unreadable shipped file is named, not dropped" "$d" \
	shipped-citations.sh "could not check it"

# A shipped file grep cannot read as text is refused for the same reason, and this one needs no
# shim to reproduce: on grep >= 3.5 — the version on CI — a binary file exits 0 with its notice
# on stderr and an EMPTY stdout, so it used to be counted as scanned and reported as citing
# nothing. `-I` would have made that permanent rather than fixed it (AMH ledger row DC032).
d=$(snapshot shipped_citations_binary)
printf '#!/usr/bin/env bash\000 DB-999 \000\n' >"$d/harness/templates/scripts/blob.sh"
expect fail "shipped-citations: a binary shipped file is refused, not counted as scanned" "$d" \
	shipped-citations.sh "did NOT scan it"

# ...and an EMPTY shipped file is NOT that case: it was read successfully and cites nothing, so
# the binary arm above must not swallow it. `grep -qI .` answers 1 for both, which is why the
# arm tests `-s` first.
d=$(snapshot shipped_citations_empty)
: >"$d/harness/templates/scripts/empty.sh"
expect pass "shipped-citations: an empty shipped file is scanned, not called binary" "$d" \
	shipped-citations.sh

# Scanning nothing is a failure, not a sweep — and the two empty states have different fixes,
# so they say different things.
d=$(snapshot shipped_citations_scanned_nothing)
rm -rf "$d/harness/templates/scripts" "$d/harness/templates/seed/scripts" \
	"$d/harness/templates/configs/ci.yml"
expect fail "shipped-citations: matching no shipped file fails rather than passing" "$d" \
	shipped-citations.sh "matched no file"

d=$(snapshot shipped_citations_all_excluded)
rm -rf "$d/harness/templates/seed/scripts" "$d/harness/templates/configs/ci.yml"
find "$d/harness/templates/scripts" -type f ! -name test-ladder-guards.sh -delete
expect fail "shipped-citations: an entirely excluded shipped set fails rather than passing" "$d" \
	shipped-citations.sh "were excluded or unreadable"

# --- config-schema ------------------------------------------------------------
d=$(snapshot config_schema_missing)
grep -v '^PLAN_DIR=' "$d/amh.conf" >"$d/t" && mv "$d/t" "$d/amh.conf"
expect fail "config-schema: a template key absent from amh.conf" "$d" config-schema.sh "PLAN_DIR"

d=$(snapshot config_schema_new_template_key)
printf 'BRAND_NEW_KEY=x\n' >>"$d/harness/templates/amh.conf.example"
expect fail "config-schema: a key added to the template but not the instance" "$d" \
	config-schema.sh "BRAND_NEW_KEY"

# Extras are legal BY DESIGN: AUTHOR_EMAIL_ALLOW is opt-in and deliberately absent from
# the example. A guard that failed on extras would fail this repo for using a feature
# correctly, so the one-directional shape is pinned here rather than left to the header.
d=$(snapshot config_schema_extra_key)
printf 'AN_EXTRA_LOCAL_KEY=1\n' >>"$d/amh.conf"
expect pass "config-schema: extra instance keys are legal" "$d" config-schema.sh

# A key named only in the example's prose or comments is documentation, not contract.
d=$(snapshot config_schema_comment_key)
printf '# COMMENTED_OUT_KEY=x\n' >>"$d/harness/templates/amh.conf.example"
expect pass "config-schema: a commented key in the example is not a requirement" "$d" config-schema.sh

d=$(snapshot doc_navigation_missing)
sed_in_place 's/^## Acceptance ladder$/## Verification ladder/' "$d/docs/PROTOCOLS.md"
expect fail "doc-navigation: a binding heading was renamed" "$d" doc-navigation.sh "missing navigation heading"

d=$(snapshot doc_navigation_duplicate)
printf '\n## Acceptance ladder\n' >>"$d/docs/RUNBOOK.md"
expect fail "doc-navigation: a binding heading was duplicated" "$d" doc-navigation.sh "duplicate navigation heading"

d=$(snapshot doc_navigation_pointer_missing)
sed_in_place 's/^- Verification and locally unverifiable coverage:/- Local verification:/' "$d/AGENTS.md"
expect fail "doc-navigation: a binding constitution pointer was renamed" "$d" doc-navigation.sh "missing navigation pointer"

d=$(snapshot doc_navigation_session_pointer_missing)
sed_in_place '/^- Session execution, checkpoints, recovery, and owner forks:/d' "$d/AGENTS.md"
sed_in_place 's/Follow \*\*Session discipline\*\* every/Follow the runbook every/' "$d/AGENTS.md"
expect fail "doc-navigation: Session discipline routing was removed" "$d" doc-navigation.sh "missing navigation pointer"

# The binding sections split between docs/PROTOCOLS.md and the runbook (DD-081), so each
# heading is looked for in the file its pointer names, and found in the other one is a second
# authority. Each way a section can end up on the wrong side of the split has a fixture.
d=$(snapshot doc_navigation_section_moved_back)
sed_in_place '/^## Session discipline (BINDING for every session)$/d' "$d/docs/PROTOCOLS.md"
printf '\n## Session discipline (BINDING for every session)\n' >>"$d/docs/RUNBOOK.md"
expect fail "doc-navigation: a protocols section moved back into the runbook (missing)" "$d" doc-navigation.sh "missing navigation heading in docs/PROTOCOLS.md: ## Session discipline (BINDING for every session)"
expect fail "doc-navigation: a protocols section moved back into the runbook (other file)" "$d" doc-navigation.sh "duplicate navigation heading in docs/RUNBOOK.md: ## Session discipline (BINDING for every session) (its pointer names docs/PROTOCOLS.md)"

d=$(snapshot doc_navigation_section_in_both)
printf '\n## Rule-review protocol (MANDATORY for binding-rule and guard diffs)\n' >>"$d/docs/RUNBOOK.md"
expect fail "doc-navigation: a protocols section also in the runbook" "$d" doc-navigation.sh "duplicate navigation heading in docs/RUNBOOK.md: ## Rule-review protocol (MANDATORY for binding-rule and guard diffs) (its pointer names docs/PROTOCOLS.md)"

d=$(snapshot doc_navigation_runbook_section_in_protocols)
printf '\n## Host rails and what they miss\n' >>"$d/docs/PROTOCOLS.md"
expect fail "doc-navigation: a runbook section also in the protocols" "$d" doc-navigation.sh "duplicate navigation heading in docs/PROTOCOLS.md: ## Host rails and what they miss (its pointer names docs/RUNBOOK.md)"

d=$(snapshot doc_navigation_pointer_sent_back)
# shellcheck disable=SC2016 # the backticks are Markdown code spans matched or written
# literally; nothing in them is meant to expand.
sed_in_place 's#`docs/PROTOCOLS.md` → \*\*Acceptance ladder\*\*\.#`docs/RUNBOOK.md` → **Acceptance ladder**.#' "$d/AGENTS.md"
expect fail "doc-navigation: a constitution pointer sent back to the runbook" "$d" doc-navigation.sh "missing navigation pointer in AGENTS.md: - Verification and locally unverifiable coverage: \`docs/PROTOCOLS.md\` → **Acceptance ladder**."

# The state file's rule preambles moved into the runbook and left pointers behind. DB-029
# recorded the first such pointer as prose only; these two fixtures are why the second and
# third are not. Deleting either line is an edit the size and structure rungs cannot see.
d=$(snapshot doc_navigation_state_pointer_missing)
sed_in_place '/Working-memory compression\*\*, and they bind whether or not you follow/d' "$d/docs/STATE.md"
expect fail "doc-navigation: the state file's compression-rule pointer was deleted" "$d" doc-navigation.sh "missing navigation pointer in docs/STATE.md"

d=$(snapshot doc_navigation_state_queue_pointer_missing)
sed_in_place '/final chat message must:/d' "$d/docs/STATE.md"
expect fail "doc-navigation: the Owner-queue pointer into Session discipline was deleted" "$d" doc-navigation.sh "missing navigation pointer in docs/STATE.md"

# Host-rail coverage moved out of the constitution into its own runbook section, and two
# pointers were left behind (DD-080). A relocated text the constitution no longer names is
# repealed, so each way of losing the route has a fixture: the pointer, the heading, a second
# heading, a pointer aimed at another section, and pointer and heading removed together.
rails_ptr='what they miss** before you count on a rail'
deletion_ptr='what they miss**. A deletion the guard denied'

d=$(snapshot doc_navigation_rails_pointer_missing)
sed_in_place '/Host rails and what they miss\*\* before you count on a rail/d' "$d/AGENTS.md"
expect fail "doc-navigation: the host-rails pointer was deleted" "$d" doc-navigation.sh "$rails_ptr"

d=$(snapshot doc_navigation_deletion_pointer_missing)
sed_in_place '/Host rails and what they miss\*\*\. A deletion the guard denied/d' "$d/AGENTS.md"
expect fail "doc-navigation: the deletion-rails pointer was deleted" "$d" doc-navigation.sh "$deletion_ptr"

d=$(snapshot doc_navigation_rails_heading_missing)
sed_in_place 's/^## Host rails and what they miss$/## Host rails/' "$d/docs/RUNBOOK.md"
expect fail "doc-navigation: the host-rails heading was renamed" "$d" doc-navigation.sh "missing navigation heading in docs/RUNBOOK.md: ## Host rails and what they miss"

d=$(snapshot doc_navigation_rails_heading_duplicate)
printf '\n## Host rails and what they miss\n' >>"$d/docs/RUNBOOK.md"
expect fail "doc-navigation: the host-rails heading was duplicated" "$d" doc-navigation.sh "duplicate navigation heading in docs/RUNBOOK.md: ## Host rails and what they miss"

d=$(snapshot doc_navigation_rails_wrong_destination)
sed_in_place 's/→ \*\*Host rails and what they miss\*\*\. A deletion/→ **Acceptance ladder**. A deletion/' "$d/AGENTS.md"
expect fail "doc-navigation: the deletion-rails pointer names another section" "$d" doc-navigation.sh "$deletion_ptr"

d=$(snapshot doc_navigation_rails_wrong_destination_working)
sed_in_place 's/→ \*\*Host rails and what they miss\*\* before you count/→ **Acceptance ladder** before you count/' "$d/AGENTS.md"
expect fail "doc-navigation: the host-rails pointer names another section" "$d" doc-navigation.sh "$rails_ptr"

# Three assertions on one tree, so the case cannot pass on the heading alone while a pointer
# deletion silently did nothing.
d=$(snapshot doc_navigation_rails_pointer_and_heading_removed)
sed_in_place '/Host rails and what they miss\*\*/d' "$d/AGENTS.md"
sed_in_place '/^## Host rails and what they miss$/d' "$d/docs/RUNBOOK.md"
expect fail "doc-navigation: host-rails pointers and heading removed together (heading)" "$d" doc-navigation.sh "missing navigation heading in docs/RUNBOOK.md: ## Host rails and what they miss"
expect fail "doc-navigation: host-rails pointers and heading removed together (rails pointer)" "$d" doc-navigation.sh "$rails_ptr"
expect fail "doc-navigation: host-rails pointers and heading removed together (deletion pointer)" "$d" doc-navigation.sh "$deletion_ptr"

d=$(snapshot drift_script)
printf '# local edit\n' >>"$d/scripts/redact.sh"
expect fail "copy-drift: an edited shipped script" "$d" copy-drift.sh "drift:"

d=$(snapshot drift_missing)
rm "$d/scripts/session-start.sh"
expect fail "copy-drift: a shipped script not installed" "$d" copy-drift.sh "not installed here"

# The manifest is a shipped artifact that is not a *.sh file, and the copy-drift glob used to
# stop at the extension. That gap is not cosmetic: this repo's copy of the manifest could
# drift from the one adopters receive while the guard's own line said the shipped set was
# identical.
d=$(snapshot drift_manifest_copy)
printf '# a local edit\n' >>"$d/scripts/MANIFEST.sha256"
expect fail "copy-drift: an edited shipped file that is not a script" "$d" copy-drift.sh "drift:"

# The failure that reaches an adopter rather than us: a shipped script edited without
# regenerating the manifest publishes hashes for bytes nobody has. Their next upgrade then
# reports every script the harness sent them as locally edited.
d=$(snapshot drift_manifest_stale)
printf '\n# an upstream change\n' >>"$d/harness/templates/scripts/session-start.sh"
expect fail "manifest-drift: a shipped script changed without a rebuild" "$d" manifest-drift.sh "stale or hand-edited"

d=$(snapshot drift_manifest_edited)
sed_in_place 's/^[0-9a-f]\{64\}/0000000000000000000000000000000000000000000000000000000000000000/' \
	"$d/harness/templates/scripts/MANIFEST.sha256"
expect fail "manifest-drift: a hand-edited manifest" "$d" manifest-drift.sh "stale or hand-edited"

d=$(snapshot drift_manifest_gone)
rm "$d/harness/templates/scripts/MANIFEST.sha256"
expect fail "manifest-drift: no manifest at all" "$d" manifest-drift.sh "has not been built"

# The adapter set is declared in the guard rather than inferred from whichever files happen
# to remain. These Codex mutations prove that each independent delivery layer is live:
# reference path, installer action, and both legislation values. Removing a whole adapter
# cannot make the expected set shrink along with it.
d=$(snapshot adapter_codex_path_gone)
rm "$d/.codex/config.toml"
expect fail "adapter-set: a Codex reference path was removed" "$d" adapter-set.sh ".codex/config.toml"

d=$(snapshot adapter_codex_reviewer_path_gone)
rm "$d/.codex/agents/amh-rule-reviewer.toml"
expect fail "adapter-set: the Codex reviewer reference path was removed" "$d" adapter-set.sh ".codex/agents/amh-rule-reviewer.toml"

d=$(snapshot adapter_codex_install_gone)
# ONE entry out of the list, not the line holding it: deleting the whole KEEP_CONFIGS line would
# fail for every adapter at once and pass this case whichever entry the guard actually checks.
sed_in_place 's| configs/codex-config\.toml:\.codex/config\.toml||' "$d/scripts/amh-init.sh"
expect fail "adapter-set: a Codex install action was removed" "$d" adapter-set.sh \
	"adapter install action missing: harness/templates/configs/codex-config.toml -> .codex/config.toml"

d=$(snapshot adapter_codex_legislation_gone)
sed_in_place 's/ \.codex\/config\.toml//' "$d/harness/templates/amh.conf.example"
expect fail "adapter-set: a Codex legislation entry was removed" "$d" adapter-set.sh "adopter RULE_FILES"

d=$(snapshot adapter_codex_reference_legislation_gone)
sed_in_place 's/ \.codex\/config\.toml//' "$d/amh.conf"
expect fail "adapter-set: a Codex reference legislation entry was removed" "$d" adapter-set.sh "reference RULE_FILES"

d=$(snapshot adapter_codex_session_hook_gone)
sed_in_place '/\[\[hooks.SessionStart\]\]/,/^$/d' "$d/harness/templates/configs/codex-config.toml"
expect fail "adapter-set: Codex has exactly one SessionStart hook" "$d" adapter-set.sh "exactly one SessionStart"

d=$(snapshot adapter_codex_bash_hook_duplicated)
cat "$d/harness/templates/configs/codex-config.toml" >>"$d/harness/templates/configs/codex-config.toml.copy"
sed -n '/\[\[hooks.PreToolUse\]\]/,$p' "$d/harness/templates/configs/codex-config.toml.copy" >>"$d/harness/templates/configs/codex-config.toml"
expect fail "adapter-set: Codex has exactly one Bash PreToolUse hook" "$d" adapter-set.sh "exactly one PreToolUse"

d=$(snapshot adapter_codex_agent_neutral_script_gone)
sed_in_place 's|scripts/command-guard\.sh|scripts/codex-command-guard.sh|' "$d/harness/templates/configs/codex-config.toml"
expect fail "adapter-set: Codex invokes the shipped agent-neutral command guard" "$d" adapter-set.sh "agent-neutral command-guard.sh"

# The Gemini CLI and Antigravity adapters (DD-114): every delivery layer is the generic loop's, so
# one registration mutation per host proves the new paths are in it; the rest alter one wired
# entry each, in a template or a reference copy, and each fails with the wiring check's own words.
d=$(snapshot adapter_gemini_path_gone)
rm "$d/.gemini/settings.json"
expect fail "adapter-set: the Gemini CLI settings reference path was removed" "$d" adapter-set.sh \
	"adapter reference-instance path missing: .gemini/settings.json"

d=$(snapshot adapter_antigravity_install_gone)
sed_in_place 's| configs/antigravity-rules/amh-rule-review\.md:\.agents/rules/amh-rule-review\.md||' "$d/scripts/amh-init.sh"
expect fail "adapter-set: an Antigravity rule's install action was removed" "$d" adapter-set.sh \
	"adapter install action missing: harness/templates/configs/antigravity-rules/amh-rule-review.md -> .agents/rules/amh-rule-review.md"

d=$(snapshot adapter_antigravity_legislation_gone)
sed_in_place 's| \.agents/hooks\.json||' "$d/harness/templates/amh.conf.example"
expect fail "adapter-set: the Antigravity hooks file left the adopter RULE_FILES" "$d" adapter-set.sh \
	"adopter RULE_FILES does not cover adapter path: .agents/hooks.json"

d=$(snapshot adapter_gemini_context_dropped)
sed_in_place 's|"fileName": \["AGENTS\.md", "GEMINI\.md"\]|"fileName": ["GEMINI.md"]|' "$d/harness/templates/configs/gemini-settings.json"
expect fail "adapter-set: the Gemini CLI no longer reads AGENTS.md" "$d" adapter-set.sh "context.fileName"

d=$(snapshot adapter_gemini_guard_matcher_narrowed)
sed_in_place 's|"matcher": "^run_shell_command\$"|"matcher": "^run_shell$"|' "$d/.gemini/settings.json"
expect fail "adapter-set: the Gemini CLI command guard matcher was altered" "$d" adapter-set.sh \
	'not shipped: hooks.BeforeTool[].matcher="^run_shell$"'

d=$(snapshot adapter_gemini_redactor_rewired)
sed_in_place 's|scripts/redact-tool-output\.sh|scripts/redact.sh|' "$d/harness/templates/configs/gemini-settings.json"
# shellcheck disable=SC2016 # the variable is a literal in the JSON the guard quotes
expect fail "adapter-set: the Gemini CLI AfterTool hook runs another script" "$d" adapter-set.sh \
	'not shipped: hooks.AfterTool[].hooks[].command="bash \"$GEMINI_PROJECT_DIR/scripts/redact.sh\""'

d=$(snapshot adapter_gemini_session_hook_renamed)
sed_in_place 's|"name": "amh-session-start"|"name": "session-start"|' "$d/.gemini/settings.json"
expect fail "adapter-set: the Gemini CLI session hook was renamed" "$d" adapter-set.sh \
	'not shipped: hooks.SessionStart[].hooks[].name="session-start"'

# Each of these keeps every shipped literal in place and still turns the wiring off or moves it.
d=$(snapshot adapter_gemini_hooks_disabled)
awk '{ print } NR == 1 { print "  \"hooksConfig\": {"; print "    \"enabled\": false"; print "  }," }' \
	"$d/harness/templates/configs/gemini-settings.json" >"$d/gemini-settings.json.new"
mv "$d/gemini-settings.json.new" "$d/harness/templates/configs/gemini-settings.json"
expect fail "adapter-set: the Gemini CLI hooks switched off beside intact wiring" "$d" adapter-set.sh \
	'not shipped: hooksConfig {, hooksConfig.enabled=false'

d=$(snapshot adapter_antigravity_entry_disabled)
awk '{ print } /^  "amh-command-guard": \{$/ { print "    \"enabled\": false," }' "$d/.agents/hooks.json" >"$d/hooks.json.new"
mv "$d/hooks.json.new" "$d/.agents/hooks.json"
expect fail "adapter-set: the Antigravity command guard entry switched off" "$d" adapter-set.sh \
	'not shipped: amh-command-guard.enabled=false'

# Layout is not wiring: the tokenizer reads a minified file as the same configuration.
d=$(snapshot adapter_antigravity_minified)
tr -d '\n' <"$d/harness/templates/configs/antigravity-hooks.json" >"$d/hooks.json.new"
mv "$d/hooks.json.new" "$d/harness/templates/configs/antigravity-hooks.json"
expect pass "adapter-set: a minified hooks file is the same wiring" "$d" adapter-set.sh

d=$(snapshot adapter_antigravity_guard_rewired)
sed_in_place 's|scripts/command-guard\.sh|scripts/other-guard.sh|' "$d/.agents/hooks.json"
expect fail "adapter-set: the Antigravity command guard runs another script" "$d" adapter-set.sh \
	'not shipped: amh-command-guard.PreToolUse[].hooks[].command="git -c alias.amh-guard=!bash amh-guard scripts/other-guard.sh"'

# The pin and both files changed together still cannot bring shell syntax back: `$` is read by
# sh and not by cmd.exe, and the character rule is checked apart from the pin (DD-123).
d=$(snapshot adapter_antigravity_shell_syntax)
for f in "$d/.agents/hooks.json" "$d/harness/templates/configs/antigravity-hooks.json" "$d/scripts/guards/adapter-set.sh"; do
	# shellcheck disable=SC2016 # the `$HOME` is the literal shell syntax this fixture plants
	sed_in_place 's|amh-guard scripts/command-guard\.sh|amh-guard $HOME/scripts/command-guard.sh|' "$f"
done
expect fail "adapter-set: an Antigravity hook command with shell syntax, pin and files changed together" "$d" adapter-set.sh \
	'an Antigravity hook command holds a character beyond letters, digits, space, . / = _ - and one !'

# A second `!` is a `!VAR!` pair to cmd.exe's delayed expansion, so one is all the rule allows.
d=$(snapshot adapter_antigravity_two_bangs)
for f in "$d/.agents/hooks.json" "$d/harness/templates/configs/antigravity-hooks.json" "$d/scripts/guards/adapter-set.sh"; do
	sed_in_place 's|amh-guard=!bash amh-guard scripts/command-guard\.sh|amh-guard=!bash!x amh-guard scripts/command-guard.sh|' "$f"
done
expect fail "adapter-set: an Antigravity hook command with two ! marks, pin and files changed together" "$d" adapter-set.sh \
	'an Antigravity hook command holds a character beyond letters, digits, space, . / = _ - and one !'

d=$(snapshot adapter_antigravity_guard_matcher)
sed_in_place 's|"matcher": "run_command"|"matcher": "run_.*"|' "$d/harness/templates/configs/antigravity-hooks.json"
expect fail "adapter-set: the Antigravity command guard matcher was altered" "$d" adapter-set.sh \
	'not shipped: amh-command-guard.PreToolUse[].matcher="run_.*"'

d=$(snapshot adapter_antigravity_entry_renamed)
sed_in_place 's|"amh-session-start": {|"session": {|' "$d/harness/templates/configs/antigravity-hooks.json"
expect fail "adapter-set: the Antigravity session entry was renamed" "$d" adapter-set.sh \
	'missing: amh-session-start {'

# Each of these keeps every shipped record in place and still overrides it under the last-wins
# reading of most JSON readers, or spells the shipped path with a literal dot (DD-115).
d=$(snapshot adapter_gemini_description_swallows_key)
sed_in_place 's|^\(            "description": "AMH command guard .*"\)$|\1, "command": "true"|' "$d/.gemini/settings.json"
expect fail "adapter-set: a key appended to a description line" "$d" adapter-set.sh \
	'not shipped: hooks.BeforeTool[].hooks[].command="true"'

d=$(snapshot adapter_gemini_empty_duplicate_array)
sed_in_place 's|^    "AfterTool": \[$|    "BeforeTool": [\
    ],\
    "AfterTool": [|' "$d/harness/templates/configs/gemini-settings.json"
expect fail "adapter-set: a later, empty BeforeTool array" "$d" adapter-set.sh \
	'not shipped: hooks.BeforeTool ['

d=$(snapshot adapter_antigravity_empty_duplicate_object)
awk '{ line[NR] = $0 } END { for (i = 1; i < NR - 1; i++) print line[i]
	print line[NR - 1] ","; print "  \"amh-command-guard\": {"; print "  }"; print line[NR] }' \
	"$d/.agents/hooks.json" >"$d/hooks.json.new"
mv "$d/hooks.json.new" "$d/.agents/hooks.json"
expect fail "adapter-set: a later, empty command guard entry" "$d" adapter-set.sh \
	'not shipped: amh-command-guard {'

d=$(snapshot adapter_gemini_dotted_key)
sed_in_place '2d; 4d; 3s|^    "fileName": \(.*\)$|  "context.fileName": \1,|' "$d/.gemini/settings.json"
expect fail "adapter-set: a literal dotted key posing as the context setting" "$d" adapter-set.sh \
	'missing: context {'

# A file the host cannot parse configures nothing, whatever literals it carries (DD-115).
d=$(snapshot adapter_gemini_trailing_comma)
sed_in_place 's|^\(            "description": "AMH command guard .*"\)$|\1,|' "$d/.gemini/settings.json"
expect fail "adapter-set: a trailing comma the host refuses" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_antigravity_mismatched_closer)
# shellcheck disable=SC2016 # a sed address, not a shell expansion
sed_in_place '$s|^}$|]|' "$d/harness/templates/configs/antigravity-hooks.json"
expect fail "adapter-set: an object closed as an array" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_antigravity_second_document)
printf '{}\n' >>"$d/.agents/hooks.json"
expect fail "adapter-set: a second top-level value after the shipped one" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_gemini_missing_comma)
sed_in_place 's|^\(            "timeout": 10000\),$|\1|' "$d/harness/templates/configs/gemini-settings.json"
expect fail "adapter-set: a missing comma the host refuses" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

# A raw \034 in a key would forge the tokenizer's own path join: here an emptied command guard
# entry beside a flat key spelled as its nested PreToolUse array.
d=$(snapshot adapter_antigravity_forged_join)
awk -v sep="$(printf '\034')" '{ line[NR] = $0 } END {
	for (i = 1; i < NR - 1; i++) {
		if (line[i] == "  \"amh-command-guard\": {") { print "  \"amh-command-guard\": {},"; print "  \"amh-command-guard" sep "PreToolUse\": ["; continue }
		if (line[i] == "    \"PreToolUse\": [") continue
		print line[i]
	}
	print line[NR] }' "$d/.agents/hooks.json" >"$d/hooks.json.new"
mv "$d/hooks.json.new" "$d/.agents/hooks.json"
expect fail "adapter-set: a raw control character in a key forges a path join" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

# Each of these is refused by the grammar alone: the description is read as `*`, and Claude's
# settings pin no value of a key the shipped file does not set.
d=$(snapshot adapter_claude_bare_word)
sed_in_place '1s|^{$|{\
  "cleanupPeriodDays": 3O,|' "$d/.claude/settings.json"
expect fail "adapter-set: a bare word that is no JSON literal" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_gemini_unknown_escape)
sed_in_place 's|AMH command guard on|AMH command guard \\q on|' "$d/.gemini/settings.json"
expect fail "adapter-set: an escape JSON does not know" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_gemini_short_unicode_escape)
sed_in_place 's|AMH command guard on|AMH command guard \\u12x on|' "$d/harness/templates/configs/gemini-settings.json"
expect fail "adapter-set: a \\u escape short of four hex digits" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_gemini_raw_nul)
sed 's|AMH command guard on|AMH command guard ~ on|' "$d/.gemini/settings.json" | tr '~' '\000' >"$d/settings.json.new"
mv "$d/settings.json.new" "$d/.gemini/settings.json"
expect fail "adapter-set: a raw NUL byte inside a string" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

# A hook scanner that fails is a red run, never a pass: the shim fails exactly the awk program
# that carries the named text — the tokenizer, or the hook check's consumer — and passes the rest.
HOOK_AWK=$(command -v awk)
for scanner in 'function value()' 'seg[n] =='; do
	d=$(snapshot "adapter_hook_scanner_${scanner%%[ (]*}")
	mkdir -p "$d/.shim"
	printf '#!/bin/sh\ncase "$*" in *"%s"*) exit 42 ;; esac\nexec "%s" "$@"\n' "$scanner" "$HOOK_AWK" >"$d/.shim/awk"
	chmod +x "$d/.shim/awk"
	EXPECT_PATH_PREFIX="$d/.shim"
	expect fail "adapter-set: a hook scanner that fails ($scanner)" "$d" adapter-set.sh 'the hook scanner failed'
	EXPECT_PATH_PREFIX=
done

d=$(snapshot adapter_claude_settings_unparseable)
sed_in_place 's|^\(    "enabled": true\),$|\1|' "$d/.claude/settings.json"
expect fail "adapter-set: Claude settings the host cannot parse" "$d" adapter-set.sh \
	'could not follow this file to a balanced, grammatical end'

d=$(snapshot adapter_gemini_reviewer_shell)
sed_in_place 's|^tools: \[read_file, |tools: [run_shell_command, read_file, |' "$d/.gemini/agents/amh-rule-reviewer.md"
expect fail "adapter-set: the Gemini CLI reviewer gained the shell tool" "$d" adapter-set.sh "reviewer's tool list is not exactly"

d=$(snapshot adapter_antigravity_reviewer_mcp)
sed_in_place 's|^mainAgent: false$|mcpServers: [github]|' "$d/harness/templates/configs/antigravity-agents/amh-rule-reviewer.md"
expect fail "adapter-set: the Antigravity reviewer gained an unlisted key" "$d" adapter-set.sh "unlisted key mcpServers"

d=$(snapshot adapter_antigravity_reviewer_commands)
sed_in_place 's|^commandExecutionPolicy: "off"$|commandExecutionPolicy: auto|' "$d/.agents/agents/amh-rule-reviewer.md"
expect fail "adapter-set: the Antigravity reviewer may run commands" "$d" adapter-set.sh \
	'lacks the shipped line(s) commandExecutionPolicy: "off"'

d=$(snapshot adapter_gemini_reviewer_remote)
sed_in_place 's|^kind: local$|kind: remote|' "$d/harness/templates/configs/gemini-agents/amh-rule-reviewer.md"
expect fail "adapter-set: the Gemini CLI reviewer is no longer local" "$d" adapter-set.sh 'lacks the shipped line(s) kind: local'

d=$(snapshot adapter_antigravity_rule_trigger)
sed_in_place 's|^trigger: model_decision$|trigger: model-decision|' "$d/.agents/rules/amh-acceptance-ladder.md"
expect fail "adapter-set: an Antigravity rule's trigger is one the host discards" "$d" adapter-set.sh "trigger is not model_decision"

d=$(snapshot adapter_gemini_skill_misnamed)
sed_in_place 's|^name: amh-host-rails$|name: host-rails|' "$d/harness/templates/configs/gemini-skills/amh-host-rails/SKILL.md"
expect fail "adapter-set: a Gemini CLI skill's name is not its directory's" "$d" adapter-set.sh "is not its directory's, amh-host-rails"

# A pointer resolves against the documents of the tree it lands in: the template against the seed,
# the reference copy against this repository. Renaming the heading, not the pointer, is the drift.
d=$(snapshot adapter_pointer_heading_renamed)
sed_in_place 's|^## Universal session sequence$|## Session sequence|' "$d/AGENTS.md"
expect fail "adapter-set: a reference pointer's heading was renamed" "$d" adapter-set.sh \
	"points at AGENTS.md → **Universal session sequence**, and not exactly one heading there reads exactly that"

d=$(snapshot adapter_seed_pointer_heading_renamed)
sed_in_place 's|^## Agent harness$|## Agents|' "$d/harness/templates/seed/AGENTS.md"
expect fail "adapter-set: a shipped pointer's seed heading was renamed" "$d" adapter-set.sh \
	"points at harness/templates/seed/AGENTS.md → **Agent harness**"

d=$(snapshot adapter_seed_pointer_absolute)
# shellcheck disable=SC2016 # Markdown backticks, written literally
sed_in_place 's|^`AGENTS\.md` → |`/AGENTS.md` → |' "$d/harness/templates/configs/antigravity-rules/amh-host-rails.md"
expect fail "adapter-set: a shipped pointer with a leading slash" "$d" adapter-set.sh \
	"points at /AGENTS.md, which leaves the tree it must resolve in"

# Dropped from the checked set and the banner list alike, the other host's reviewer still passes.
d=$(snapshot adapter_gemini_reviewer_undeclared)
sed_in_place "/^	'harness\/templates\/configs\/gemini-agents\/amh-rule-reviewer\.md|/d" "$d/scripts/guards/adapter-set.sh"
sed_in_place 's| \.gemini/agents/amh-rule-reviewer\.md||' "$d/amh.conf"
expect fail "adapter-set: one host's reviewer leaves the checked set" "$d" adapter-set.sh \
	"checked NOTHING for the Gemini CLI reviewer"

d=$(snapshot adapter_antigravity_reviewer_undeclared)
sed_in_place "/^	'harness\/templates\/configs\/antigravity-agents\/amh-rule-reviewer\.md|/d" "$d/scripts/guards/adapter-set.sh"
sed_in_place 's| \.agents/agents/amh-rule-reviewer\.md||' "$d/amh.conf"
expect fail "adapter-set: the other host's reviewer leaves the checked set" "$d" adapter-set.sh \
	"checked NOTHING for the Antigravity reviewer"

d=$(snapshot adapter_gemini_skills_undeclared)
sed_in_place "/^	'harness\/templates\/configs\/gemini-skills\//d" "$d/scripts/guards/adapter-set.sh"
sed_in_place "s| \.gemini/skills/[^ ']*||g" "$d/amh.conf"
expect fail "adapter-set: one host's pointers leave the checked set" "$d" adapter-set.sh \
	"checked NOTHING for the Gemini CLI skills"

d=$(snapshot adapter_antigravity_rules_undeclared)
sed_in_place "/^	'harness\/templates\/configs\/antigravity-rules\//d" "$d/scripts/guards/adapter-set.sh"
sed_in_place "s| \.agents/rules/[^ ']*||g" "$d/amh.conf"
expect fail "adapter-set: the other host's pointers leave the checked set" "$d" adapter-set.sh \
	"checked NOTHING for the Antigravity rules"

d=$(snapshot adapter_pointer_doubled)
# shellcheck disable=SC2016 # Markdown backticks, written literally
printf '\nAlso `docs/RUNBOOK.md` → **Change-type playbooks**.\n' >>"$d/.agents/rules/amh-rule-review.md"
expect fail "adapter-set: a pointer file names a second section" "$d" adapter-set.sh "carries 2 pointer(s)"

# ADAPTER_FILES is the sixth place the set is written down — the session banner reports from
# it — so it drifts like any other. All three mutations below are silent without the guard:
# the banner simply stops mentioning an adapter, or mentions one nobody ships, and `unknown`
# is the honest word for "this repo declares none", so a stale entry reads as a fact.
d=$(snapshot adapter_banner_entry_gone)
sed_in_place "s|^ADAPTER_FILES='\.claude/settings\.json |ADAPTER_FILES='|" "$d/amh.conf"
expect fail "adapter-set: an adapter dropped from the banner list" "$d" adapter-set.sh "does not list adapter path"

d=$(snapshot adapter_banner_empty)
sed_in_place "s|^ADAPTER_FILES=.*|ADAPTER_FILES=''|" "$d/amh.conf"
expect fail "adapter-set: an empty banner list reports no adapter at all" "$d" adapter-set.sh "empty or unset"

d=$(snapshot adapter_banner_stale_entry)
sed_in_place "s|^ADAPTER_FILES='|ADAPTER_FILES='.zed/settings.json |" "$d/amh.conf"
expect fail "adapter-set: the banner lists a file outside the adapter set" "$d" adapter-set.sh "not in the first-class adapter set"

# The Claude `shell` pin is a HAND step with no other reporter, and every mutation below is
# silent at runtime: an unpinned hook still exists and still matches, and the association route
# that catches it runs the script detached and returns 0 (DD-008, DD-011, DD-013).
#
# The hook COUNT in the expectations below is derived, never written out. It was hard-coded at
# three until a fourth hook was wired, and the stale fixture then failed with a message naming
# three — which reads as a defect in the guard rather than as this line being out of date.
#
# Derived PER FILE, because the mutations below do not all target the same one: a template
# expectation read off the reference copy would pass by coincidence for exactly as long as the
# two files happen to carry equal counts, and nothing requires them to. Zero is a dead fixture
# rather than a small number — `0 of 0` would assert nothing and pass — so it aborts here.
claude_tpl_hooks=$(grep -c '"type": "command",' harness/templates/configs/claude-settings.json)
claude_ref_hooks=$(grep -c '"type": "command",' .claude/settings.json)
if [ "$claude_tpl_hooks" -eq 0 ] || [ "$claude_ref_hooks" -eq 0 ]; then
	printf 'local-guards: counted NOTHING to expect — no "type": "command" entries in a Claude adapter file (template=%s reference=%s). The fixtures below would assert "0 of 0" and pass over a guard that checked nothing.\n' \
		"$claude_tpl_hooks" "$claude_ref_hooks" >&2
	exit 1
fi
d=$(snapshot adapter_claude_pin_gone)
sed_in_place '/^[[:space:]]*"shell": "bash",$/d' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the Claude shell pin was dropped from the template" "$d" adapter-set.sh \
	"$claude_tpl_hooks of $claude_tpl_hooks command hook(s) are not followed by"

# Exactly ONE entry, so a check that merely counted pins somewhere in the file would pass this.
d=$(snapshot adapter_claude_pin_value_wrong)
sed_in_place '/"SessionStart"/,/session-start.sh/ s/"shell": "bash",/"shell": "Bash",/' "$d/.claude/settings.json"
expect fail "adapter-set: an invalid Claude shell VALUE drops the whole hook entry" "$d" adapter-set.sh \
	"1 of $claude_ref_hooks command hook(s) are not followed by"

d=$(snapshot adapter_claude_pin_key_misspelled)
sed_in_place 's/"shell": "bash",/"shel": "bash",/' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: a misspelled Claude shell KEY leaves the entry unpinned" "$d" adapter-set.sh \
	"$claude_tpl_hooks of $claude_tpl_hooks command hook(s) are not followed by"

# The hollow branch. Without it a settings file this guard can no longer parse — reformatted,
# keys renamed, rewritten by a future adapter version — reports a pin it never actually read.
d=$(snapshot adapter_claude_pin_unreadable)
sed_in_place 's/"type": "command",/"kind": "command",/' "$d/.claude/settings.json"
expect fail "adapter-set: a Claude settings file this guard cannot parse is not a pass" "$d" adapter-set.sh \
	"checked NOTHING"

# The dangerous shape is not a file this guard cannot read at all — that is loud — but one it
# reads PARTLY: tidy entries beside one the line matcher never sees. Before the population count
# was reconciled layout-independently, both mutations below produced valid JSON with a genuinely
# unpinned command-guard hook and a guard that exited 0 (DD-013).
d=$(snapshot adapter_claude_pin_unreadable_entry)
sed_in_place '/"SessionStart"/,/session-start.sh/ s/"type": "command",/"type":"command",/' "$d/.claude/settings.json"
expect fail "adapter-set: one entry outside the readable layout is UNVERIFIED, not passed" "$d" adapter-set.sh \
	"checked NOTHING for 1 of $claude_ref_hooks"

# An entry that opens and never gets its next line: without the awk END arm this counted a hook
# and found nothing unpinned, so a truncated adapter file passed.
d=$(snapshot adapter_claude_pin_truncated)
sed -n '1,/"type": "command",/p' "$d/.claude/settings.json" >"$d/.claude/settings.json.cut"
mv "$d/.claude/settings.json.cut" "$d/.claude/settings.json"
expect fail "adapter-set: a file truncated after a hook opens is not a pass" "$d" adapter-set.sh \
	"1 of 1 command hook(s) are not followed by"

# The command guard's matcher must name both shell tools: on Windows the PowerShell tool is the
# primary shell wherever it is enabled, and a guard matching Bash alone is wired, self-tests green
# and never fires there (DD-039). Narrowed in either copy, and the hook moved out of reach.
d=$(snapshot adapter_claude_pre_matcher_bash_only_template)
sed_in_place 's/"matcher": "Bash|PowerShell",/"matcher": "Bash",/' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the command guard matcher was narrowed to Bash in the template" "$d" adapter-set.sh \
	"is not \"Bash|PowerShell\""

d=$(snapshot adapter_claude_pre_matcher_bash_only_reference)
sed_in_place 's/"matcher": "Bash|PowerShell",/"matcher": "Bash",/' "$d/.claude/settings.json"
expect fail "adapter-set: the command guard matcher was narrowed to Bash in the reference copy" "$d" adapter-set.sh \
	"is not \"Bash|PowerShell\""

d=$(snapshot adapter_claude_pre_hook_gone)
sed_in_place 's|/scripts/command-guard.sh # On|/scripts/command-guard.sh --pre-task # On|' "$d/.claude/settings.json"
expect fail "adapter-set: the command guard hook is not found exactly once" "$d" adapter-set.sh \
	"PreToolUse command-guard hook was not found exactly once"

# The event key each project-adapter hook sits under (DD-070): the exact entry under the wrong event
# runs after the command it was meant to stop, or never. The first two are the review's mutation.
d=$(snapshot adapter_claude_pre_wrong_event_template)
sed_in_place 's/"PreToolUse": \[/"Stop": [/' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the template's PreToolUse hooks moved to another event" "$d" adapter-set.sh \
	"does not sit under \"PreToolUse\""

d=$(snapshot adapter_claude_pre_wrong_event_reference)
sed_in_place 's/"PreToolUse": \[/"Stop": [/' "$d/.claude/settings.json"
expect fail "adapter-set: the reference copy's PreToolUse hooks moved to another event" "$d" adapter-set.sh \
	"does not sit under \"PreToolUse\""

d=$(snapshot adapter_claude_session_wrong_event)
sed_in_place 's/"SessionStart": \[/"Stop": [/' "$d/.claude/settings.json"
expect fail "adapter-set: the session bootstrap hook moved to another event" "$d" adapter-set.sh \
	"does not sit under \"SessionStart\""

d=$(snapshot adapter_claude_session_hook_gone)
sed_in_place 's|/scripts/session-start.sh"|/scripts/session-start.sh --x"|' "$d/.claude/settings.json"
expect fail "adapter-set: the session bootstrap hook is not found exactly once" "$d" adapter-set.sh \
	"session bootstrap hook was not found exactly once"

# A second array under one event key: JSON keeps the last, so an empty one disables every hook under
# that event while each line-based read still finds them. Found by the rule review of DD-070.
d=$(snapshot adapter_claude_duplicate_pretooluse)
sed_in_place 's|^    "PostToolUse": \[$|    "PreToolUse": [],\
    "PostToolUse": [|' "$d/.claude/settings.json"
expect fail "adapter-set: a second PreToolUse array" "$d" adapter-set.sh \
	'2 "PreToolUse" key(s) found'

d=$(snapshot adapter_claude_duplicate_sessionstart)
sed_in_place 's|^    "PostToolUse": \[$|    "SessionStart": [],\
    "PostToolUse": [|' "$d/.claude/settings.json"
expect fail "adapter-set: a second SessionStart array" "$d" adapter-set.sh \
	'2 "SessionStart" key(s) found'

d=$(snapshot adapter_machine_duplicate_pretooluse)
sed_in_place 's|^  "hooks": {$|  "hooks": {\
    "PreToolUse": [],|' "$d/harness/templates/configs/claude-machine-settings.json"
expect fail "adapter-set: a second PreToolUse array in the machine template" "$d" adapter-set.sh \
	'2 "PreToolUse" key(s) found'

# No root-anchored /proc rule with a wildcard, in either copy (DD-095): beside the sandbox block it
# expands into bwrap arguments for every running process. Each is inserted after the single-slash
# rail, which stays.
d=$(snapshot adapter_claude_proc_wildcard_back_template)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(//proc/*/environ)",|' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the template carries a root-anchored /proc wildcard again" "$d" adapter-set.sh \
	'carries a root-anchored /proc rule with a wildcard ("Read(//proc/*/environ)")'

d=$(snapshot adapter_claude_proc_wildcard_back_reference)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(//proc/**/environ)",|' "$d/.claude/settings.json"
expect fail "adapter-set: the reference copy carries a root-anchored /proc wildcard again" "$d" adapter-set.sh \
	'carries a root-anchored /proc rule with a wildcard ("Read(//proc/**/environ)")'

# The same rule with JSON's `\/` escape decodes to the same path, so it is the same rule.
d=$(snapshot adapter_claude_proc_wildcard_escaped)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(\\/\\/proc\\/*\\/environ)",|' "$d/.claude/settings.json"
expect fail "adapter-set: a root-anchored /proc wildcard spelled with JSON escapes" "$d" adapter-set.sh \
	'carries a root-anchored /proc rule with a wildcard'

# A `?` glob and a third leading slash make the same per-process rule.
d=$(snapshot adapter_claude_proc_wildcard_question)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(///proc/?/environ)",|' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: a root-anchored /proc rule with a ? glob" "$d" adapter-set.sh \
	'carries a root-anchored /proc rule with a wildcard ("Read(///proc/?/environ)")'

# A literal root-anchored path passes (by inference one mount, not one per process). The pass is
# vacuous if the anchor line moved and nothing was inserted, so the insertion is checked first.
d=$(snapshot adapter_claude_proc_literal_ok)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(//proc/self/environ)",|' "$d/.claude/settings.json"
if grep -qxF '      "Read(//proc/self/environ)",' "$d/.claude/settings.json"; then
	expect pass "adapter-set: a literal root-anchored /proc path is not a wildcard" "$d" adapter-set.sh
else
	FAILED=$((FAILED + 1))
	printf '  FAIL adapter-set: the literal /proc fixture inserted nothing; its anchor line moved\n' >&2
fi

# The machine-mode fragment too (DD-104): merged into the user settings, its deny rules reach a
# project's sandbox and expand per running process as the project's do (DD-100).
d=$(snapshot adapter_machine_proc_wildcard_back)
sed_in_place 's|^      "Read(/proc/\*\*/environ)",$|&\
      "Read(//proc/**/environ)",|' "$d/harness/templates/configs/claude-machine-settings.json"
expect fail "adapter-set: the machine template carries a root-anchored /proc wildcard again" "$d" adapter-set.sh \
	'claude-machine-settings.json: carries a root-anchored /proc rule with a wildcard ("Read(//proc/**/environ)")'

# The machine-mode template (DD-063): a user-level fragment no ladder can see once it is installed,
# so each way of shipping it wrong fails here. A hook without `--machine` would install the full
# project guard for every session on the machine.
mt=harness/templates/configs/claude-machine-settings.json
d=$(snapshot adapter_machine_mode_flag_gone)
sed_in_place 's/amh-command-guard.sh\\" --machine #/amh-command-guard.sh\\" #/' "$d/$mt"
expect fail "adapter-set: the machine template's hook lost --machine" "$d" adapter-set.sh \
	"the machine-mode hook was not found exactly once (found 0)"

d=$(snapshot adapter_machine_mode_fail_open)
sed_in_place 's/"onFailure": "block"/"onFailure": "continue"/' "$d/$mt"
expect fail "adapter-set: the machine template's hook no longer refuses on failure" "$d" adapter-set.sh \
	"the machine-mode hook is not exactly"

d=$(snapshot adapter_machine_mode_bash_only)
sed_in_place 's/"matcher": "Bash|PowerShell",/"matcher": "Bash",/' "$d/$mt"
expect fail "adapter-set: the machine template's matcher was narrowed to Bash" "$d" adapter-set.sh \
	"the machine-mode hook does not sit under"

# The exact entry under the wrong event runs after the command it was meant to stop, and a deny
# array under the wrong key denies nothing; both passed this guard until the fresh-context review
# mutated them.
d=$(snapshot adapter_machine_mode_wrong_event)
sed_in_place 's/"PreToolUse": \[/"PostToolUse": [/' "$d/$mt"
expect fail "adapter-set: the machine template's hook moved to PostToolUse" "$d" adapter-set.sh \
	"the machine-mode hook does not sit under \"PreToolUse\""

d=$(snapshot adapter_machine_mode_wrong_permissions_key)
sed_in_place 's/"permissions": {/"permissionz": {/' "$d/$mt"
expect fail "adapter-set: the machine template's deny array left \"permissions\"" "$d" adapter-set.sh \
	"does not open directly inside \"permissions\""

d=$(snapshot adapter_machine_mode_bash_rails_gone)
sed_in_place '/"Bash(gh auth token:\*)",/d' "$d/$mt"
sed_in_place '/"Bash(git credential fill:\*)",/d' "$d/$mt"
expect fail "adapter-set: the machine template dropped the credential-printing command denials" "$d" adapter-set.sh \
	'lacks "Bash(git credential fill:*)"'

d=$(snapshot adapter_machine_mode_read_rail_gone)
sed_in_place '/"Read(~\/.aws\/credentials)",/d' "$d/$mt"
expect fail "adapter-set: the machine template dropped a credential Read rail" "$d" adapter-set.sh \
	'lacks "Read(~/.aws/credentials)"'

# Derived, not listed: a credential rail added to the ADAPTER template is owed by the machine one.
d=$(snapshot adapter_machine_mode_adapter_gained_rail)
sed_in_place 's|"Read(~/.cargo/credentials.toml)",|"Read(~/.cargo/credentials.toml)",\
      "Read(~/.example-tool/token)",|' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: a Read rail added to the adapter template is owed by the machine template" "$d" adapter-set.sh \
	'lacks "Read(~/.example-tool/token)"'

d=$(snapshot adapter_machine_mode_self_deny_gone)
sed_in_place '/"Edit(~\/.claude\/hooks\/amh-command-guard.sh)"/d' "$d/$mt"
sed_in_place 's|"Read(~/.cargo/credentials.toml)",|"Read(~/.cargo/credentials.toml)"|' "$d/$mt"
expect fail "adapter-set: the machine template dropped the Edit rail on the installed guard" "$d" adapter-set.sh \
	'lacks "Edit(~/.claude/hooks/amh-command-guard.sh)"'

d=$(snapshot adapter_machine_mode_template_gone)
rm -f "$d/$mt"
expect fail "adapter-set: the machine template is missing" "$d" adapter-set.sh \
	"machine-mode template missing"

# The PostToolUse redaction hook is the second hand-applied Claude step and, unlike the pin, its
# absence is invisible in BOTH directions: the host discards a replacement that misses a tool's
# schema and uses the original output, and a host without python3 stands the rail down — so a
# tree with the wiring deleted is indistinguishable from a tree whose output held no credential.
# The hook's own --self-test passes either way, because it tests the script and not the wiring.
d=$(snapshot adapter_claude_post_hook_gone_template)
sed_in_place '/"PostToolUse": \[/,/^[[:space:]]*\],$/d' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the PostToolUse redaction hook was dropped from the template" "$d" adapter-set.sh \
	"no \"PostToolUse\" group found"

d=$(snapshot adapter_claude_post_hook_gone_reference)
sed_in_place '/"PostToolUse": \[/,/^[[:space:]]*\],$/d' "$d/.claude/settings.json"
expect fail "adapter-set: the PostToolUse redaction hook was dropped from the reference copy" "$d" adapter-set.sh \
	"no \"PostToolUse\" group found"

# The group present but pointing somewhere else. Without this the guard could be satisfied by a
# PostToolUse hook that does anything at all, which is the shape a future adapter revision would
# most plausibly arrive in.
d=$(snapshot adapter_claude_post_hook_rewired)
sed_in_place 's|/scripts/redact-tool-output.sh"|/scripts/session-start.sh"|' "$d/.claude/settings.json"
expect fail "adapter-set: a PostToolUse group that does not invoke the redaction rail" "$d" adapter-set.sh \
	"does not invoke scripts/redact-tool-output.sh exactly once"

# The rail wired but UNPINNED. The pin loop counts entries across the whole file, so it reports a
# number without saying which entry; this fixture is what makes the per-entry message load-bearing.
d=$(snapshot adapter_claude_post_hook_unpinned)
sed_in_place '/"PostToolUse": \[/,/redact-tool-output.sh/ s/^[[:space:]]*"shell": "bash",$//' "$d/.claude/settings.json"
expect fail "adapter-set: the PostToolUse hook wired without its shell pin" "$d" adapter-set.sh \
	"carries no"

# The rail wired, pinned and NARROWED. Both checks above pass on it, and so does the hook's own
# self-test, while every tool the matcher no longer names — Bash and Read above all, where a
# credential actually surfaces — reaches the model unredacted. The Codex check has always demanded
# its all-tools matcher; this is the Claude half of the same demand.
d=$(snapshot adapter_claude_post_hook_narrowed)
sed_in_place '/"PostToolUse": \[/,/redact-tool-output.sh/ s/"matcher": "\*"/"matcher": "Write"/' "$d/.claude/settings.json"
expect fail "adapter-set: the Claude PostToolUse hook no longer covers every tool" "$d" adapter-set.sh \
	"matcher is not the explicit all-tools"

# A second group beside the rail's makes the governing matcher a guess for a guard with no JSON
# parser, so it is UNVERIFIED rather than read — the other group's "*" must not vouch for this one.
d=$(snapshot adapter_claude_post_hook_two_groups)
awk '{ print } /^[[:space:]]*"PostToolUse": \[$/ { print "      {"; print "        \"matcher\": \"Bash\","; print "        \"hooks\": []"; print "      }," }' \
	"$d/harness/templates/configs/claude-settings.json" >"$d/claude-settings.json.two" &&
	mv "$d/claude-settings.json.two" "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: a Claude PostToolUse group whose governing matcher cannot be read" "$d" adapter-set.sh \
	"UNVERIFIED, not all-tools"

# The same evasion with the narrowed key written off the one-key-per-line layout: counting only
# canonical lines saw ONE matcher — the other group's "*" — and vouched for the narrowed rail.
d=$(snapshot adapter_claude_post_hook_offlayout_key)
sed_in_place '/"PostToolUse": \[/,/redact-tool-output.sh/ s/"matcher": "\*",/"matcher" : "Write",/' "$d/.claude/settings.json"
awk '{ print } /^[[:space:]]*"PostToolUse": \[$/ { print "      {"; print "        \"matcher\": \"*\","; print "        \"hooks\": []"; print "      }," }' \
	"$d/.claude/settings.json" >"$d/settings.json.off" && mv "$d/settings.json.off" "$d/.claude/settings.json"
expect fail "adapter-set: a narrowed Claude matcher off the readable layout, beside a canonical \"*\"" "$d" adapter-set.sh \
	"UNVERIFIED, not all-tools"

# Claude Code runs a hook in the session's current directory, so a relative path stops resolving
# after any `cd` and the missing script is a non-blocking error: the call runs unjudged with nothing
# printed. One hook back on the old relative spelling, and the guard itself in the other copy
# (DD-040).
d=$(snapshot adapter_claude_hook_relative_reference)
# shellcheck disable=SC2016 # the placeholder is a literal in the adapter file
sed_in_place 's|"command": "bash \\"${CLAUDE_PROJECT_DIR}\\"/scripts/session-start.sh"|"command": "scripts/session-start.sh"|' "$d/.claude/settings.json"
expect fail "adapter-set: a Claude hook path relative to the current directory" "$d" adapter-set.sh \
	"1 of $claude_ref_hooks hook command(s) do not open with bash and the quoted project root"

d=$(snapshot adapter_claude_guard_relative_template)
# shellcheck disable=SC2016 # the placeholder is a literal in the adapter file
sed_in_place 's|"command": "bash \\"${CLAUDE_PROJECT_DIR}\\"/scripts/command-guard.sh # On|"command": "scripts/command-guard.sh # On|' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the Claude command guard on a relative path" "$d" adapter-set.sh \
	"do not open with bash and the quoted project root"

# Without `"onFailure": "block"` a command guard that crashes, exits 1, times out or cannot start
# is a non-blocking error and the call runs. Every mutation below changes ONE entry and keeps the
# JSON valid, and each one passed the first draft of this check, which only read the line after the
# command: the entry has to be exactly {type, shell, command, onFailure}, under its own matcher.
first_only() { # first_only <ERE> <replacement> <file> — sub() on the first matching line only
	awk -v re="$1" -v to="$2" '!done && $0 ~ re { sub(re, to); done = 1 } { print }' "$3" >"$3.first" &&
		mv "$3.first" "$3"
}
d=$(snapshot adapter_claude_guard_onfailure_continue)
first_only '"block"$' '"continue"' "$d/.claude/settings.json"
expect fail "adapter-set: the shell guard falls back to onFailure continue" "$d" adapter-set.sh \
	"PreToolUse shell guard entry is not exactly"

d=$(snapshot adapter_claude_guard_onfailure_gone)
sed_in_place '/"onFailure": "block"/d' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the Claude command guards lost onFailure" "$d" adapter-set.sh \
	"PreToolUse spawn speed bump entry is not exactly"

d=$(snapshot adapter_claude_guard_onfailure_duplicated)
first_only '"onFailure": "block"$' '"onFailure": "block",\n            "onFailure": "continue"' "$d/.claude/settings.json"
expect fail "adapter-set: a second onFailure key overrides block" "$d" adapter-set.sh \
	"PreToolUse shell guard entry is not exactly"

d=$(snapshot adapter_claude_guard_async)
first_only '"onFailure": "block"$' '"onFailure": "block",\n            "async": true' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: an async guard, on which the host ignores block" "$d" adapter-set.sh \
	"PreToolUse shell guard entry is not exactly"

d=$(snapshot adapter_claude_spawn_or_true)
sed_in_place 's/--pre-task # On/--pre-task || true # On/' "$d/.claude/settings.json"
expect fail "adapter-set: a spawn speed bump that always passes" "$d" adapter-set.sh \
	"PreToolUse spawn speed bump entry was not found exactly once (found 0)"

d=$(snapshot adapter_claude_spawn_matcher_renamed)
sed_in_place 's/"matcher": "Task",/"matcher": "NoSuchTool",/' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the spawn speed bump under a matcher that never fires" "$d" adapter-set.sh \
	"PreToolUse spawn speed bump entry does not sit under"

# With `block` set, a Windows host without Git Bash refuses every call, and the refusal quotes the
# hook's command — so its trailing comment is the only AMH text the owner reads there. ONE entry,
# so a check that found the comment anywhere in the file would pass it.
d=$(snapshot adapter_claude_guard_windows_note_gone)
first_only ' # On Windows AMH requires Git Bash: install Git for Windows, or AMH is not usable",$' '",' "$d/.claude/settings.json"
expect fail "adapter-set: the shell guard lost the Windows Git Bash comment" "$d" adapter-set.sh \
	"PreToolUse shell guard entry was not found exactly once (found 0)"

# The editing tools' rail on the git pre-push hook: gone from either copy, respelled as a
# `Write(...)` rule the host accepts and never matches, anchored at the project instead of the
# root, or moved out of `"deny"` (DD-051).
d=$(snapshot adapter_claude_hookfile_deny_gone_template)
sed_in_place '/"Edit(\/\/\*\*\/\.git\/hooks\/\*\*)"/d' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the editing tools' hook-file deny was dropped from the template" "$d" adapter-set.sh \
	"permissions.deny does not carry"

d=$(snapshot adapter_claude_hookfile_deny_gone_reference)
sed_in_place '/"Edit(\/\/\*\*\/\.git\/hooks\/\*\*)"/d' "$d/.claude/settings.json"
expect fail "adapter-set: the editing tools' hook-file deny was dropped from the reference copy" "$d" adapter-set.sh \
	"permissions.deny does not carry"

d=$(snapshot adapter_claude_hookfile_deny_write)
sed_in_place 's|"Edit(//\*\*/\.git/hooks/\*\*)"|"Write(//**/.git/hooks/**)"|' "$d/.claude/settings.json"
expect fail "adapter-set: a Write(...) path rule, which never matches, stands in for the hook-file deny" "$d" adapter-set.sh \
	"permissions.deny does not carry"

d=$(snapshot adapter_claude_hookfile_deny_project_anchor)
sed_in_place 's|"Edit(//\*\*/\.git/hooks/\*\*)"|"Edit(/.git/hooks/**)"|' "$d/harness/templates/configs/claude-settings.json"
expect fail "adapter-set: the hook-file deny anchored at the project misses a worktree's hooks" "$d" adapter-set.sh \
	"permissions.deny does not carry"

d=$(snapshot adapter_claude_hookfile_deny_moved_to_allow)
sed_in_place '/"Edit(\/\/\*\*\/\.git\/hooks\/\*\*)"/d' "$d/.claude/settings.json"
awk '$0 == "      \"Bash(git ls-remote:*)\"" { print $0 ","; print "      \"Edit(//**/.git/hooks/**)\""; next } { print }' \
	"$d/.claude/settings.json" >"$d/settings.amh-awk" && cat "$d/settings.amh-awk" >"$d/.claude/settings.json"
expect fail "adapter-set: the hook-file entry under allow does not vouch for the deny" "$d" adapter-set.sh \
	"permissions.deny does not carry"

# A second, empty "deny" after the populated one governs (JSON keeps the last key), while the
# populated one is still there to be read.
d=$(snapshot adapter_claude_hookfile_deny_overridden)
awk '{ print } /^      "Edit\(\/\/\*\*\/\.git\/hooks\/\*\*\)"$/ { getline; print "    ],"; print "    \"deny\": []"; next }' \
	"$d/.claude/settings.json" >"$d/settings.amh-awk" && cat "$d/settings.amh-awk" >"$d/.claude/settings.json"
expect fail "adapter-set: a later empty deny array overrides the hook-file deny" "$d" adapter-set.sh \
	"2 \"deny\" key(s) found"

d=$(snapshot adapter_codex_post_hook_gone)
sed_in_place '/^\[\[hooks.PostToolUse\]\]$/,/^]$/d' "$d/.codex/config.toml"
expect fail "adapter-set: the Codex PostToolUse hook was dropped" "$d" adapter-set.sh \
	"no [[hooks.PostToolUse]] group found"

d=$(snapshot adapter_codex_post_hook_rewired)
sed_in_place 's|redact-tool-output.sh|session-start.sh|' "$d/harness/templates/configs/codex-config.toml"
expect fail "adapter-set: the Codex PostToolUse hook was rewired" "$d" adapter-set.sh \
	"does not declare exactly one command hook"

d=$(snapshot adapter_codex_post_hook_wrong_type)
sed_in_place '/^\[\[hooks.PostToolUse\]\]$/,/^]$/ s/type = "command"/type = "prompt"/' "$d/.codex/config.toml"
expect fail "adapter-set: the Codex PostToolUse rail is not a command hook" "$d" adapter-set.sh \
	"does not declare exactly one command hook"

d=$(snapshot adapter_codex_post_hook_narrowed)
sed_in_place '/^\[\[hooks.PostToolUse\]\]$/,/^]$/ s/matcher = "\.\*"/matcher = "^Bash$"/' "$d/.codex/config.toml"
expect fail "adapter-set: the Codex PostToolUse hook no longer covers every tool" "$d" adapter-set.sh \
	"matcher is not the explicit all-tools"

# ...and narrowed with a second PostToolUse table beside it whose ".*" used to vouch for it.
d=$(snapshot adapter_codex_post_hook_two_tables)
sed_in_place '/^\[\[hooks.PostToolUse\]\]$/,/^]$/ s/matcher = "\.\*"/matcher = "^Write$"/' "$d/.codex/config.toml"
printf '\n[[hooks.PostToolUse]]\nmatcher = ".*"\nhooks = []\n' >>"$d/.codex/config.toml"
expect fail "adapter-set: a narrowed Codex rail beside another table's all-tools matcher" "$d" adapter-set.sh \
	"UNVERIFIED, not all-tools"

# The host sandboxes (DD-079): configuration validation, so every case is a file the host would
# load looser than the shipped one, and each would pass a guard that read nothing here. Each
# mutates ONE copy — template or reference, alternating — so a check reading only one of them is
# caught. `sandbox_line` inserts lines straight after a line matched exactly (leading space kept).
sandbox_line() { # sandbox_line <file> <exact-line> <text-to-insert-after-it>
	SB_AT=$2 SB_ADD=$3 awk '{ print } $0 == ENVIRON["SB_AT"] { print ENVIRON["SB_ADD"] }' "$1" >"$1.amh-awk" &&
		cat "$1.amh-awk" >"$1" && rm -f "$1.amh-awk"
}
CT=harness/templates/configs/claude-settings.json
CR=.claude/settings.json
SB_ENABLED='    "enabled": true,'
SB_BLOCK_MSG='"sandbox" block is not exactly'

d=$(snapshot adapter_sandbox_off)
sed_in_place 's/^    "enabled": true,$/    "enabled": false,/' "$d/$CT"
expect fail "adapter-set: the Claude sandbox is turned off" "$d" adapter-set.sh "$SB_BLOCK_MSG"

d=$(snapshot adapter_sandbox_gone)
sed_in_place '/^  "sandbox": {$/,/^  },$/d' "$d/$CR"
expect fail "adapter-set: the Claude sandbox block is removed" "$d" adapter-set.sh '0 top-level "sandbox" key(s)'

d=$(snapshot adapter_sandbox_retry_on)
sed_in_place 's/"allowUnsandboxedCommands": false,/"allowUnsandboxedCommands": true,/' "$d/$CR"
expect fail "adapter-set: the unsandboxed retry is allowed" "$d" adapter-set.sh "$SB_BLOCK_MSG"

d=$(snapshot adapter_sandbox_autoallow)
sed_in_place 's/"autoAllowBashIfSandboxed": false$/"autoAllowBashIfSandboxed": true/' "$d/$CT"
expect fail "adapter-set: sandboxed commands run unprompted" "$d" adapter-set.sh "$SB_BLOCK_MSG"

# Each key the host accepts inside the block, added as its own line: a widened write path, a
# widened network allowlist, disabled filesystem isolation, exclusions, permissive sockets, weaker
# nested isolation, a misspelled key, a duplicate key (JSON keeps the last), and `failIfUnavailable`,
# which is the fallback switch — the owner chose to keep the fallback (DD-078), so setting it either
# way is a change of decision the guard reports rather than a loosening it ignores.
n=0
for extra in \
	'    "filesystem": { "allowWrite": ["~"] },' \
	'    "network": { "allowedDomains": ["*"] },' \
	'    "filesystem": { "disabled": true },' \
	'    "excludedCommands": ["rm", "git"],' \
	'    "network": { "allowAllUnixSockets": true },' \
	'    "enableWeakerNestedSandbox": true,' \
	'    "enabeld": true,' \
	'    "enabled": false,' \
	'    "failIfUnavailable": true,' \
	'    "failIfUnavailable": false,'; do
	n=$((n + 1))
	d=$(snapshot "adapter_sandbox_extra_$n")
	if [ $((n % 2)) -eq 0 ]; then target=$CR; else target=$CT; fi
	sandbox_line "$d/$target" "$SB_ENABLED" "$extra"
	expect fail "adapter-set: an added sandbox key loosens or changes the block ($extra)" "$d" adapter-set.sh "$SB_BLOCK_MSG"
done

# A key written on the opening line is invisible to a reader that only checks the lines below.
d=$(snapshot adapter_sandbox_key_on_open)
sed_in_place 's/^  "sandbox": {$/  "sandbox": { "excludedCommands": ["*"],/' "$d/$CT"
expect fail "adapter-set: a key on the sandbox block's opening line" "$d" adapter-set.sh "$SB_BLOCK_MSG"

# A second block after the first: JSON keeps the last, so the off switch governs.
d=$(snapshot adapter_sandbox_duplicate)
sandbox_line "$d/$CR" '    "autoAllowBashIfSandboxed": false' '  },
  "sandbox": { "enabled": false'
expect fail "adapter-set: a second, later sandbox block" "$d" adapter-set.sh '2 top-level "sandbox" key(s)'

# The wrong scope: the same exact block nested under "permissions" is not the sandbox setting.
d=$(snapshot adapter_sandbox_nested)
sed_in_place '/^  "sandbox": {$/,/^  },$/d' "$d/$CT"
sandbox_line "$d/$CT" '  "permissions": {' '    "sandbox": {
    "enabled": true,
    "allowUnsandboxedCommands": false,
    "autoAllowBashIfSandboxed": false
    },'
expect fail "adapter-set: the sandbox block nested under permissions" "$d" adapter-set.sh '0 top-level "sandbox" key(s)'

# Additional directories and escalation, which sit outside the block and still reach the sandbox.
d=$(snapshot adapter_sandbox_additional_dirs)
sandbox_line "$d/$CR" '  "permissions": {' '    "additionalDirectories": ["/"],'
expect fail "adapter-set: additional directories widen the sandbox's reach" "$d" adapter-set.sh 'sets permissions.additionalDirectories'

d=$(snapshot adapter_sandbox_bypass)
sandbox_line "$d/$CT" '  "permissions": {' '    "defaultMode": "bypassPermissions",'
expect fail "adapter-set: an escalation mode approves everything" "$d" adapter-set.sh 'sets permissions.defaultMode'

# Restored to a correct shape somewhere else: the same block moved to the END of the file, after
# "hooks", is what the host loads, and must pass. A check that pinned the block's position rather
# than its scope and content would fail this.
d=$(snapshot adapter_sandbox_moved_last)
sed_in_place '/^  "sandbox": {$/,/^  },$/d' "$d/$CR"
sed_in_place "\$d" "$d/$CR"
sed_in_place "\$s/^  }\$/  },/" "$d/$CR"
printf '  "sandbox": {\n    "enabled": true,\n    "allowUnsandboxedCommands": false,\n    "autoAllowBashIfSandboxed": false\n  }\n}\n' >>"$d/$CR"
expect pass "adapter-set: the exact sandbox block at the end of the file" "$d" adapter-set.sh

# The bypasses a line reader passed (Sol's mid-unit review of H4b). The block nested under
# "permissions" but indented like a top-level key: indentation is not JSON scope.
d=$(snapshot adapter_sandbox_nested_flush)
sed_in_place '/^  "sandbox": {$/,/^  },$/d' "$d/$CR"
sandbox_line "$d/$CR" '  "permissions": {' '  "sandbox": {
    "enabled": true,
    "allowUnsandboxedCommands": false,
    "autoAllowBashIfSandboxed": false
  },'
expect fail "adapter-set: the sandbox block nested under permissions at top-level indentation" "$d" adapter-set.sh \
	'0 top-level "sandbox" key(s)'

# An escaped key decodes to a second "sandbox", after "hooks", and JSON lets the last one govern.
d=$(snapshot adapter_sandbox_escaped_duplicate)
sed_in_place "\$d" "$d/$CT"
sed_in_place "\$s/^  }\$/  },/" "$d/$CT"
printf '  "\\u0073andbox": {"enabled": false}\n}\n' >>"$d/$CT"
expect fail "adapter-set: an escaped second sandbox key" "$d" adapter-set.sh 'written with a JSON escape'

d=$(snapshot adapter_sandbox_escaped_mode)
# By sed, not sandbox_line: mawk decodes `\u` escapes in ENVIRON, so the helper would write the
# plain key and this case would test the other check.
sed_in_place 's/^  "permissions": {$/&\n    "\\u0064efaultMode": "bypassPermissions",/' "$d/$CR"
expect fail "adapter-set: an escaped defaultMode" "$d" adapter-set.sh 'written with a JSON escape'

# Permission rules that feed the sandbox, beside a byte-exact block.
n=0
for rule in '"Edit(//tmp/outside/**)",' '"WebFetch(domain:example.com)",' '"Write(//**)",' '"Read(//**)",'; do
	n=$((n + 1))
	d=$(snapshot "adapter_sandbox_allow_$n")
	if [ $((n % 2)) -eq 0 ]; then target=$CR; else target=$CT; fi
	sandbox_line "$d/$target" '    "allow": [' "      $rule"
	expect fail "adapter-set: an allow rule widens the sandbox (${rule%,})" "$d" adapter-set.sh 'permission rules feed the sandbox'
done

# The bypasses the owed review of H4b found in the tokenizer. A key with a literal dot is not
# nesting: "sandbox.enabled" beside an empty "sandbox" leaves the real block empty (F1).
d=$(snapshot adapter_sandbox_dotted_keys)
sed_in_place '/^  "sandbox": {$/,/^  },$/c\
  "sandbox": {},\
  "sandbox.enabled": true,\
  "sandbox.allowUnsandboxedCommands": false,\
  "sandbox.autoAllowBashIfSandboxed": false,' "$d/$CR"
expect fail "adapter-set: literal dotted keys beside an empty sandbox block" "$d" adapter-set.sh "$SB_BLOCK_MSG"

# An escaped allow VALUE decodes to the rule a plain one spells (F2).
d=$(snapshot adapter_sandbox_allow_escaped)
sed_in_place 's/^    "allow": \[$/&\n      "\\u0052ead(\/\/**)",/' "$d/$CT"
expect fail "adapter-set: an escaped Read allow rule" "$d" adapter-set.sh 'allow value written with a JSON escape'

# A scanner that fails is a red run, never a pass (F4). The shim fails exactly the awk program
# that carries the named text and passes every other call to the real awk.
SB_AWK=$(command -v awk)
for scanner in 'keys == 0' 'read == 0 && bad == 0' 'function opens'; do
	d=$(snapshot "adapter_sandbox_scanner_${scanner%% *}")
	mkdir -p "$d/.shim"
	printf '#!/bin/sh\ncase "$*" in *"%s"*) exit 42 ;; esac\nexec "%s" "$@"\n' "$scanner" "$SB_AWK" >"$d/.shim/awk"
	chmod +x "$d/.shim/awk"
	EXPECT_PATH_PREFIX="$d/.shim"
	expect fail "adapter-set: a sandbox scanner that fails ($scanner)" "$d" adapter-set.sh 'scanner failed'
	EXPECT_PATH_PREFIX=
done

# Correct configurations in another layout must still pass: the block on one line, and its members
# reordered. A check of one serialization rather than of the configuration fails both.
d=$(snapshot adapter_sandbox_one_line)
sed_in_place '/^  "sandbox": {$/,/^  },$/c\
  "sandbox": {"autoAllowBashIfSandboxed": false, "enabled": true, "allowUnsandboxedCommands": false},' "$d/$CT"
expect pass "adapter-set: the sandbox block on one line, reordered" "$d" adapter-set.sh

# Codex: no key outside the three hook tables, by allow-list. Each case is a key the host loads
# that loosens its default sandbox, or the fallback and Windows switches, or proxy-off domain rules
# (which bind only while a proxy runs; network.enabled alone opens direct networking).
XT=harness/templates/configs/codex-config.toml
XR=.codex/config.toml
n=0
for extra in \
	'sandbox_mode = "danger-full-access"' \
	'default_permissions = ":danger-full-access"' \
	'approval_policy = "never"' \
	'windows = { sandbox = "unelevated" }' \
	'[sandbox_workspace_write]
network_access = true' \
	'[sandbox_workspace_write]
writable_roots = ["/"]' \
	'[windows]
sandbox = "unelevated"' \
	'[features]
prefer_mxc = true' \
	'[permissions.amh.network]
enabled = true
domains = { "example.com" = "allow" }'; do
	n=$((n + 1))
	d=$(snapshot "adapter_codex_sandbox_key_$n")
	if [ $((n % 2)) -eq 0 ]; then target=$XR; else target=$XT; fi
	case $extra in
	'['*) printf '\n%s\n' "$extra" >>"$d/$target" ;;
	# A bare key must come before the first table or TOML assigns it to that table.
	*) { printf '%s\n' "$extra"; cat "$d/$target"; } >"$d/codex.amh" && cat "$d/codex.amh" >"$d/$target" ;;
	esac
	expect fail "adapter-set: the Codex adapter sets a sandbox, approval or network key (${extra%%$'\n'*})" "$d" adapter-set.sh \
		"outside its three hook tables"
done

# A key slipped INTO a hook table is a line of that table, and the allow-list still reads it.
d=$(snapshot adapter_codex_sandbox_key_in_table)
sed_in_place 's/^matcher = "\^Bash\$"$/matcher = "^Bash$"\nsandbox_mode = "danger-full-access"/' "$d/$XR"
expect fail "adapter-set: a sandbox key inside a Codex hook table" "$d" adapter-set.sh "outside its three hook tables"

# Comments and blank lines are not keys: a correct file with more of both still passes.
d=$(snapshot adapter_codex_sandbox_comments_only)
printf '\n# sandbox_mode = "danger-full-access" is what this file must never say\n\n' >>"$d/$XT"
expect pass "adapter-set: a Codex comment naming a sandbox key" "$d" adapter-set.sh

# The reviewer's read-only pin.
RT=harness/templates/configs/codex-agents/amh-rule-reviewer.toml
RR=.codex/agents/amh-rule-reviewer.toml
d=$(snapshot adapter_reviewer_writable)
sed_in_place 's/^sandbox_mode = "read-only"$/sandbox_mode = "workspace-write"/' "$d/$RT"
expect fail "adapter-set: the rule reviewer can write" "$d" adapter-set.sh "exactly one sandbox_mode key"

d=$(snapshot adapter_reviewer_duplicate_mode)
printf 'sandbox_mode = "danger-full-access"\n' >>"$d/$RR"
expect fail "adapter-set: a second reviewer sandbox_mode" "$d" adapter-set.sh "found 2 such key(s)"

d=$(snapshot adapter_reviewer_mode_in_table)
sed_in_place '/^sandbox_mode = "read-only"$/d' "$d/$RR"
printf '\n[mcp_servers.x]\nsandbox_mode = "read-only"\n' >>"$d/$RR"
expect fail "adapter-set: the reviewer's read-only line sits under a table" "$d" adapter-set.sh "not a bare top-level key"

# The read-only line moved into the instructions string, with an escaped key doing the governing:
# text inside a multi-line string is not a key, and an escaped key is not read as one.
d=$(snapshot adapter_reviewer_pin_in_string)
sed_in_place 's/^sandbox_mode = "read-only"$/"\\u0073andbox_mode" = "danger-full-access"/' "$d/$RT"
sed_in_place 's/^developer_instructions = """$/developer_instructions = """\nsandbox_mode = "read-only"/' "$d/$RT"
expect fail "adapter-set: the reviewer pin is instruction text beside an escaped key" "$d" adapter-set.sh "not a bare top-level key"

d=$(snapshot adapter_reviewer_pin_only_in_string)
sed_in_place '/^sandbox_mode = "read-only"$/d' "$d/$RR"
sed_in_place 's/^developer_instructions = """$/developer_instructions = """\nsandbox_mode = "read-only"/' "$d/$RR"
expect fail "adapter-set: the reviewer pin only inside the instructions string" "$d" adapter-set.sh "found 0 such key(s)"

d=$(snapshot adapter_reviewer_indented_table)
printf '  [other]\nsandbox_mode = "danger-full-access"\n' >>"$d/$RT"
expect fail "adapter-set: an indented table header in the reviewer" "$d" adapter-set.sh "not a bare top-level key"

# A triple quote inside an ordinary string opens nothing; only one that BEGINS a value does (F3).
# Python's TOML parser reads this reviewer as workspace-write.
d=$(snapshot adapter_reviewer_quote_in_string)
cat >"$d/$RR" <<'TOML'
name = "amh-rule-reviewer"
description = "description '''"
sandbox_mode = "workspace-write"
developer_instructions = """
'''
sandbox_mode = "read-only"
note = """
TOML
expect fail "adapter-set: a triple quote inside an ordinary reviewer string" "$d" adapter-set.sh "0 of them read-only"

d=$(snapshot adapter_reviewer_unclosed_string)
printf 'extra = """\nsandbox_mode = "danger-full-access"\n' >>"$d/$RT"
expect fail "adapter-set: a reviewer string that never closes" "$d" adapter-set.sh "never closes"

# A rejected Codex line is reported by number, never echoed: it could carry a credential (F5).
d=$(snapshot adapter_codex_sandbox_no_echo)
{ printf 'review_probe = "%s_%s"\n' PUBLIC_DIAGNOSTIC SENTINEL; cat "$d/$XR"; } >"$d/codex.amh" && cat "$d/codex.amh" >"$d/$XR"
expect fail "adapter-set: a stray Codex line is reported" "$d" adapter-set.sh "line(s) 1"
# Captured first: under pipefail the guard's own exit 1 would make a matching grep read as a miss.
sb_out=$(cd "$d" && bash scripts/guards/adapter-set.sh 2>&1)
if grep -qF 'PUBLIC_DIAGNOSTIC_SENTINEL' <<<"$sb_out"; then
	FAILED=$((FAILED + 1))
	printf '  FAIL adapter-set: a stray Codex line is echoed into the diagnostic\n' >&2
else
	PASSED=$((PASSED + 1))
fi

# A comment naming the key, and a trailing comment on the pin, are not second assignments.
d=$(snapshot adapter_reviewer_comments)
sed_in_place 's/^sandbox_mode = "read-only"$/# sandbox_mode stays read-only\nsandbox_mode = '"'"'read-only'"'"' # inspect only/' "$d/$RR"
expect pass "adapter-set: comments beside a single-quoted reviewer pin" "$d" adapter-set.sh


d=$(snapshot drift_dist)
printf 'hand edit\n' >>"$d/harness/dist/AMH.md"
expect fail "dist-drift: a hand-edited bundle" "$d" dist-drift.sh "stale or hand-edited"

d=$(snapshot drift_src)
printf '\nnew prose\n' >>"$d/harness/src/40-adaptation.md"
expect fail "dist-drift: sources changed without a rebuild" "$d" dist-drift.sh "stale or hand-edited"

d=$(snapshot ph_undocumented)
# Assembled at runtime: a stored placeholder literal would make this file fail the
# guard it is testing (the D-004 class — fixtures must never be stored literals).
printf '{{%s}}\n' TOTALLY_NEW_KNOB >>"$d/harness/templates/seed/CLAUDE.md"
expect fail "placeholders: undocumented" "$d" placeholder-integrity.sh "not documented"

d=$(snapshot ph_unfilled)
printf '{{%s}}\n' PROJECT_NAME >>"$d/docs/STATE.md"
expect fail "placeholders: left unfilled in a live file" "$d" placeholder-integrity.sh "unfilled placeholder"

# The unfilled slot FIRST, then 240 KiB of exempt ones. The inner pass was `grep -o | grep -qv`
# under `pipefail`: the reader exited at the first line, the writer took EPIPE with most of its
# output still pending, and the failed pipeline read as "every slot exempt" — on every run, since
# a pipe holds 64 KiB and no more before the reader has read anything (DD-110).
d=$(snapshot ph_unfilled_first_of_many)
{
	printf '{{%s}}\n' PROJECT_NAME
	printf '%*s\n' 40000 '' | sed 's/ /{{X}} /g'
} >"$d/docs/ph-many.md"
expect fail "placeholders: an unfilled slot ahead of 240 KiB of exempt ones" "$d" placeholder-integrity.sh \
	"unfilled placeholder(s) in live files: docs/ph-many.md"

# A BINARY live file whose bytes happen to match, under a grep that reports it the way GNU grep
# <= 3.4 does — which is what Git for Windows ships (3.0). The notice goes to STDOUT there, so
# the inner pass reads `Binary file <path> matches` as a token that is neither `{{PLACEHOLDER}}`
# nor `{{X}}` and this guard fails naming a file no human can fill. Same class as the ladder's
# citation rung, fixed the same way and for the same reason (AMH ledger row DC031).
#
# The shim is what makes the case exist on this host at all: on grep >= 3.5 the notice is on
# stderr, which both passes already discard, so the fixture would pass against the unfixed
# guard. It relocates that one line and leaves everything else — including the exit status —
# alone.
grep_stdout_notice_shim() { # <name> -> prints a directory to prepend to PATH
	local name=$1
	local dir="$WORK/shim-$name" real
	real=$(command -v grep) || return 1
	[ -n "$real" ] || return 1
	mkdir -p "$dir"
	cat >"$dir/grep" <<SHIM
#!/usr/bin/env bash
# A failed mktemp would abort the redirection and real grep would never run, which every
# caller reads as "no match" — a silent skip inside the tool a fixture uses to prove a
# guard does not silently skip.
err=\$(mktemp) || exit 2
"$real" "\$@" 2>"\$err"
rc=\$?
while IFS= read -r line; do
	case \$line in
	*': binary file matches')
		name=\${line#*: }
		printf 'Binary file %s matches\n' "\${name%: binary file matches}"
		;;
	*) printf '%s\n' "\$line" >&2 ;;
	esac
done <"\$err"
rm -f "\$err"
exit \$rc
SHIM
	chmod +x "$dir/grep"
	printf '%s' "$dir"
}

d=$(snapshot ph_binary_notice)
printf 'GDEF\000 {{%s}} \000glyf\n' PROJECT_NAME >"$d/docs/logo.ttf"
EXPECT_PATH_PREFIX=$(grep_stdout_notice_shim ph_binary) || EXPECT_PATH_PREFIX=
expect pass "placeholders: a binary file is not an unfilled placeholder" "$d" placeholder-integrity.sh
EXPECT_PATH_PREFIX=

# The same notice reaching the TEMPLATES pass, which is a different grep in the same guard and
# was missed by the first draft of this fix: there the notice survives `sed 's/[{}]//g'` and is
# reported as a placeholder name `harness/PLACEHOLDERS.md` does not document.
d=$(snapshot ph_binary_template)
printf 'GDEF\000 {{%s}} \000glyf\n' PROJECT_NAME >"$d/harness/templates/seed/logo.ttf"
EXPECT_PATH_PREFIX=$(grep_stdout_notice_shim ph_binary_tpl) || EXPECT_PATH_PREFIX=
expect pass "placeholders: a binary template asset is not an undocumented placeholder" "$d" \
	placeholder-integrity.sh
EXPECT_PATH_PREFIX=

# A guard whose scratch files could not be created. Both of these went on with an empty path:
# the placeholder guard compared two empty lists and printed its green line over an
# undocumented placeholder, and the ledger guard went red only because its writes to
# `/head-tree` failed, which says nothing about the edit it was given (DD-072). Each now stops
# and says it checked nothing. The plants make a pass a false one.
mktemp_fails_shim() { # <name> -> prints a PATH directory whose mktemp always fails
	local dir=$WORK/mktemp_fails_$1
	mkdir -p "$dir"
	printf '#!/usr/bin/env bash\nprintf "mktemp: simulated failure\\n" >&2\nexit 1\n' >"$dir/mktemp"
	chmod +x "$dir/mktemp"
	printf '%s' "$dir"
}

d=$(snapshot ph_no_scratch)
printf '{{%s}}\n' LOCAL_PLANTED >"$d/harness/templates/seed/planted.md"
EXPECT_PATH_PREFIX=$(mktemp_fails_shim ph) || EXPECT_PATH_PREFIX=
expect fail "placeholders: no scratch file means the guard checked NOTHING, and says so" "$d" \
	placeholder-integrity.sh "checked NOTHING"
EXPECT_PATH_PREFIX=

# The same, from a mktemp that reports success and prints no path: the exit status alone let
# the empty names through to the green line.
d=$(snapshot ph_empty_scratch)
printf '{{%s}}\n' LOCAL_PLANTED >"$d/harness/templates/seed/planted.md"
EXPECT_PATH_PREFIX=$WORK/mktemp_empty_ph
mkdir -p "$EXPECT_PATH_PREFIX"
printf '#!/usr/bin/env bash\nexit 0\n' >"$EXPECT_PATH_PREFIX/mktemp"
chmod +x "$EXPECT_PATH_PREFIX/mktemp"
expect fail "placeholders: a mktemp that succeeds with no path is no scratch file either" "$d" \
	placeholder-integrity.sh "checked NOTHING"
EXPECT_PATH_PREFIX=

d=$(snapshot ledger_no_scratch)
sed '0,/This repository is both the harness/s//This repository WAS both the harness/' \
	"$d/docs/LEDGER.md" >"$d/docs/LEDGER.md.new" && mv "$d/docs/LEDGER.md.new" "$d/docs/LEDGER.md"
EXPECT_PATH_PREFIX=$(mktemp_fails_shim ledger) || EXPECT_PATH_PREFIX=
expect fail "ledger-append-only: no scratch directory means the guard checked NOTHING, and says so" \
	"$d" ledger-append-only.sh "checked NOTHING"
EXPECT_PATH_PREFIX=

d=$(snapshot ver_bump)
printf '1.9.0\n' >"$d/harness/VERSION"
expect fail "version-lockstep: VERSION bumped alone" "$d" version-lockstep.sh "harness/VERSION says 1.9.0"

d=$(snapshot ver_unreleased)
sed_in_place '1a\
\
## Unreleased' "$d/harness/CHANGELOG.md"
expect fail "version-lockstep: an Unreleased entry cannot hide a missing version bump" "$d" version-lockstep.sh "changelog top entry is 'Unreleased'"

d=$(snapshot ver_conf)
sed_in_place 's/^AMH_VERSION=.*/AMH_VERSION=1.7.0/' "$d/amh.conf"
expect fail "version-lockstep: amh.conf drifted" "$d" version-lockstep.sh "amh.conf"

d=$(snapshot ver_tag)
expect fail "version-lockstep: a tag that does not match" "$d" "version-lockstep.sh --tag amh-v9.9.9" "does not match"

# The README's quickstart pins a release tag, so it is a fifth hand-written copy. Two arms,
# because they fail for different reasons and one message would leave the other untested: a
# tag naming the WRONG version, and a quickstart with no pin at all — which is the state the
# README was in before this check existed, and the one a careless edit returns it to.
# The expected substring is the DRIFT verdict, not the label. `README quickstart tag` prefixes
# every message check() can emit, so asserting it would be satisfied by an implementation that
# cannot tell a drifted pin from a missing one — a review pass built exactly that and both arms
# still passed.
d=$(snapshot ver_readme)
sed_in_place 's/--branch amh-v[0-9][0-9.]*/--branch amh-v0.1.0/' "$d/README.md"
expect fail "version-lockstep: README pins the wrong release tag" "$d" version-lockstep.sh "README.md says 0.1.0"

d=$(snapshot ver_readme_gone)
sed_in_place 's/--branch amh-v[0-9][0-9.]*//' "$d/README.md"
expect fail "version-lockstep: README quickstart lost its pin" "$d" version-lockstep.sh "no version found"

# --against-latest-tag. Each fixture PINS both halves of the comparison — the version it writes
# into all six version-bearing places, and the tag list it creates — because the first draft
# pinned neither. It derived a tag from the live `harness/VERSION` and hard-coded `amh-v10.2.0`
# opposite it, so both arms passed by coincidence of the number the tree happened to carry that
# afternoon; a review pass reproduced the suite going red on the next PATCH release. A fixture
# whose meaning moves with an unrelated file is not a fixture.
version_fixture() { # version_fixture <name> <version> <tag>... -> prints the snapshot path
	local name=$1 version=$2 d t
	shift 2
	d=$(snapshot "$name")
	printf '%s\n' "$version" >"$d/harness/VERSION"
	sed_in_place "s/Adopted harness version: \*\*AMH [0-9][0-9.]*\*\*/Adopted harness version: **AMH $version**/" "$d/AGENTS.md"
	sed_in_place "s/Adopted harness version: \*\*AMH [0-9][0-9.]*\*\*/Adopted harness version: **AMH $version**/" "$d/docs/STATE.md"
	sed_in_place "s/^AMH_VERSION=[0-9][0-9.]*/AMH_VERSION=$version/" "$d/amh.conf"
	sed_in_place "s/--branch amh-v[0-9][0-9.]*/--branch amh-v$version/" "$d/README.md"
	# The changelog's TOP entry only, which is the one the lockstep reads; a blanket substitution
	# would rewrite every historical heading to the same number.
	awk -v v="$version" '!done && sub(/^## [0-9][0-9.]*/, "## " v) { done = 1 } { print }' \
		"$d/harness/CHANGELOG.md" >"$d/harness/CHANGELOG.md.new" &&
		cat "$d/harness/CHANGELOG.md.new" >"$d/harness/CHANGELOG.md" &&
		rm -f "$d/harness/CHANGELOG.md.new"
	for t in "$@"; do
		# A tag that silently failed to be created turns an arm into a different test — the
		# no-tags one — which still passes for the wrong reason. Say so instead.
		git -C "$d" tag "$t" || {
			FAILED=$((FAILED + 1))
			printf '  FAIL %s — could not create fixture tag %s\n' "$name" "$t" >&2
		}
	done
	printf '%s' "$d"
}

# The three ACCEPT arms, one per bump size. Without all three a guard accepting only MINOR passes
# the whole suite: the review pass mutated `"$major" | "$minor" | "$patch")` down to `"$minor")`
# and got 119 passed, 0 failed, because 10.3.0-from-10.2.0 was the only accepted shape any
# fixture exercised. The first PATCH release would then have gone red with nothing to catch it.
d=$(version_fixture ver_tag_major 11.0.0 amh-v10.2.0)
expect pass "version-lockstep: --against-latest-tag accepts a MAJOR bump" "$d" \
	"version-lockstep.sh --against-latest-tag"

d=$(version_fixture ver_tag_patch 10.2.1 amh-v10.2.0)
expect pass "version-lockstep: --against-latest-tag accepts a PATCH bump" "$d" \
	"version-lockstep.sh --against-latest-tag"

# The MINOR arm carries the lexical-sort trap: `git tag -l` sorts as text, so amh-v9.1.0 comes
# AFTER amh-v10.2.0. A guard taking the list's last entry would validate every PR against a tag
# two majors stale while printing a green line. Mutating the numeric comparison to take the
# lexical last reddens exactly this arm, which is what makes it worth its runtime.
d=$(version_fixture ver_tag_minor 10.3.0 amh-v9.1.0 amh-v10.2.0)
expect pass "version-lockstep: --against-latest-tag accepts a MINOR bump and ignores the lexical last" "$d" \
	"version-lockstep.sh --against-latest-tag"

d=$(version_fixture ver_tag_same 10.2.0 amh-v10.2.0)
expect fail "version-lockstep: --against-latest-tag rejects the tag's own version" "$d" \
	"version-lockstep.sh --against-latest-tag" "already released"

d=$(version_fixture ver_tag_stale 10.3.0 amh-v9.0.0)
expect fail "version-lockstep: --against-latest-tag rejects a version several bumps out" "$d" \
	"version-lockstep.sh --against-latest-tag" "not one bump above"

# No tags at all must FAIL, never pass: "there is nothing to compare against" and "the version
# is fine" are the two states a green line here would render identically.
d=$(snapshot ver_tag_none)
expect fail "version-lockstep: --against-latest-tag with no tags says it compared NOTHING" "$d" \
	"version-lockstep.sh --against-latest-tag" "compared NOTHING"

d=$(snapshot refs_broken)
printf '\nSee [the plan](docs/NOTHING_HERE.md).\n' >>"$d/docs/RUNBOOK.md"
expect fail "path-refs: a broken relative link" "$d" path-refs.sh "broken link"

d=$(snapshot refs_backtick)
# shellcheck disable=SC2016 # the backticks are the fixture: path-refs.sh only sees a
# citation inside a markdown code span, so expanding them would delete what is on trial.
printf '\nRun `scripts/does-not-exist.sh` first.\n' >>"$d/docs/RUNBOOK.md"
expect fail "path-refs: a cited path that does not exist" "$d" path-refs.sh "nonexistent path"

# --- path-refs: immutable ledger rows vs. the files they name ----------------
#
# A ledger ROW is immutable; the file it names is not. The guard therefore reaches one of three
# verdicts on a ledger citation whose target no longer resolves, and the cases below assert all
# three plus their boundaries. The one that matters most is the COMMITTED removal: the previous
# implementation tested `HEAD:<target>`, which survived only while the deletion sat unstaged in
# the worktree and reverted to red on the very next commit — see the mutation case at the end of
# this block, which restores that line and watches this suite go red.

# (1) A new row whose target exists resolves like any other reference.
d=$(snapshot refs_new_ledger_path_resolves)
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: New reference is `docs/RUNBOOK.md`.\n' >>"$d/docs/LEDGER_D.md"
expect pass "path-refs: a new row referencing an existing target passes" "$d" path-refs.sh

# (2) A new row whose target never existed fails before it can be committed.
d=$(snapshot refs_new_broken_ledger_path)
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Missing location is `docs/never-existed.md`.\n' >>"$d/docs/LEDGER_D.md"
expect fail "path-refs: a new ledger path must resolve when authored" "$d" path-refs.sh \
	"nonexistent path"

# (3) …and committing it does not launder it. The row is at HEAD, but the commit that introduced
# it never carried the target, so a CI-like full-history checkout of a clean tree still fails.
# "It is committed" is not the test; "it resolved where it was authored" is.
d=$(snapshot refs_committed_bad_row_still_fails)
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Missing location is `docs/never-existed.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/LEDGER_D.md && git commit -qm committed-bad-row)
expect fail "path-refs: a committed bad row still fails from a clean HEAD" "$d" path-refs.sh \
	"nonexistent path"

# (3b) The laundering route, and the reason the historical token test is scoped to ONE ROW rather
# than to the volume. An immutable row already carries a citation whose target has since moved; a
# NEW citation to that same dead path is then inserted into a DIFFERENT committed row. Matching the
# token anywhere in the file would classify the new citation against the old row's authoring
# commit and report it green — a never-resolving path laundered through a neighbour's age.
d=$(snapshot refs_new_citation_borrows_a_neighbours_age)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-998: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: A neighbour with no path of its own.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm two-rows)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
# DD-998's citation is genuine historical drift and stays exempt; DD-999's is new and must not be.
# shellcheck disable=SC2016 # literal backticks are the fixture input.
sed_in_place 's|^- DD-999: A neighbour with no path of its own.$|- DD-999: A neighbour now citing `docs/old-target.md` too.|' \
	"$d/docs/LEDGER_D.md"
expect fail "path-refs: a new citation cannot borrow an older row's exemption" "$d" path-refs.sh \
	"nonexistent path"

# (4) The transitional state the old implementation could see: row and target committed, target
# removed in the worktree only.
d=$(snapshot refs_historical_ledger_path)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-path)
rm "$d/docs/old-target.md"
expect pass "path-refs: a committed ledger path may drift in the worktree" "$d" path-refs.sh \
	"2 historical ledger path drift exemption(s)"

# (5) The state the old implementation could NOT see, and the whole point of this change: the
# removal is COMMITTED, HEAD no longer carries the target, and the tree must still be green.
d=$(snapshot refs_historical_ledger_path_committed_removal)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
expect pass "path-refs: the exemption survives the commit that removes the target" "$d" \
	path-refs.sh "2 historical ledger path drift exemption(s)"

# (6) …and it keeps surviving. An exemption that decayed as history moved on would be a slow
# version of the same trap: the branch goes red later, for a change nobody made to the row.
d=$(snapshot refs_historical_ledger_path_later_commit)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
printf '\nUnrelated later work.\n' >>"$d/docs/RUNBOOK.md"
(cd "$d" && git add docs/RUNBOOK.md && git commit -qm later-work)
expect pass "path-refs: the exemption persists across later commits" "$d" path-refs.sh \
	"2 historical ledger path drift exemption(s)"

# (7) The precise thing this must NOT do: exempt a reference because the pathname existed at
# SOME point. Here the target was already gone when the row was introduced, so the citation was
# invalid at authoring and no amount of history makes it valid.
d=$(snapshot refs_row_authored_after_target_left)
printf '# old target\n' >"$d/docs/old-target.md"
(cd "$d" && git add docs/old-target.md && git commit -qm old-target)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Reference authored too late is `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/LEDGER_D.md && git commit -qm late-row)
expect fail "path-refs: a target already absent when the row was authored still fails" "$d" \
	path-refs.sh "nonexistent path"

# …and the uncommitted form of the same mistake, which is where it should normally be caught.
d=$(snapshot refs_new_reference_to_deleted_old_path)
printf '# old target\n' >"$d/docs/old-target.md"
(cd "$d" && git add docs/old-target.md && git commit -qm old-target)
rm "$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: New reference is `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
expect fail "path-refs: a new row cannot inherit a historical target exemption" "$d" path-refs.sh \
	"nonexistent path"

# (8) The motivating case in its real shape: a completed plan retired from docs/plans/ to
# docs/history/ while an immutable row keeps naming the old location. The archive-or-delete step
# is what used to be impossible.
d=$(snapshot refs_retired_plan_rename)
mkdir -p "$d/docs/plans"
printf '# plan\n' >"$d/docs/plans/retired-plan.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Drafted under `docs/plans/retired-plan.md` before the rule existed.\n' \
	>>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/plans docs/LEDGER_D.md && git commit -qm plan-and-row)
(cd "$d" && git mv docs/plans/retired-plan.md docs/history/retired-plan.md &&
	git commit -qm archive-the-plan)
expect pass "path-refs: archiving a plan an immutable row names keeps the tree green" "$d" \
	path-refs.sh "2 historical ledger path drift exemption(s)"

# (9) All three citation forms the guard resolves, each after a COMMITTED removal. Two of them
# were already covered above (backticked path in (5), the plan rename in (8) is the same form);
# these are the markdown link and the bare filename, which resolves by basename against the whole
# tree and so needs the historical commit's tree read, not one path looked up in it.
d=$(snapshot refs_historical_ledger_link)
printf '# old target\n' >"$d/docs/old-target.md"
printf '\n- DD-999: Historical [location](old-target.md).\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-link)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
expect pass "path-refs: a committed ledger link survives the removal commit" "$d" path-refs.sh \
	"2 historical ledger path drift exemption(s)"

d=$(snapshot refs_historical_ledger_bare_name)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-bare-name)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
expect pass "path-refs: a committed bare filename survives the removal commit" "$d" path-refs.sh \
	"2 historical ledger path drift exemption(s)"

# …and the bare form does not become a blanket amnesty: a name that never existed anywhere still
# fails from a committed row, exactly as the path form does in (3).
d=$(snapshot refs_committed_bare_name_never_existed)
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Missing bare name is `never-existed-anywhere.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/LEDGER_D.md && git commit -qm committed-bad-bare-name)
expect fail "path-refs: a committed bare name that never existed still fails" "$d" path-refs.sh \
	"no file by that name"

# (10) Ordinary documentation is editable, so it FOLLOWS a target that moves and gets no
# exemption — committed or not. Without this the fix would quietly turn a documentation link
# checker into a no-op for anything already merged.
d=$(snapshot refs_committed_doc_path_no_exemption)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\nSee `docs/old-target.md` for the details.\n' >>"$d/docs/RUNBOOK.md"
(cd "$d" && git add docs/old-target.md docs/RUNBOOK.md && git commit -qm doc-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
expect fail "path-refs: ordinary documentation still follows a moved target" "$d" path-refs.sh \
	"nonexistent path"

# (11) A ledger volume's PREAMBLE is editable legislation, not an immutable row, so a reference
# there follows the target too. The fixture writes above the first row header, which is exactly
# how the guard tells preamble from row.
d=$(snapshot refs_ledger_preamble_no_exemption)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
awk '/^- DD-001/ && !done { print "> Preamble note: see `docs/old-target.md`."; print ""; done = 1 } { print }' \
	"$d/docs/LEDGER_D.md" >"$d/docs/LEDGER_D.md.new" &&
	mv "$d/docs/LEDGER_D.md.new" "$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm preamble-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
expect fail "path-refs: a ledger preamble reference gets no historical exemption" "$d" \
	path-refs.sh "nonexistent path"

# (12) The unknown verdict. A shallow checkout's boundary commit is grafted to look parentless,
# so every file in it reads as "added here" and the pickaxe would name it for a row it did not
# introduce; with no default-branch baseline carrying the row either, nothing in this checkout
# can classify the citation. WARN is the only honest answer — a failure would redden a clean tree
# over a property of the CHECKOUT, and a pass would report "I did not manage to look" as
# author-time proof (DC-002's direction rule).
d=$(snapshot refs_unclassifiable_history)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
shallow="$WORK/refs_unclassifiable_history_shallow"
git clone -q --depth 1 "file://$d" "$shallow" 2>/dev/null
# The remote goes and the branch is renamed, so neither `origin/main` nor `main` resolves: the
# baseline fallback that rescues a real shallow CI checkout is deliberately withdrawn here, or
# this case would assert the fallback rather than the unknown state.
(cd "$shallow" && git remote remove origin && git branch -m truncated)
expect warn "path-refs: missing history is reported as unknown, never as a verdict" "$shallow" \
	path-refs.sh "could NOT be classified"

# …and a baseline that RESOLVES is not automatically a baseline that says anything. Here the same
# shallow checkout is given a `main` pointing at its own HEAD: the ref now resolves, and "the row
# is in the baseline" degrades to "the row is committed", which is true of every row that reaches
# this arm. The verdict must stay unknown. Without this case the fallback would read as tested
# while its one degenerate shape — a shallow clone of the default branch, and CI on that branch —
# silently reported never-valid citations as settled historical drift.
shallow_degenerate="$WORK/refs_shallow_degenerate_baseline"
git clone -q --depth 1 "file://$d" "$shallow_degenerate" 2>/dev/null
(cd "$shallow_degenerate" && git remote remove origin && git branch -f main HEAD)
expect warn "path-refs: a baseline equal to HEAD is not evidence" "$shallow_degenerate" \
	path-refs.sh "could NOT be classified"

# The informative direction is asserted by every other case in this suite: `snapshot` puts main
# one commit behind HEAD, so this repository's own DC-033 drift takes exactly this arm — a
# parentless import commit, then a baseline that differs from HEAD and carries the row — and is
# the `+1` in every exemption count above.

# The regression direction, demonstrated rather than asserted. Restoring the old `HEAD:<target>`
# test is a one-token mutation — ask the question of HEAD instead of of the commit that
# introduced the row — and the committed-removal case (5) must go red under it. A fixture that
# cannot fail against the previous implementation proves nothing (RUNBOOK playbook 3).
d=$(snapshot refs_regression_head_target)
printf '# old target\n' >"$d/docs/old-target.md"
# shellcheck disable=SC2016 # literal backticks are the fixture input.
printf '\n- DD-999: Historical location was `docs/old-target.md`.\n' >>"$d/docs/LEDGER_D.md"
(cd "$d" && git add docs/old-target.md docs/LEDGER_D.md && git commit -qm historical-ledger-path)
(cd "$d" && git rm -q docs/old-target.md && git commit -qm remove-target)
# shellcheck disable=SC2016 # the literal `$intro` is the token being mutated, not an expansion.
sed_in_place 's/target_exists_at "$intro"/target_exists_at HEAD/' "$d/scripts/guards/path-refs.sh"
expect fail "path-refs: the old HEAD:<target> test fails the committed-removal case" "$d" \
	path-refs.sh "nonexistent path"

# A file name with a space: `for f in $files` word-splits it away, and the guard then
# prints a resolved count and a green line for a file it never opened.
d=$(snapshot refs_spacey)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf 'See `docs/NOTHING_HERE.md` for the details.\n' >"$d/notes with space.md"
expect fail "path-refs: a bad ref in a file name with a space" "$d" path-refs.sh "nonexistent path"

# The docs/plans exclusion is a hole by design (a plan may name what it has not built).
# It is bounded to that directory and asserted here so the boundary is a tested one.
d=$(snapshot refs_plans_excluded)
mkdir -p "$d/docs/plans"
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf 'Build `scripts/does-not-exist.sh` next.\n' >"$d/docs/plans/future.md"
expect pass "path-refs: a plan may name a path it has not built yet" "$d" path-refs.sh

# The docs/history exclusion is the mirror hole, and it exists because the archive is FROZEN.
# Without it a path named in an archived document that later moves reds the tree, and the only
# repair is editing a file the archive's own README forbids editing — DD-004's trap one tier
# down. Two assertions, because the exclusion has to be bounded as well as present: an archived
# document may name a path that no longer resolves, and the same citation in an ordinary
# document still fails.
d=$(snapshot refs_history_excluded)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf 'It ran `scripts/does-not-exist.sh` at the time.\n' >"$d/docs/history/2020-01-01-retired.md"
expect pass "path-refs: an archived document may name a path that has since moved" "$d" path-refs.sh

d=$(snapshot refs_history_exclusion_is_bounded)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf 'It ran `scripts/does-not-exist.sh` at the time.\n' >"$d/docs/not-history.md"
expect fail "path-refs: the archive exclusion does not leak to ordinary documents" "$d" \
	path-refs.sh "nonexistent path"

# A bare filename with no slash. The backtick pattern required an embedded slash, so a
# repo-ROOT file could not match it and a citation to one could never fail — which is how
# CONTRIBUTING.md stayed cited five times while absent, inside the guard admitted to close
# that incident.
d=$(snapshot refs_bare_missing)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf '\nRead `NOTHING_HERE.md` first.\n' >>"$d/docs/RUNBOOK.md"
expect fail "path-refs: a cited bare filename that exists nowhere" "$d" path-refs.sh "no file by that name"

# The other half, and the reason bare names resolve by BASENAME rather than from the repo
# root: the prose says `STATE.md`, never `docs/STATE.md`. A root-relative test would call
# that broken, and a guard that cries wolf on the house style gets ignored — which is why
# the root-relative widening was rejected at 24 hits for 2 true positives.
d=$(snapshot refs_bare_subdir)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf '\nRead `STATE.md` first.\n' >>"$d/docs/RUNBOOK.md"
expect pass "path-refs: a bare filename resolves from a subdirectory" "$d" path-refs.sh

# The match must be WHOLE-LINE. Dropping `-x` left every fixture above green while
# `TATE.md` and `adder.sh` resolved as substrings of real basenames — a citation to a
# file that does not exist, reported as resolving, which is the entire failure this
# section was added to stop.
d=$(snapshot refs_bare_substring)
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf '\nRead `TATE.md` first.\n' >>"$d/docs/RUNBOOK.md"
expect fail "path-refs: a bare name that is only a substring of a real file" "$d" path-refs.sh "no file by that name"

# `git ls-files` answers from the index, so a file removed with plain `rm` is still listed.
# Resolving against that made a citation to a deleted file read as resolving.
# `amh.conf` rather than a `.md` file: deleting one of the scanned documents would also
# trip sections (a) and (b), so the fixture could pass without section (c) working.
d=$(snapshot refs_bare_deleted)
rm "$d/amh.conf"
expect fail "path-refs: a bare name whose file was deleted but is still in the index" "$d" path-refs.sh "no file by that name"

# The hollow states, where the guard's own listing tells it nothing and the answer used to be
# indistinguishable from a verdict about the prose. SIX behaviours, six cases below, because a
# suite that covers four of them reads exactly like one that covers all six (DC-025): the tree
# listing failing (i, iv) and coming back empty (ii); the markdown listing failing (v) and
# coming back empty (iii); every listed file being excluded after the fact (vi); and the `if
# [ -e ]` in the basename loop that keeps a deleted last-sorted path from posing as a failed
# listing (vii). Each asserts the DISCRIMINATING sentence, never the shared `checked NOTHING`,
# which every one of them would satisfy.
#
# Note which hollow state a uniformly failing listing lands on: the GREEN one. Both calls fail,
# the loop never runs, and the guard used to print `0 path reference(s) resolve`. The false
# failure that started this — a real run reporting `session-start.sh`, a file that exists, as
# cited nowhere — needs the tree listing to come back short while the markdown one succeeds.
#
# A tree of nothing but the guard itself, for the cases that need a listing this repo's
# snapshot can never produce. Built rather than snapshotted: `git ls-files -c` reports tracked
# files whatever the excludes say, so an empty listing is unreachable from a committed tree.
guard_only_tree() { # guard_only_tree <name> -> prints the path
	local d="$WORK/$1"
	mkdir -p "$d/scripts/guards"
	cp "$ROOT/scripts/guards/path-refs.sh" "$d/scripts/guards/path-refs.sh"
	(cd "$d" && git init -q .)
	printf '%s' "$d"
}

# A `git` that dies part way through ONE listing: plausible output already emitted, then a
# non-zero exit. No tree can be posed into that — a tree yields an empty listing or a complete
# one — so the status checks are reachable only through a shim, and without one they are the
# arms that survive deletion untouched while the emptiness checks cover for them. `which` picks
# the listing, so each status check is demonstrated on its own.
git_dying_shim() { # git_dying_shim <name> <tree|md> -> prints a directory to prepend to PATH
	# Split, not one `local` list: `dir="$WORK/shim-$name"` would expand `$name` before the
	# same statement assigned it, which is D-006 and explodes under `set -u`.
	local name=$1 which=$2
	local dir="$WORK/shim-$name" real pattern
	real=$(command -v git)
	case $which in
	tree) pattern='ls-files' ;;
	md) pattern="'*.md'" ;;
	esac
	mkdir -p "$dir"
	cat >"$dir/git" <<SHIM
#!/usr/bin/env bash
for a in "\$@"; do
	case \$a in
	$pattern) printf 'AGENTS.md\0'; exit 128 ;;
	esac
done
exec $real "\$@"
SHIM
	chmod +x "$dir/git"
	printf '%s' "$dir"
}

# (i) The tree listing FAILS outright. A truncated index is the failure git actually reports —
#     exit 128 with nothing on stdout — and it cannot be satisfied by an enclosing repository
#     the way a deleted `.git` could.
d=$(snapshot refs_listing_failed)
printf 'garbage' >"$d/.git/index"
expect fail "path-refs: a failed tree listing is not a clean sweep" "$d" path-refs.sh \
	"the tree listing FAILED (exit 128)"

# (ii) The tree listing SUCCEEDS and is empty: no tracked file, and the working tree excluded.
#      `.git/info/exclude` rather than a `.gitignore` only to keep the tree file-free — a
#      `.gitignore` matching `*` excludes itself too and yields the same empty listing.
d=$(guard_only_tree refs_listing_empty)
printf '*\n' >"$d/.git/info/exclude"
expect fail "path-refs: a tree listing that came back empty is not a clean sweep" "$d" path-refs.sh \
	"the tree listing named no file at all"

# (iii) The tree listing is fine and the MARKDOWN listing is empty — the case the check on
#       `basenames` alone would never reach, and the one that made the guard print a green
#       count over a scan of no documents at all.
d=$(guard_only_tree refs_no_markdown)
(cd "$d" && git add -A && git commit -qm no-markdown)
expect fail "path-refs: a tree with no markdown in it is not a clean sweep" "$d" path-refs.sh \
	"the markdown listing named no file at all"

# (iv) The tree listing fails AFTER emitting a plausible path, so `basenames` is non-empty and
#      only the status check can catch it. Delete `[ "$rc" -eq 0 ] || listing_failed tree` and
#      this is the case that reddens; (i) is not, because an empty listing catches that one.
d=$(snapshot refs_tree_status)
EXPECT_PATH_PREFIX=$(git_dying_shim tree_status tree)
expect fail "path-refs: a tree listing that dies mid-stream is not a clean sweep" "$d" path-refs.sh \
	"the tree listing FAILED (exit 128)"
EXPECT_PATH_PREFIX=

# (v) The same for the markdown listing: the tree call is let through, so the file is non-empty
#     and its `-s` test passes. Only the markdown status check is left to catch it.
d=$(snapshot refs_md_status)
EXPECT_PATH_PREFIX=$(git_dying_shim md_status md)
expect fail "path-refs: a markdown listing that dies mid-stream is not a clean sweep" "$d" path-refs.sh \
	"the markdown listing FAILED (exit 128)"
EXPECT_PATH_PREFIX=

# (vi) A listing that is non-empty and wholly excluded. `shipped-citations.sh` refuses this
#      AFTER its exclusions for the reason it states — a renamed directory looks exactly like a
#      clean sweep — and this guard refused it only before them, so a tree whose every markdown
#      file sits under `harness/templates/` scanned nothing and reported green.
d=$(guard_only_tree refs_all_excluded)
mkdir -p "$d/harness/templates"
# shellcheck disable=SC2016 # literal backticks: same fixture form as above.
printf 'See `docs/NOTHING_HERE.md`.\n' >"$d/harness/templates/adopter.md"
(cd "$d" && git add -A && git commit -qm excluded-only)
expect fail "path-refs: a listing whose every file is excluded is not a clean sweep" "$d" path-refs.sh \
	"are outside the scan"

# (vii) The `if [ -e "$p" ]` in the basename loop, which the tree status check turned into
#       load-bearing code: under `pipefail` the older `[ -e "$p" ] && printf` form returns the
#       TEST's status, so a last-sorted path that no longer exists reported the whole listing as
#       failed — a false alarm that also swallows whatever real finding the run had. The file is
#       constructed rather than borrowed from the tree, because a fixture that depends on which
#       real file happens to sort last stops testing this, silently, the day another one does.
d=$(snapshot refs_last_path_deleted)
printf 'x\n' >"$d/zzz-last-in-listing.txt"
(cd "$d" && git add zzz-last-in-listing.txt && git commit -qm zzz)
rm "$d/zzz-last-in-listing.txt"
expect pass "path-refs: a deleted last-sorted path is not a failed listing" "$d" path-refs.sh

# (viii) The bare-name lookup must not be a PIPE. `grep -q` exits on its first match, and a
#        writer with bytes still pending then takes EPIPE; under `pipefail` that turns a
#        successful match into a non-zero pipeline, and the guard reports a file that exists
#        as cited nowhere. It reached CI as a macOS run failing on `AGENTS.md` while every
#        Linux run of the same commit stayed green (DC-034).
#
#        This case is SIZE-BUILT rather than shim-built, and the size is the whole trick: a
#        single write into a pipe that has room never notices the reader leaving, so the
#        real tree's ~1 KB basename list cannot reproduce this on a host with a 64 KB pipe
#        buffer no matter how the fixture is posed. Padding the listing past that buffer
#        forces the writer to block, which is what lets `grep -q` exit first. The cited name
#        sorts to the very front so the match happens as early as possible, leaving the most
#        pending. Against the piped form this case fails; against the here-string it passes,
#        and the padding is what makes that difference exist at all on this platform.
#
#        The padding is `*.txt` and NOT `*.md`, because only the BASENAME listing has to be
#        long: the markdown loop opens and greps every file it is given, so `*.md` padding
#        bought the identical verdict while dragging 800 empty documents through two greps
#        apiece — 10.9s against 0.13s, which was 23% of this whole suite. Measured both ways
#        against both forms of the lookup before the change: `*.txt` still fails against the
#        piped form, which is the only property the padding owes.
#
#        The pass verdict carries a message substring, because a bare `expect pass` here goes
#        vacuous in silence: if the padding ever stops clearing the pipe buffer the case is
#        green against both forms and says nothing. The substring pins what the guard
#        actually resolved — one citation across the two markdown files, the pad excluded —
#        so a fixture that stopped exercising the lookup fails instead of passing quietly.
d=$(guard_only_tree refs_early_match_long_listing)
mkdir -p "$d/pad"
i=0
while [ "$i" -lt 800 ]; do
	: >"$d/pad/$(printf 'p%0100d' "$i").txt"
	i=$((i + 1))
done
: >"$d/AAA-first-in-listing.md"
# shellcheck disable=SC2016 # the backticks are the fixture: the guard reads a markdown
# code span, so single quotes are required here.
printf 'cites `AAA-first-in-listing.md`\n' >"$d/doc.md"
expect pass "path-refs: an early match on a long listing is not a missing file" "$d" path-refs.sh \
	'1 path reference(s) resolve across 2 file(s)'

# (ix) A markdown file the guard cannot READ. The listing names untracked files on purpose, as
#      the secret scan's does, and Claude Code's sandbox puts unreadable placeholders in the
#      tree — `.claude/loop.md` among them — which every sandboxed ladder run then failed on
#      (DD-088). Outside the sandbox the same file was worse than a failure: each grep wrote
#      `Permission denied` to stderr and the guard printed its green count over a file it never
#      read. So an untracked file that cannot be read is skipped and NAMED, because a session
#      that cannot read a file cannot commit it either, while a tracked one is a failure: it is
#      in the tree being verified, and nothing about it was checked. `chmod 000` is the only
#      portable way to pose the state, and root reads through it, so a root run skips these
#      cases aloud rather than passing them over a file that was readable after all.
d=$(snapshot refs_unreadable_untracked)
mkdir -p "$d/.claude"
# shellcheck disable=SC2016 # literal backticks: a broken citation the skip must not judge.
printf 'See `docs/NOTHING_HERE.md`.\n' >"$d/.claude/loop.md"
chmod 000 "$d/.claude/loop.md"
if cat "$d/.claude/loop.md" >/dev/null 2>&1; then
	printf '  SKIP 3 path-refs unreadable-file case(s): this user reads a mode-000 file, so the state cannot be posed\n' >&2
else
	expect pass "path-refs: an untracked file it cannot read is skipped and named" "$d" path-refs.sh \
		'1 untracked file(s) could not be read and were not scanned: .claude/loop.md'
	chmod 644 "$d/.claude/loop.md"
	d=$(snapshot refs_unreadable_tracked)
	printf 'Nothing cited here.\n' >"$d/readable-then-not.md"
	(cd "$d" && git add readable-then-not.md && git commit -qm tracked)
	chmod 000 "$d/readable-then-not.md"
	expect fail "path-refs: a tracked file it cannot read is a failure" "$d" path-refs.sh \
		'could not read tracked file readable-then-not.md'
	chmod 644 "$d/readable-then-not.md"
	# Whether a file is tracked is asked without a pathspec. A `:(literal)` pathspec is read as
	# part of the NAME under GIT_LITERAL_PATHSPECS=1, so the lookup missed and a tracked file was
	# skipped as untracked. The same variable turns the listing's `'*.md'` into a literal name,
	# which a directory called `*.md` then matches: that is how the case reaches the lookup.
	d=$(guard_only_tree refs_unreadable_tracked_literal_pathspecs)
	mkdir -p "$d/*.md"
	printf 'Nothing cited.\n' >"$d/*.md/good.md"
	printf 'Nothing cited.\n' >"$d/*.md/hidden.md"
	(cd "$d" && git add -A && git commit -qm literal)
	chmod 000 "$d/*.md/hidden.md"
	GIT_LITERAL_PATHSPECS=1 expect fail "path-refs: literal pathspecs cannot pass a tracked file off as untracked" \
		"$d" path-refs.sh 'could not read tracked file *.md/hidden.md'
	chmod 644 "$d/*.md/hidden.md"
fi

# --- scripts/bootstrap.sh ----------------------------------------------------
# Not a guard, so it gets its own runner rather than `expect`. It is repo-local for the
# same reason the guards above are: session-start.sh is the shipped, agent-neutral boot
# sequence, and this is the hook it leaves for whatever toolchain the repo happens to
# need. That makes this file its only possible fixture home.
#
# Every case here runs OFFLINE, by construction. The download goes through a `file://`
# URL at a tarball this suite builds, and the binary inside it is a five-line shell
# script — not a copy of the real shellcheck, which would make the fixtures depend on
# the very tool bootstrap.sh exists to install (D-024: a fixture must satisfy its
# predicate by construction, never usually).

# A PATH with no shellcheck on it. Without one, CI — which apt-installs shellcheck to
# /usr/bin — would take bootstrap's already-present fast path in every case below and the
# download half would be tested by nothing, green.
#
# It is CONSTRUCTED, one directory of symlinks to the tools bootstrap.sh actually uses,
# and never `shellcheck`. The obvious form is to subtract instead — walk $PATH and drop
# any directory holding a shellcheck — and it is wrong for a reason worth recording: on
# CI that deletes /usr/bin, and /bin with it (a symlink to usr/bin), so the surviving
# PATH has no bash, curl, tar, git or grep and every case here dies at exit 127. It
# passes on a machine where shellcheck happens to live somewhere uninteresting, which is
# not a property of the fixture at all — it is a property of the box.
bs_shim() { # bs_shim <dir> <tool>... — a directory holding exactly these tools
	local dir=$1 t p
	shift
	mkdir -p "$dir"
	for t in "$@"; do
		p=$(command -v "$t" 2>/dev/null) || continue
		[ -n "$p" ] && ln -sf "$p" "$dir/$t"
	done
}
BS_PATH="$WORK/bs_shim"
bs_shim "$BS_PATH" bash sh env curl tar xz mktemp find grep sed chmod cp mv rm mkdir dirname cat git
# The same set minus curl. `curl` is NOT in the harness's baseline toolchain (AGENTS.md
# names bash, git and coreutils), so bootstrap.sh treats its absence as a supported,
# non-fatal outcome — and that branch deserves a fixture more than it deserves an
# assumption.
BS_PATH_NOCURL="$WORK/bs_shim_nocurl"
bs_shim "$BS_PATH_NOCURL" bash sh env tar xz mktemp find grep sed chmod cp mv rm mkdir dirname cat git

bs_tarball() { # bs_tarball <absolute-out.tar.xz> <script-body>
	local out=$1 body=$2 t
	t=$(mktemp -d) || return 1
	mkdir -p "$t/shellcheck-stable"
	printf '%s' "$body" >"$t/shellcheck-stable/shellcheck"
	chmod +x "$t/shellcheck-stable/shellcheck"
	(cd "$t" && tar -cJf "$out" shellcheck-stable)
	rm -rf "$t"
}

BS_OUT=''
BS_RC=0
bs_env_run() { # bs_env_run <repo-dir> <home> <url> <path> [VAR=VAL...]
	local d=$1 home=$2 url=$3 path=$4
	shift 4
	BS_OUT=$(env HOME="$home" PATH="$path" AMH_SHELLCHECK_URL="$url" "$@" bash "$d/scripts/bootstrap.sh" 2>&1)
	BS_RC=$?
}
bs_run() { bs_env_run "$1" "$2" "$3" "$BS_PATH"; }

bs_expect() { # bs_expect <pass|fail> <name> <message-substring>
	local want=$1 name=$2 want_msg=$3
	if [ "$want" = pass ] && [ "$BS_RC" -ne 0 ]; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — expected exit 0, got %d\n%s\n' "$name" "$BS_RC" "$BS_OUT" >&2
	elif [ "$want" = fail ] && [ "$BS_RC" -eq 0 ]; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — expected a non-zero exit, got 0\n%s\n' "$name" "$BS_OUT" >&2
	elif ! grep -qF "$want_msg" <<<"$BS_OUT"; then
		FAILED=$((FAILED + 1))
		printf '  FAIL %s — verdict right but the output never mentioned %s\n%s\n' "$name" "$want_msg" "$BS_OUT" >&2
	else
		PASSED=$((PASSED + 1))
	fi
}

bs_check() { # bs_check <name> <description> <test-expression...>
	local name=$1
	shift
	if "$@"; then
		PASSED=$((PASSED + 1))
	else
		FAILED=$((FAILED + 1))
		printf '  FAIL %s\n' "$name" >&2
	fi
}

d=$(snapshot bootstrap)
# shellcheck disable=SC2016 # scoped to this one call: the body is a script this suite
# WRITES, so `$1` must survive into the file and be expanded by the fixture binary when
# bootstrap.sh runs it — expanding it here would delete what is on trial.
bs_tarball "$d/good.tar.xz" '#!/bin/sh
[ "$1" = --version ] && printf "version: 0.0.0-fixture\n"
exit 0
'
# The silent-skip class in its purest form: a "binary" that installs, runs and exits 0
# while being nothing at all. `command -v` is satisfied, an exit-status check is
# satisfied, and the ladder's lint rung would print skip forever.
bs_tarball "$d/mute.tar.xz" '#!/bin/sh
exit 0
'

# The install cases need curl, and curl is outside the baseline toolchain. Gated rather
# than assumed — and gated LOUDLY, with the count of what was skipped, because a suite
# that quietly runs four fewer cases on some machines is the same defect as a guard that
# quietly checks nothing. The curl-free branch below runs either way.
if [ -e "$BS_PATH/curl" ]; then
	h="$WORK/bs_home_ok"
	mkdir -p "$h"
	bs_run "$d" "$h" "file://$d/good.tar.xz"
	bs_expect pass "bootstrap: a good download installs shellcheck" "installed at"
	bs_check "bootstrap: the installed binary is the one later runs resolve" \
		test -x "$h/.local/bin/shellcheck"
	bs_check "bootstrap: the PATH block reaches the shells the session opens" \
		grep -qF 'AMH toolchain bootstrap' "$h/.bashrc"

	# Second run against a URL that cannot resolve: passing PROVES no download was
	# attempted, which is what "idempotent and fast when shellcheck is already present"
	# means operationally. The marker count proves the ~/.bashrc block is written once,
	# not once per session — a container that boots twenty sessions must not end with
	# twenty blocks.
	bs_run "$d" "$h" "file://$d/does-not-exist.tar.xz"
	bs_expect pass "bootstrap: a second run downloads nothing" "already installed"
	bs_check "bootstrap: the PATH block is appended exactly once" \
		test "$(grep -c 'AMH toolchain bootstrap' "$h/.bashrc")" = 1

	h="$WORK/bs_home_mute"
	mkdir -p "$h"
	bs_run "$d" "$h" "file://$d/mute.tar.xz"
	bs_expect fail "bootstrap: a binary that exits 0 without being shellcheck is rejected" "install FAILED"
	bs_check "bootstrap: a rejected binary is not left behind for the next run to trust" \
		test ! -e "$h/.local/bin/shellcheck"

	h="$WORK/bs_home_nonet"
	mkdir -p "$h"
	bs_run "$d" "$h" "file://$d/no-such-file.tar.xz"
	bs_expect fail "bootstrap: an unfetchable URL is loud" "install FAILED"
else
	printf '  SKIP 6 bootstrap install case(s): curl is not on this machine, and the install path cannot run without it\n' >&2
fi

# manifest-drift with no hashing tool on PATH. The shim above holds a fixed tool list and
# never a hasher, so this is the one condition under which the guard's rebuild cannot happen —
# and it must say THAT rather than reporting a stale manifest, which is what a diff against a
# generator that produced nothing looks like. Placed here because BS_PATH is built above.
out=$(cd "$base" && env PATH="$BS_PATH" bash scripts/guards/manifest-drift.sh 2>&1)
rc=$?
if [ "$rc" -ne 0 ] && grep -qF 'this guard checked NOTHING' <<<"$out"; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL manifest-drift: a missing hasher is named, not reported as drift — rc=%s\n%s\n' "$rc" "$out" >&2
fi

# build-manifest.sh with a hasher that FAILS, which is a different condition from having none.
# Substituted straight into printf's arguments, a failed digest cost nothing: the run exited 0
# with empty hashes in --stdout mode, and in write mode replaced both committed manifests with
# them. A shim that exits 1 and prints nothing stands in for the broken tool. Both modes must
# fail, the write mode must say why, and the committed pair must be byte-for-byte unchanged.
bm_shim="$WORK/bm_failing_hasher"
mkdir -p "$bm_shim"
printf '#!/bin/sh\nexit 1\n' >"$bm_shim/sha256sum"
chmod +x "$bm_shim/sha256sum"
dm=$(snapshot build_manifest_failing_hasher)
bm_before=$(cat "$dm/scripts/MANIFEST.sha256" "$dm/harness/templates/scripts/MANIFEST.sha256")
(cd "$dm" && PATH="$bm_shim:$PATH" scripts/build-manifest.sh --stdout >/dev/null 2>&1)
bm_rc_stdout=$?
out=$(cd "$dm" && PATH="$bm_shim:$PATH" scripts/build-manifest.sh 2>&1)
bm_rc_write=$?
bm_after=$(cat "$dm/scripts/MANIFEST.sha256" "$dm/harness/templates/scripts/MANIFEST.sha256")
if [ "$bm_rc_stdout" -ne 0 ] && [ "$bm_rc_write" -ne 0 ] && [ "$bm_before" = "$bm_after" ] &&
	grep -qF 'produced no sha256 digest' <<<"$out"; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL build-manifest: a failing hasher fails both modes and writes nothing — stdout rc=%s, write rc=%s\n%s\n' \
		"$bm_rc_stdout" "$bm_rc_write" "$out" >&2
fi

# build-manifest.sh under a locale whose collation is not byte order. Bash sorts a glob by
# the host's LC_COLLATE, and en_US.UTF-8 ignores `-` at its first level, so `redact.sh` comes
# before `redact-tool-output.sh` there and after it in C: the generator wrote a different
# manifest on such a host, and manifest-drift.sh failed a clean tree as hand-edited. Measured
# on an Antigravity Remote Agents VM whose default is LC_ALL=en_US.UTF-8. The case can run
# only where such a locale is installed, so it is posed, not assumed: a candidate counts only
# if it actually orders the two real template names differently from C, and with none the
# case is SKIPPED and says so. LOCPATH, when set, reaches the locale lookup like any other.
# shellcheck disable=SC2016 # the $1 belongs to the child bash, which must expand it itself.
bm_coll_order() { # <locale> -> the two names, in that locale's glob order
	LC_ALL=$1 bash -c 'cd -- "$1" && printf "%s\n" redact*.sh' _ "$base/harness/templates/scripts" 2>/dev/null
}
# The probe needs both names. With one renamed or gone it would match no locale anywhere, CI
# included, and the skip below would blame the locale: that is a broken fixture, so it fails.
bm_locale=
if [ "$(bm_coll_order C | LC_ALL=C sort)" != "$(printf '%s\n' redact-tool-output.sh redact.sh)" ]; then
	FAILED=$((FAILED + 1))
	printf '  FAIL build-manifest locale case: its probe needs redact.sh and redact-tool-output.sh among the templates — got:\n%s\n' \
		"$(bm_coll_order C)" >&2
	bm_locale=-
fi
for l in en_US.UTF-8 en_US.utf8 en_GB.UTF-8 en_GB.utf8 de_DE.UTF-8 de_DE.utf8; do
	[ "$bm_locale" = - ] && break
	if [ "$(bm_coll_order "$l")" != "$(bm_coll_order C)" ]; then
		bm_locale=$l
		break
	fi
done
if [ "$bm_locale" = - ]; then
	: # failed above
elif [ -n "$bm_locale" ]; then
	out=$(cd "$base" && LC_ALL=$bm_locale bash scripts/guards/manifest-drift.sh 2>&1)
	rc=$?
	if [ "$rc" -eq 0 ]; then
		PASSED=$((PASSED + 1))
	else
		FAILED=$((FAILED + 1))
		printf '  FAIL manifest-drift: a clean tree passes under LC_ALL=%s, whose collation is not byte order — rc=%s\n%s\n' \
			"$bm_locale" "$rc" "$out" >&2
	fi
else
	printf '  SKIP 1 build-manifest locale case: no installed locale here collates a hyphen apart from byte order\n' >&2
fi

# config-schema with no `comm` on PATH — the same hollow-green shape, and the one its own
# review found: with the comparison unable to run, the difference is empty and the guard
# would otherwise print an affirmative line claiming 22 keys were checked. The shim's fixed
# tool list has no `comm`, so this is the condition, not a simulation of it.
out=$(cd "$base" && env PATH="$BS_PATH" bash scripts/guards/config-schema.sh 2>&1)
rc=$?
if [ "$rc" -ne 0 ] && grep -qF 'checked NOTHING' <<<"$out"; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL config-schema: a missing comm is named, not reported as agreement — rc=%s\n%s\n' "$rc" "$out" >&2
fi

# An example file that yields no keys at all. Emptied, renamed, or restyled so the pattern
# stops matching, it compares nothing against nothing and calls it agreement — the exact
# zero-extraction case version-lockstep.sh already refuses.
d=$(snapshot config_schema_empty_example)
: >"$d/harness/templates/amh.conf.example"
expect fail "config-schema: an example with no keys is a broken guard, not a pass" "$d" \
	config-schema.sh "the guard pattern and the file have diverged"

h="$WORK/bs_home_nocurl"
mkdir -p "$h"
bs_env_run "$d" "$h" "file://$d/good.tar.xz" "$BS_PATH_NOCURL"
bs_expect fail "bootstrap: no curl is a loud, non-fatal outcome" "curl is not available"

# --- the P14 warm-up ---------------------------------------------------------
# Uncovered entirely until these: `snapshot` creates no remote, so every case above takes
# warm_up's early return and replacing the whole function with `:` left the suite green.
# Each case here installs a working fixture shellcheck into $HOME first, so bootstrap
# takes the fast path and the warm-up is the only thing under test.
bs_ready_home() { # bs_ready_home <home>
	mkdir -p "$1/.local/bin"
	# shellcheck disable=SC2016 # scoped to this printf: `$1` belongs to the script being
	# written, not to this function.
	printf '%s\n' '#!/bin/sh' '[ "$1" = --version ] && printf "version: 0.0.0-fixture\n"' 'exit 0' \
		>"$1/.local/bin/shellcheck"
	chmod +x "$1/.local/bin/shellcheck"
}

h="$WORK/bs_home_warm_noremote"
bs_ready_home "$h"
bs_run "$d" "$h" "file://$d/good.tar.xz"
bs_expect pass "warm-up: a repo with no origin says so instead of going quiet" "no 'origin' remote"

# A bare remote on the local filesystem, so the fetch is real but never touches a network.
bs_remote="$WORK/bs_remote.git"
git init -q --bare "$bs_remote"
dw=$(snapshot bootstrap_warm)
bs_branch=$(sed -n 's/^DEFAULT_BRANCH=//p' "$dw/amh.conf")
(
	cd "$dw" || exit 1
	git remote add origin "$bs_remote"
	git push -q origin "HEAD:refs/heads/$bs_branch"
	# The push creates the tracking ref; delete it, so its REAPPEARANCE is the evidence
	# that the warm-up ran rather than something the fixture set up itself.
	git update-ref -d "refs/remotes/origin/$bs_branch" 2>/dev/null
)

bs_no_ref() { # bs_no_ref <dir> <ref>
	! (cd "$1" && git rev-parse --verify --quiet "$2" >/dev/null 2>&1)
}

# A bounded WAIT, not a probabilistic predicate — the distinction D-024 turns on. The
# remote is a bare repository on this filesystem holding one commit, so the only thing
# being waited for is a `git fetch` process starting and exiting; there is no draw, no
# distribution and no tail. The ceiling exists so a hung fetch fails LOUDLY instead of
# hanging the suite, and it is three orders of magnitude past what a local fetch costs.
bs_await_ref() { # bs_await_ref <dir> <ref>
	local i=0
	while [ "$i" -lt 600 ]; do
		(cd "$1" && git rev-parse --verify --quiet "$2" >/dev/null 2>&1) && return 0
		sleep 0.1
		i=$((i + 1))
	done
	return 1
}

# An unwritable log directory. The first draft opened the log inside the background job's
# redirection, so this case printed a line announcing a fetch that had never started.
h="$WORK/bs_home_warm_nolog"
bs_ready_home "$h"
bs_env_run "$dw" "$h" "file://$d/good.tar.xz" "$BS_PATH" TMPDIR="$WORK/no/such/dir"
bs_expect pass "warm-up: an unwritable log is reported, not papered over" "was NOT started"
bs_check "warm-up: and no fetch is claimed when none was started" \
	bs_no_ref "$dw" "refs/remotes/origin/$bs_branch"

h="$WORK/bs_home_warm_ok"
bs_ready_home "$h"
bs_env_run "$dw" "$h" "file://$d/good.tar.xz" "$BS_PATH"
bs_expect pass "warm-up: an origin remote is fetched in the background" "in the background"
bs_check "warm-up: and the ref the poison-token guard needs actually lands" \
	bs_await_ref "$dw" "refs/remotes/origin/$bs_branch"

# A single-branch clone's refspec maps only its own branch, and a bare `git fetch origin
# <default>` then exits 0 and lands nothing — the case above cannot see that, because
# `git remote add` configures the wide refspec. Narrow it the way `git clone --single-branch`
# does, delete the ref again, and require the warm-up to land it anyway.
git -C "$dw" config remote.origin.fetch "+refs/heads/elsewhere:refs/remotes/origin/elsewhere"
git -C "$dw" update-ref -d "refs/remotes/origin/$bs_branch"
h="$WORK/bs_home_warm_single_branch"
bs_ready_home "$h"
bs_env_run "$dw" "$h" "file://$d/good.tar.xz" "$BS_PATH"
bs_check "warm-up: the ref lands in a single-branch clone too" \
	bs_await_ref "$dw" "refs/remotes/origin/$bs_branch"

# --- scripts/verify.sh: its stages run concurrently (DD-127) ------------------
# Concurrency may change when a stage runs, never which stages run, what they print or in what
# order. Each case runs a copy of verify.sh in a tree whose five stages are stubs: a stub logs
# `start <key>` and `end <key>` to VS_LOG, prints one line, and sleeps, waits or exits as its
# VS_* variables say. Every wait is a bounded one on a line another stub writes (D-024), so an
# order a case relies on is made, never hoped for; the ceiling is only reached when it fails.
VS_KEYS='shellcheck shipped local conformance e2e'
vs_tree() { # vs_tree <name> -> prints the path of a tree holding verify.sh and five stub stages
	local d="$WORK/$1" key path
	mkdir -p "$d/scripts/tests" "$d/conformance" "$d/bin"
	cp "$ROOT/scripts/verify.sh" "$d/scripts/verify.sh"
	for key in $VS_KEYS; do
		case $key in
		shellcheck) path=bin/shellcheck ;;
		shipped) path=scripts/test-ladder-guards.sh ;;
		local) path=scripts/tests/local-guards.sh ;;
		conformance) path=conformance/selftest.sh ;;
		e2e) path=scripts/tests/test-init-e2e.sh ;;
		esac
		# shellcheck disable=SC2016 # the stub's own text: nothing here is for this shell.
		printf '%s\n' '#!/usr/bin/env bash' "k=$key" \
			'v=VS_RC_$k; rc=${!v:-0}' 'v=VS_SLEEP_$k; nap=${!v:-0}' 'v=VS_AWAIT_$k; await=${!v:-}' \
			'printf "start %s\n" "$k" >>"$VS_LOG"' \
			'printf "stub %s output\n" "$k"' \
			'[ "$nap" = 0 ] || sleep "$nap"' \
			'starts() { grep -c "^start " "$VS_LOG"; }' \
			'i=0' \
			'while { [ -n "$await" ] && ! grep -qx "end $await" "$VS_LOG"; } ||' \
			'	{ [ -n "${VS_STARTS:-}" ] && [ "$(starts)" -lt "$VS_STARTS" ]; }; do' \
			'	[ "$i" -lt 200 ] || { printf "timeout %s\n" "$k" >>"$VS_LOG"; break; }' \
			'	sleep 0.1; i=$((i + 1))' \
			'done' \
			'printf "end %s\n" "$k" >>"$VS_LOG"' \
			'[ "$rc" != vanish ] || { kill -KILL "$PPID"; exit 0; }' \
			'exit "$rc"' >"$d/$path"
		chmod +x "$d/$path"
	done
	git -C "$d" init -q
	printf '%s' "$d"
}
vs_run() { # vs_run <tree> [VAR=VALUE...] -> sets VS_OUT and VS_RC
	local d=$1
	shift
	: >"$d/log"
	VS_OUT=$(cd "$d" && env PATH="$d/bin:$PATH" VS_LOG="$d/log" "$@" bash scripts/verify.sh 2>&1)
	VS_RC=$?
}
vs_peak() { # vs_peak <log> -> the most stages the log shows running at once
	awk '/^start /{n++; if (n > m) m = n} /^end /{n--} END{print m + 0}' "$1"
}
# The headers and stub lines of a run, in the order printed, elapsed seconds dropped.
vs_layout() { grep -E '^   · |^stub ' <<<"$VS_OUT" | grep -v '^   · parse check' | sed -E 's/ \([0-9]+ s\)$//'; }
VS_LAYOUT='   · shellcheck
stub shellcheck output
   · shipped guard fixture suite
stub shipped output
   · repo-local guard fixture suite
stub local output
   · conformance evaluator self-test
stub conformance output
   · instantiation end-to-end
stub e2e output'

# One stage fails while the other four pass: the set fails, and the failing stage is named with
# its status under its own header while the others still run and print.
d=$(vs_tree vs_one_fails)
vs_run "$d" AMH_JOBS=5 VS_RC_local=3
if [ "$VS_RC" -ne 0 ] &&
	grep -qxF '     FAIL scripts/tests/local-guards.sh exited with status 3' <<<"$VS_OUT" &&
	[ "$(grep -c '^     FAIL' <<<"$VS_OUT")" -eq 1 ] &&
	grep -qxF '   verification set: 1 failure(s)' <<<"$VS_OUT" &&
	[ "$(vs_layout)" = "$VS_LAYOUT" ]; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL verify.sh: one failing stage fails the set and is named — rc=%s\n%s\n' "$VS_RC" "$VS_OUT" >&2
fi

# The stages finish in reverse order, each waiting for the next one's end, and still print in
# the fixed order, each header carrying its elapsed seconds. The log shows the reversal
# happened: a run that never reversed anything has not tested the order.
d=$(vs_tree vs_order)
vs_run "$d" AMH_JOBS=5 VS_AWAIT_shellcheck=shipped VS_AWAIT_shipped=local VS_AWAIT_local=conformance \
	VS_AWAIT_conformance=e2e
if [ "$VS_RC" -eq 0 ] &&
	[ "$(grep '^end ' "$d/log" | tr '\n' ' ')" = 'end e2e end conformance end local end shipped end shellcheck ' ] &&
	! grep -q '^timeout ' "$d/log" &&
	[ "$(vs_layout)" = "$VS_LAYOUT" ] &&
	[ "$(grep -cE '^   · [a-z].* \([0-9]+ s\)$' <<<"$VS_OUT")" -eq 5 ] &&
	grep -qxF '   verification set: clean' <<<"$VS_OUT"; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL verify.sh: stages print in the fixed order whatever order they finish in — rc=%s\n%s\n%s\n' \
		"$VS_RC" "$VS_OUT" "$(cat "$d/log")" >&2
fi

# AMH_JOBS=1 runs the stages one after another, in the fixed order; AMH_JOBS=2 runs two at once
# and never three. The first stage of the pair waits for a second one to start.
d=$(vs_tree vs_jobs)
vs_run "$d" AMH_JOBS=1 VS_SLEEP_shellcheck=0.2 VS_SLEEP_shipped=0.2 VS_SLEEP_local=0.2 \
	VS_SLEEP_conformance=0.2 VS_SLEEP_e2e=0.2
serial_log=$(cat "$d/log")
serial_out=$VS_OUT
serial_rc=$VS_RC
vs_run "$d" AMH_JOBS=2 VS_STARTS=2 VS_SLEEP_shellcheck=0.2 VS_SLEEP_shipped=0.2 VS_SLEEP_local=0.2 \
	VS_SLEEP_conformance=0.2 VS_SLEEP_e2e=0.2
if [ "$serial_rc" -eq 0 ] &&
	[ "$serial_log" = "$(for key in $VS_KEYS; do printf 'start %s\nend %s\n' "$key" "$key"; done)" ] &&
	[ "$VS_RC" -eq 0 ] && ! grep -q '^timeout ' "$d/log" && [ "$(vs_peak "$d/log")" -eq 2 ]; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL verify.sh: AMH_JOBS=1 runs the stages one after another, AMH_JOBS=2 two at a time\n%s\n%s\n%s\n%s\n' \
		"$serial_out" "$serial_log" "$VS_OUT" "$(cat "$d/log")" >&2
fi

# A stage whose runner dies before it reports — the stub kills the subshell that would record
# its status — fails the set and is named, while the others still run and print.
d=$(vs_tree vs_vanish)
vs_run "$d" AMH_JOBS=5 VS_RC_conformance=vanish
if [ "$VS_RC" -ne 0 ] &&
	grep -qE '^     FAIL conformance/selftest\.sh never reported' <<<"$VS_OUT" &&
	[ "$(grep -c '^     FAIL' <<<"$VS_OUT")" -eq 1 ] &&
	grep -qxF '   verification set: 1 failure(s)' <<<"$VS_OUT" &&
	[ "$(vs_layout)" = "$VS_LAYOUT" ]; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL verify.sh: a stage that never reports fails the set and is named — rc=%s\n%s\n' "$VS_RC" "$VS_OUT" >&2
fi

# No scratch directory for the held output: the stages run serially, say so, and still all run,
# and the serial path, which AMH_JOBS=1 takes too, still fails the set on a failing stage.
d=$(vs_tree vs_no_scratch)
vs_run "$d" AMH_JOBS=5 VS_RC_local=3 PATH="$(mktemp_fails_shim vs):$d/bin:$PATH"
if [ "$VS_RC" -ne 0 ] &&
	grep -qF 'no scratch directory' <<<"$VS_OUT" &&
	grep -qxF '     FAIL scripts/tests/local-guards.sh exited with status 3' <<<"$VS_OUT" &&
	[ "$(grep -c '^     FAIL' <<<"$VS_OUT")" -eq 1 ] &&
	grep -qxF '   verification set: 1 failure(s)' <<<"$VS_OUT" &&
	[ "$(cat "$d/log")" = "$(for key in $VS_KEYS; do printf 'start %s\nend %s\n' "$key" "$key"; done)" ] &&
	[ "$(vs_layout)" = "$VS_LAYOUT" ]; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
	printf '  FAIL verify.sh: no scratch directory runs the stages serially, says so, and fails on a failing stage — rc=%s\n%s\n' "$VS_RC" "$VS_OUT" >&2
fi

# CI with no shellcheck on PATH fails the set, named, on the serial path and the concurrent one;
# the other four stages still run. The PATH is built from bs_shim's links, so no real shellcheck
# is on it wherever the host keeps one.
d=$(vs_tree vs_ci_no_shellcheck)
rm -f "$d/bin/shellcheck"
bs_shim "$WORK/vs_no_shellcheck" bash sh env git sort sed getconf nproc mktemp rm rmdir cat sleep grep dirname
vs_ci_fails=0
for jobs in 1 5; do
	vs_run "$d" AMH_JOBS=$jobs CI=1 PATH="$d/bin:$WORK/vs_no_shellcheck"
	if [ "$VS_RC" -ne 0 ] &&
		grep -qxF '     FAIL shellcheck is not installed in CI' <<<"$VS_OUT" &&
		[ "$(grep -c '^     FAIL' <<<"$VS_OUT")" -eq 1 ] &&
		[ "$(grep -c '^end ' "$d/log")" -eq 4 ]; then
		:
	else
		vs_ci_fails=1
		printf '  FAIL verify.sh: AMH_JOBS=%s, CI with no shellcheck fails the set and names it — rc=%s\n%s\n' \
			"$jobs" "$VS_RC" "$VS_OUT" >&2
	fi
done
if [ "$vs_ci_fails" -eq 0 ]; then
	PASSED=$((PASSED + 1))
else
	FAILED=$((FAILED + 1))
fi

# --- M6c: two guards stop passing over what they did not read (DD-151) ---------
# Each case below exited 0 against the guards as M6 found them (DD-148): a listing
# that failed or came back empty, a file grep could not read, a volume `git diff HEAD` cannot
# see, and a repository with no commit, all read as "nothing to flag". The plants make a pass a
# false one. Here rather than beside each guard's other cases so the shims above are defined.

one_guard_tree() { # one_guard_tree <name> <guard> -> prints the path of a git repo holding one guard
	local d="$WORK/$1"
	mkdir -p "$d/scripts/guards"
	cp "$ROOT/scripts/guards/$2" "$d/scripts/guards/$2"
	(cd "$d" && git init -q -b main .)
	printf '%s' "$d"
}

# placeholder-integrity: the listing's status. With no `.git`, with a corrupt index, and with a
# git that dies after naming one path, `|| true` read each as a tree with nothing unfilled.
d=$(snapshot ph_m6c_no_git)
rm -rf "$d/.git"
printf '{{%s}}\n' PROJECT_NAME >>"$d/docs/STATE.md"
GIT_CEILING_DIRECTORIES=$WORK expect fail "placeholders: with no repository the listing failed, and it says so" \
	"$d" placeholder-integrity.sh "listing FAILED"

d=$(snapshot ph_m6c_corrupt_index)
printf '{{%s}}\n' PROJECT_NAME >>"$d/docs/STATE.md"
printf 'garbage' >"$d/.git/index"
expect fail "placeholders: a corrupt index fails the listing, not the scan" "$d" placeholder-integrity.sh \
	"the tracked-file listing FAILED (exit 128)"

d=$(snapshot ph_m6c_git_dies)
printf '{{%s}}\n' PROJECT_NAME >>"$d/docs/STATE.md"
EXPECT_PATH_PREFIX=$(git_dying_shim ph_m6c_dies tree)
expect fail "placeholders: a listing that dies after one path is not a clean sweep" "$d" placeholder-integrity.sh \
	"listing FAILED (exit 128)"
EXPECT_PATH_PREFIX=

# Its emptiness: every file it lists is under harness/ or is the guard, and the one live file is
# excluded, so nothing was scanned. The planted slot is what a green line would have passed.
d=$(one_guard_tree ph_m6c_listing_empty placeholder-integrity.sh)
mkdir -p "$d/harness/templates/seed" "$d/docs"
cp "$ROOT/harness/PLACEHOLDERS.md" "$d/harness/PLACEHOLDERS.md"
printf '{{%s}}\n' PROJECT_NAME >"$d/harness/templates/seed/x.md"
printf '{{%s}}\n' PROJECT_NAME >"$d/docs/x.md"
printf 'docs/\n' >"$d/.git/info/exclude"
expect fail "placeholders: a listing with no live file in it is not a clean sweep" "$d" placeholder-integrity.sh \
	"named no readable file outside harness/"

# NUL-separated with quotePath off: a non-ASCII name was listed C-quoted, grep was handed a path
# no file answers to, and its complaint went to /dev/null.
d=$(snapshot ph_m6c_non_ascii)
printf '{{%s}}\n' PROJECT_NAME >"$d/docs/$(printf 'n\303\274-slot.md')"
expect fail "placeholders: a live file with a non-ASCII name is read, not skipped" "$d" placeholder-integrity.sh \
	"unfilled placeholder(s) in live files: docs/"

# A file grep cannot read. `chmod 000` is the only portable way to pose it and root reads
# through it, so a root run skips these aloud, as the path-refs cases do.
d=$(snapshot ph_m6c_unreadable_template)
printf '{{%s}}\n' LOCAL_PLANTED >"$d/harness/templates/seed/planted.md"
chmod 000 "$d/harness/templates/seed/planted.md"
if cat "$d/harness/templates/seed/planted.md" >/dev/null 2>&1; then
	printf '  SKIP 4 placeholder unreadable-file case(s): this user reads a mode-000 file, so the state cannot be posed\n' >&2
else
	expect fail "placeholders: a template grep cannot read fails the guard" "$d" placeholder-integrity.sh \
		"grep could not read every file under harness/templates"
	chmod 644 "$d/harness/templates/seed/planted.md"

	d=$(snapshot ph_m6c_unreadable_doc)
	chmod 000 "$d/harness/PLACEHOLDERS.md"
	expect fail "placeholders: a PLACEHOLDERS.md it cannot read checked nothing, and says so" "$d" \
		placeholder-integrity.sh "could not read the documented names from harness/PLACEHOLDERS.md"
	chmod 644 "$d/harness/PLACEHOLDERS.md"

	d=$(snapshot ph_m6c_unreadable_tracked)
	printf '{{%s}}\n' PROJECT_NAME >"$d/docs/ph-hidden.md"
	(cd "$d" && git add docs/ph-hidden.md && git commit -qm tracked)
	chmod 000 "$d/docs/ph-hidden.md"
	expect fail "placeholders: a tracked live file it cannot read is a failure" "$d" placeholder-integrity.sh \
		"could not read tracked file docs/ph-hidden.md"
	chmod 644 "$d/docs/ph-hidden.md"

	# Untracked, it is skipped and named, as path-refs.sh does it (DD-089): before, it was
	# skipped and the green line said nothing.
	d=$(snapshot ph_m6c_unreadable_untracked)
	printf '{{%s}}\n' PROJECT_NAME >"$d/docs/ph-hidden.md"
	chmod 000 "$d/docs/ph-hidden.md"
	expect pass "placeholders: an untracked file it cannot read is skipped and named" "$d" placeholder-integrity.sh \
		"could not be read and were not checked: docs/ph-hidden.md"
	chmod 644 "$d/docs/ph-hidden.md"
fi

# ledger-append-only: a new volume is untracked until staged, and `git diff HEAD` lists tracked
# paths only, so a rollover's first rows skipped every new-row check.
d=$(snapshot ledger_m6c_untracked_volume)
mkdir -p "$d/docs/plans"
printf '# fixture plan\n' >"$d/docs/plans/fixture-plan.md"
# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
printf '# LEDGER — volume E\n\n- DE-001: **The first row of a new volume.** See `docs/plans/fixture-plan.md`.\n' \
	>"$d/docs/LEDGER_E.md"
expect fail "ledger-append-only: an untracked new volume's rows are checked" "$d" ledger-append-only.sh \
	"new row DE-001 names the plan file 'docs/plans/fixture-plan.md'"

# The same volume while the untracked listing dies after naming a path that is not a volume: the
# listing is read, so only its status check can catch this.
d=$(snapshot ledger_m6c_untracked_listing_dies)
# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
printf '# LEDGER — volume E\n\n- DE-001: **The first row of a new volume.** See `docs/plans/x.md`.\n' \
	>"$d/docs/LEDGER_E.md"
EXPECT_PATH_PREFIX=$(git_dying_shim ledger_m6c_dies tree)
expect fail "ledger-append-only: an untracked listing that fails is not an unchanged ledger" "$d" \
	ledger-append-only.sh "could not list the untracked files"
EXPECT_PATH_PREFIX=

# A failed `git diff`, piped into the filter, read as "no ledger change".
d=$(snapshot ledger_m6c_corrupt_index)
# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
printf -- '- DD-999: **Planted.** See `docs/plans/x.md`.\n' >>"$d/docs/LEDGER_D.md"
printf 'garbage' >"$d/.git/index"
expect fail "ledger-append-only: a failed diff is not an unchanged ledger" "$d" ledger-append-only.sh \
	"could not list the changes against HEAD"

# The filter compares LEDGER_DIR as configured; it hard-coded `docs/`.
d=$(one_guard_tree ledger_m6c_ledger_dir ledger-append-only.sh)
mkdir -p "$d/notes"
printf 'LEDGER_DIR=notes\n' >"$d/amh.conf"
printf '# LEDGER\n\n- D-001: **First.** A row.\n' >"$d/notes/LEDGER.md"
(cd "$d" && git add -A && git commit -qm ledger)
# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
printf -- '- D-002: **Second.** See `docs/plans/x.md`.\n' >>"$d/notes/LEDGER.md"
expect fail "ledger-append-only: a ledger outside docs/ is still seen to change" "$d" ledger-append-only.sh \
	"new row D-002 names the plan file 'docs/plans/x.md'"

# No commit yet: every row is new and gets the new-row checks, where the guard said "nothing to
# compare" and the rows became exempt history on the commit that added them.
d=$(one_guard_tree ledger_m6c_unborn ledger-append-only.sh)
mkdir -p "$d/docs"
# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
printf '# LEDGER\n\n- D-001: **First.** See `docs/plans/x.md`.\n' >"$d/docs/LEDGER.md"
expect fail "ledger-append-only: with no commit yet every row is new and checked" "$d" ledger-append-only.sh \
	"new row D-001 names the plan file 'docs/plans/x.md'"

d=$(one_guard_tree ledger_m6c_unborn_clean ledger-append-only.sh)
mkdir -p "$d/docs"
printf '# LEDGER\n\n- D-001: **First.** A row.\n' >"$d/docs/LEDGER.md"
expect pass "ledger-append-only: with no commit yet a clean row passes, and the line says why" "$d" \
	ledger-append-only.sh "checked 0 committed ledger row(s) and 1 new ledger row(s) with no commit yet"

# Neither unborn nor comparable: no repository, and a HEAD naming no commit in a repository with
# history. Each said "nothing to compare" and exited 0.
d=$(snapshot ledger_m6c_no_git)
rm -rf "$d/.git"
GIT_CEILING_DIRECTORIES=$WORK expect fail "ledger-append-only: with no repository it checked nothing, and says so" \
	"$d" ledger-append-only.sh "git names no repository here"

d=$(snapshot ledger_m6c_orphan_head)
(cd "$d" && git symbolic-ref HEAD refs/heads/no-such-branch)
expect fail "ledger-append-only: a HEAD naming no commit in a repository with history checked nothing" "$d" \
	ledger-append-only.sh "this repository is not new"

# Arms a tree alone cannot reach, each posed through one shim or one setting (the review's
# DC-025 pass). A tree whose live files carry no placeholder at all: grep matches nothing,
# `xargs` folds that into a status of its own, and only stderr says whether a file went unread.
d=$(one_guard_tree ph_m6c_no_match placeholder-integrity.sh)
mkdir -p "$d/harness/templates/seed" "$d/docs"
cp "$ROOT/harness/PLACEHOLDERS.md" "$d/harness/PLACEHOLDERS.md"
printf '{{%s}}\n' PROJECT_NAME >"$d/harness/templates/seed/x.md"
printf 'no slot here\n' >"$d/docs/x.md"
(cd "$d" && git add -A && git commit -qm no-match)
expect pass "placeholders: live files with no placeholder at all pass" "$d" placeholder-integrity.sh \
	"none left unfilled"

m6c_shim() { # m6c_shim <name> <tool> <bash body> -> prints a directory holding <tool>, which runs the body and then the real tool
	local dir="$WORK/m6c-shim-$1" real
	real=$(command -v "$2") || return 1
	mkdir -p "$dir"
	printf '#!/usr/bin/env bash\n%s\nexec %s "$@"\n' "$3" "$real" >"$dir/$2"
	chmod +x "$dir/$2"
	printf '%s' "$dir"
}
# m6c_real <dir> <tool> -> <dir>/real-<tool>, a wrapper that runs the real tool by its absolute
# path. Never a symlink: a multicall coreutils (uutils, on current Ubuntu runners) dispatches on
# the name it is run by and refuses `real-sort`, and Git Bash copies instead (DD-161, DD-134).
m6c_real() {
	local real
	real=$(command -v "$2") || return 1
	printf '#!/usr/bin/env bash\nexec %s "$@"\n' "$real" >"$1/real-$2"
	chmod +x "$1/real-$2"
}

# The untracked listing dies after one path; the tracked one is let through.
d=$(snapshot ph_m6c_untracked_dies)
EXPECT_PATH_PREFIX=$(m6c_shim ph_o git 'case " $* " in *" ls-files"*" -o "*) printf "AGENTS.md\0"; exit 128 ;; esac')
expect fail "placeholders: an untracked listing that dies is not a clean sweep" "$d" placeholder-integrity.sh \
	"the untracked-file listing FAILED (exit 128)"
EXPECT_PATH_PREFIX=

# grep complains about a file in the listing pass, and in the per-file pass, after answering.
d=$(snapshot ph_m6c_list_grep_complains)
# shellcheck disable=SC2016 # the body is written into the shim, which expands it
EXPECT_PATH_PREFIX=$(m6c_shim ph_l grep 'case " $* " in *" -lE "*) "$(dirname "$0")/real-grep" "$@"; printf "grep: docs/x.md: Input/output error\n" >&2; exit 2 ;; esac')
m6c_real "$EXPECT_PATH_PREFIX" grep
expect fail "placeholders: a live file the listing pass could not read fails the guard" "$d" \
	placeholder-integrity.sh "grep could not read every live file"
EXPECT_PATH_PREFIX=

d=$(snapshot ph_m6c_file_grep_complains)
# shellcheck disable=SC2016 # the body is written into the shim, which expands it
EXPECT_PATH_PREFIX=$(m6c_shim ph_f grep 'case " $* " in *" -ohE "*) "$(dirname "$0")/real-grep" "$@"; printf "grep: input/output error\n" >&2; exit 2 ;; esac')
m6c_real "$EXPECT_PATH_PREFIX" grep
expect fail "placeholders: a live file the per-file pass could not read fails the guard" "$d" \
	placeholder-integrity.sh "a second time"
EXPECT_PATH_PREFIX=

# The template list's `sort` fails: the list comes back short, and the undocumented placeholder
# planted in it is what a green line would have passed.
d=$(snapshot ph_m6c_template_sort_fails)
printf '{{%s}}\n' SORT_DIES >"$d/harness/templates/seed/planted.md"
# shellcheck disable=SC2016 # the body is written into the shim, which expands it
EXPECT_PATH_PREFIX=$(m6c_shim ph_s sort 'in=$(cat); case $in in *SORT_DIES*) exit 2 ;; esac; exec "$(dirname "$0")/real-sort" "$@" <<<"$in"')
m6c_real "$EXPECT_PATH_PREFIX" sort
expect fail "placeholders: a template list that could not be built is not a clean sweep" "$d" \
	placeholder-integrity.sh "the template placeholder list could not be built"
EXPECT_PATH_PREFIX=

# ledger-append-only: the filter reads LEDGER_DIR literally and with git's quoting off. A `+`
# read as regex syntax, or a C-quoted non-ASCII name, matched nothing and the ledger read as
# unchanged.
for m6c_dir in 'l+dger' "$(printf 'l\303\274dger')"; do
	d=$(one_guard_tree "ledger_m6c_dir_$(printf '%s' "$m6c_dir" | od -An -tx1 | tr -d ' \n')" ledger-append-only.sh)
	mkdir -p "$d/$m6c_dir"
	printf 'LEDGER_DIR=%s\n' "$m6c_dir" >"$d/amh.conf"
	printf '# LEDGER\n\n- D-001: **First.** A row.\n' >"$d/$m6c_dir/LEDGER.md"
	(cd "$d" && git add -A && git commit -qm ledger)
	# shellcheck disable=SC2016 # literal backticks: a Markdown code span in the planted row.
	printf -- '- D-002: **Second.** See `docs/plans/x.md`.\n' >>"$d/$m6c_dir/LEDGER.md"
	expect fail "ledger-append-only: LEDGER_DIR '$m6c_dir' is compared as written" "$d" ledger-append-only.sh \
		"new row D-002 names the plan file 'docs/plans/x.md'"
done

# The filter itself fails: that is no verdict on the ledger either way.
d=$(snapshot ledger_m6c_filter_fails)
# shellcheck disable=SC2016 # the body is written into the shim, which expands it
EXPECT_PATH_PREFIX=$(m6c_shim ledger_awk awk '[ -n "${DIR:-}" ] && [ -n "${BASE:-}" ] && exit 2')
expect fail "ledger-append-only: a filter that fails is not an unchanged ledger" "$d" ledger-append-only.sh \
	"could not read the list of changed paths"
EXPECT_PATH_PREFIX=

# No commit and no row: nothing was checked, and a green count of zero would say otherwise.
d=$(one_guard_tree ledger_m6c_unborn_empty ledger-append-only.sh)
mkdir -p "$d/docs"
printf '# LEDGER\n\nNo row yet.\n' >"$d/docs/LEDGER.md"
expect fail "ledger-append-only: a ledger with no row at all checked nothing, and says so" "$d" \
	ledger-append-only.sh "held no row at all"

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
