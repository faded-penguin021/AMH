#!/usr/bin/env bash
# AMH — instantiate the harness into a target repository.
#
#   scripts/amh-init.sh [options] <target-repo>
#
# Repo-local tooling: this script runs FROM the harness's source of truth and writes INTO
# somebody else's repo. It is not one of the shipped scripts and has no copy under
# harness/templates/ — an adopter never runs it against themselves.
#
# The one idea it encodes is the split that makes later upgrades a copy instead of a merge
# (see docs/UPGRADING.md, which states the same table for humans):
#
#   SHIPPED   scripts/*.sh from harness/templates/scripts/ — parameter-free, they read
#             amh.conf at runtime. Overwritten on every run, because that is what makes
#             an upgrade a copy. Never edit them in an adopting repo.
#   YOURS     the seed prose, amh.conf, the CI workflow, and agent adapter configs.
#             Written only when absent. Re-running never clobbers a word an adopter wrote.
#             Whenever an amh.conf is already there, any of these that IS written takes its
#             values from that kept file, so the tree never carries two answers to one setting.
#
# That split is also what makes this script idempotent in the way that matters: running it
# twice upgrades the machinery and leaves the judgement alone.
#
# --profile cuts across the YOURS half only, and only at install time. It selects which seed
# prose files land; it is not written into the target tree and no script reads it, so there is
# no "level" anywhere afterwards for a future guard to branch on. The rungs of the shipped
# ladder activate on artifact presence — no ledger means the ledger rung skips and says so —
# which is why a smaller profile degrades to a green ladder rather than a red one. Escalating
# is a re-run with a larger profile: the new seeds are added and, because every seed is
# keep-policy, nothing the adopter wrote is touched.
#
# What it deliberately does NOT do: fill in the {{PLACEHOLDER}}s that only the adopter can
# answer (their invariants, their test commands, their module map). Those are listed at the
# end of the run. A tool that guessed them would produce a constitution that reads as
# finished and says nothing.

set -uo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TPL="$ROOT/harness/templates"

NL=$'\n'
# ANSI-C quoting, not a single-quoted backslash: the linter reads that as an escape
# attempt (SC1003) and CI fails the lint rung on any output at all. Note the comment
# wording too — a line that STARTS with the linter's name is parsed as a directive.
BS=$'\\'

die() {
	printf 'amh-init: %s\n' "$1" >&2
	exit 1
}

# A missing value silently eats the next word: `--default-branch --dry-run <target>` set the
# branch to `--dry-run` and quietly did NOT enable the dry run. The options with their own
# validation caught it; the three free-form ones had none.
need_value() { # <flag> <value>
	case ${2:-} in
	'' | -*) die "$1 needs a value" ;;
	esac
}

usage() {
	cat <<'USAGE'
usage: scripts/amh-init.sh [options] <target-repo>

  --profile NAME            standard | full                       (default: standard)
  --default-branch NAME     branch agents must never push to      (default: main)
  --branch-prefix NAME      session-branch namespace              (default: session)
  --merge-mode MODE         branch-per-change | branch-train      (default: branch-per-change)
  --remote-flag NAME        env var marking a remote container    (default: AMH_REMOTE)
  --compress-to-kb N        state-file post-action ceiling, in KB         (default: 9)
  --compress-to-sentences N state-file post-action ceiling, in sentences (default: 50)
  --warn-kb N               state-file compression trigger                   (default: 14)
  --hard-kb N               state-file rejection boundary                   (default: 16)
  --line-cap N              lines per ledger volume               (default: 800)
  --citation-paths 'A B'    trees scanned for D-NNN citations     (default: scripts .github)
  -n, --dry-run             report what would be written, write nothing
  -h, --help                this message

Re-running is safe: shipped scripts are overwritten (that is the upgrade path), everything
you own is left untouched. When the target already has an amh.conf, the run keeps it and SOURCES
it (dry run included, as every ladder run does), and every option above except --profile takes
its value from it: an option that disagrees is refused, so change amh.conf first. A value from
that file is checked only when a file this run writes would carry it.

The profile selects which seed PROSE is installed, and nothing else. The shipped scripts are
byte-identical for every profile, and no profile disables a guard — the ladder's rungs
activate on artifact presence, so a repo without a ledger reports the ledger rung as skipped
rather than failing. Nothing in the target tree records which profile was used: escalating is
`--profile full <target>`, which adds the missing seed and, because everything already
present is yours, changes nothing you have written.

  standard   constitution, protocols, runbook, working memory, the append-only ledger,
             one verification command, .gitattributes
  full       + the frozen archive tier

There is no `light` profile since AMH 17.0.0: a bare re-run of a tree installed light
adds what `standard` has and the tree lacks.
USAGE
}

PROFILE=standard
DEFAULT_BRANCH=main
BRANCH_PREFIX=session
MERGE_MODE_KEY=branch-per-change
REMOTE_FLAG=AMH_REMOTE
COMPRESS_TO_KB=9
COMPRESS_TO_SENTENCES=50
WARN_KB=14
HARD_KB=16
LINE_CAP=800
CITATION_SCAN_PATHS='scripts .github'
DRY_RUN=0
TARGET=''

# The options whose value amh.conf also records, as <variable>:<amh.conf key>:<flag>. Whenever an
# amh.conf is kept, it supplies them (see below), so the script has to remember which ones were
# actually typed and what each defaulted to.
CONF_BACKED='DEFAULT_BRANCH:DEFAULT_BRANCH:--default-branch BRANCH_PREFIX:BRANCH_PREFIX:--branch-prefix MERGE_MODE_KEY:MERGE_MODE:--merge-mode REMOTE_FLAG:REMOTE_FLAG:--remote-flag COMPRESS_TO_KB:STATE_COMPRESS_TO_KB:--compress-to-kb COMPRESS_TO_SENTENCES:STATE_COMPRESS_TO_SENTENCES:--compress-to-sentences WARN_KB:STATE_WARN_KB:--warn-kb HARD_KB:STATE_HARD_KB:--hard-kb LINE_CAP:LEDGER_LINE_CAP:--line-cap CITATION_SCAN_PATHS:CITATION_SCAN_PATHS:--citation-paths'
for triple in $CONF_BACKED; do
	var=${triple%%:*}
	printf -v "DEFAULT_OF_$var" '%s' "${!var}"
done
EXPLICIT=' '

while [ $# -gt 0 ]; do
	case $1 in
	--profile)
		need_value --profile "${2:-}"
		# shellcheck disable=SC2034 # read indirectly through ${!name} in the
		# INIT_PLACEHOLDERS loop, which shellcheck cannot follow. Scoped to this one
		# assignment: a file-level directive would also hide a genuinely dead variable.
		PROFILE=$2
		shift 2
		;;
	--default-branch)
		need_value --default-branch "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		# shellcheck disable=SC2034 # read indirectly through ${!name} in the
		# INIT_PLACEHOLDERS loop, which shellcheck cannot follow. Scoped to this one
		# assignment: a file-level directive would also hide a genuinely dead variable.
		DEFAULT_BRANCH=$2
		shift 2
		;;
	--branch-prefix)
		need_value --branch-prefix "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		# shellcheck disable=SC2034 # read indirectly through ${!name} in the
		# INIT_PLACEHOLDERS loop, which shellcheck cannot follow. Scoped to this one
		# assignment: a file-level directive would also hide a genuinely dead variable.
		BRANCH_PREFIX=$2
		shift 2
		;;
	--merge-mode)
		need_value --merge-mode "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		MERGE_MODE_KEY=$2
		shift 2
		;;
	--remote-flag)
		need_value --remote-flag "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		REMOTE_FLAG=$2
		shift 2
		;;
	--compress-to-kb)
		need_value --compress-to-kb "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		COMPRESS_TO_KB=$2
		shift 2
		;;
	--compress-to-sentences)
		need_value --compress-to-sentences "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		COMPRESS_TO_SENTENCES=$2
		shift 2
		;;
	--warn-kb)
		need_value --warn-kb "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		WARN_KB=$2
		shift 2
		;;
	--hard-kb)
		need_value --hard-kb "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		HARD_KB=$2
		shift 2
		;;
	--line-cap)
		need_value --line-cap "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		LINE_CAP=$2
		shift 2
		;;
	--citation-paths)
		need_value --citation-paths "${2:-}"
		EXPLICIT="$EXPLICIT$1 "
		# shellcheck disable=SC2034 # read indirectly through ${!name} in the
		# INIT_PLACEHOLDERS loop, which shellcheck cannot follow. Scoped to this one
		# assignment: a file-level directive would also hide a genuinely dead variable.
		CITATION_SCAN_PATHS=$2
		shift 2
		;;
	-n | --dry-run)
		DRY_RUN=1
		shift
		;;
	-h | --help)
		usage
		exit 0
		;;
	-*) die "unknown option: $1 (try --help)" ;;
	*)
		[ -z "$TARGET" ] || die "more than one target given: $TARGET and $1"
		TARGET=$1
		shift
		;;
	esac
done

[ -n "$TARGET" ] || {
	usage >&2
	exit 2
}
[ -d "$TARGET" ] || die "target is not a directory: $TARGET"
# Every guard and the session bootstrap are git-dependent, so a plain directory succeeds
# here and fails later inside a guard — the exact "fails somewhere else, in a repo whose
# owner has no idea this script chose it" shape the validation below exists to prevent.
git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1 ||
	die "target is not a git repository: $TARGET (run 'git init' there first)"
[ -d "$TPL" ] || die "cannot find harness/templates — run this from the harness repo"

AMH_VERSION=$(tr -d '[:space:]' <"$ROOT/harness/VERSION" 2>/dev/null) || AMH_VERSION=''
[ -n "$AMH_VERSION" ] || die "cannot read harness/VERSION"

# Fresh install or upgrade? Decided BEFORE anything is written, because every marker this could
# key off is one this run is about to create.
#
# TWO signals, both required to call a tree already-adopted, because either alone misfires on a
# real first-time adopter. `amh.conf` is a plausible name for an unrelated config file somebody
# already had; `scripts/ladder.sh` alone could be a coincidence in a repo with its own ladder.
# Together they mean the harness has been installed here before. A misfire costs a first-time
# adopter the brief with no diagnostic, so it is worth two tests.
FRESH=1
[ -e "$TARGET/amh.conf" ] && [ -e "$TARGET/scripts/ladder.sh" ] && FRESH=0

# --- a run that keeps amh.conf renders from it --------------------------------------------
#
# amh.conf is the adopter's, and any run that finds one keeps it — an upgrade, and equally a
# first install into a repo that already had a file of that name. Whatever this run WRITES that
# carries one of its values — an adapter the adopter deleted, a seed file a later version
# introduced, a larger profile's scaffolds — must say what that kept file says, or the tree holds
# two answers to one setting: `master` in amh.conf, which every dynamic guard reads, beside a
# static Codex rule protecting `main` because nobody repeated the option on the re-run. So the
# kept file supplies every conf-backed value, a key it leaves unset means the shipped scripts'
# own default (which is this script's default too), and an option that disagrees with the result
# is refused rather than silently obeyed or silently dropped: the kept file is not this script's
# to change, and a value only half the tree carries is the defect.
#
# The file is SOURCED in a subshell the way the shipped scripts source it — from the target's
# root, with ROOT naming that root, since a conf may itself source a sibling through "$ROOT" —
# because parsing it any other way would be a second reading of the same file, free to disagree
# with the first. That means this run executes the adopter's amh.conf, dry run included, exactly
# as every ladder run already does. The conf-backed names are first set to the shipped scripts'
# defaults, because every shipped script assigns those before it sources the file: a key the file
# does not set then reads as that default rather than as this script's own variable of the same
# name, and a line that reads the key it assigns — `DEFAULT_BRANCH=${DEFAULT_BRANCH:-trunk}` —
# resolves to what the guards resolve it to. Unsetting them instead rendered `trunk` into the
# Codex rules of a tree whose command guard protects `main`. Records cross back NUL-delimited,
# since a command substitution would drop the separator, and the last record is a sentinel
# written only after the file has been read to its end: a conf that exits part way would
# otherwise hand back nothing, and nothing reads exactly like "every key unset" — the defaults
# this block exists to stop rendering.
# Whether RULE_FILES, as the sourced amh.conf left it, covers docs/PROTOCOLS.md — printed as
# 1 or 0. Run INSIDE the subshell that sourced the file, so the entries split on whatever IFS
# it left, as they do in the ladder (its RULE_FILES rung), and matched the ladder's way: an
# entry covers itself and, as a directory, everything under it. An unset RULE_FILES covers
# nothing. Read by the migration report below.
rule_files_cover_protocols() {
	local rf want=docs/PROTOCOLS.md
	set -f
	for rf in ${RULE_FILES-}; do
		case $want in "$rf" | "$rf"/*)
			set +f
			printf 1
			return 0
			;;
		esac
	done
	set +f
	printf 0
}

KEEPS_CONF=0
RULE_FILES_COVER=''
[ -e "$TARGET/amh.conf" ] && KEEPS_CONF=1
RETAINED=' '
if [ "$KEEPS_CONF" = 1 ]; then
	TARGET_ROOT=$(cd -- "$TARGET" && pwd) || die "cannot enter $TARGET to read its amh.conf"
	conf_keys=''
	for triple in $CONF_BACKED; do
		IFS=: read -r _ ckey _ <<<"$triple"
		conf_keys="$conf_keys $ckey"
	done
	conf_read=0
	while IFS= read -r -d '' rec; do
		if [ "$rec" = '=AMH-INIT-END-OF-CONF' ]; then
			conf_read=1
			continue
		fi
		case $rec in =AMH-INIT-RULE-FILES-COVER=*)
			RULE_FILES_COVER=${rec#=AMH-INIT-RULE-FILES-COVER=}
			continue
			;;
		esac
		key=${rec%%=*}
		val=${rec#*=}
		for triple in $CONF_BACKED; do
			IFS=: read -r var ckey flag <<<"$triple"
			[ "$ckey" = "$key" ] || continue
			def=DEFAULT_OF_$var
			case $EXPLICIT in
			*" $flag "*)
				if [ "${!var}" != "$val" ]; then
					[ "$val" = "${!def}" ] ||
						die "$flag '${!var}' disagrees with $key='$val' in the amh.conf this run keeps. A run that keeps amh.conf renders every file it writes from it: change amh.conf first, or drop the option."
					die "$flag '${!var}' disagrees with the amh.conf this run keeps, which resolves $key to the shipped scripts' default '$val'. A run that keeps amh.conf renders every file it writes from it: set $key='${!var}' in amh.conf first, or drop the option."
				fi
				;;
			esac
			printf -v "$var" '%s' "$val"
			# A key that resolves to the shipped default is reported as the default, whether
			# the file omits it, repeats it, or derives it: all three read the same to every
			# shipped script, and "in the kept amh.conf" would send a reader looking for a
			# line that may not be there.
			[ "$val" = "${!def}" ] || RETAINED="$RETAINED$var "
		done
	done < <(
		cd -- "$TARGET_ROOT" || exit 1
		ROOT=$TARGET_ROOT
		for triple in $CONF_BACKED; do
			IFS=: read -r var ckey _ <<<"$triple"
			def=DEFAULT_OF_$var
			printf -v "$ckey" '%s' "${!def}"
		done
		RULE_FILES=''
		set +u
		# shellcheck source=/dev/null
		. "$ROOT/amh.conf" </dev/null >/dev/null
		for k in $conf_keys; do
			[ -n "${!k+x}" ] && printf '%s=%s\0' "$k" "${!k}"
		done
		printf '=AMH-INIT-RULE-FILES-COVER=%s\0' "$(rule_files_cover_protocols)"
		printf '%s\0' '=AMH-INIT-END-OF-CONF'
	)
	[ "$conf_read" = 1 ] ||
		die "the amh.conf this run keeps did not load to its end (it exits or aborts part way), so its values cannot be read and rendering from defaults would contradict it. The shipped scripts stop at the same line when they source it: fix amh.conf, then re-run."
	for triple in $CONF_BACKED; do
		IFS=: read -r var ckey flag <<<"$triple"
		case $RETAINED in *" $var "*) continue ;; esac
		def=DEFAULT_OF_$var
		case $EXPLICIT in
		*" $flag "*)
			# Reachable only when the file UNSETS the key: the reading above presets every one,
			# so a key that comes back with no value is one the file removed.
			[ "${!var}" = "${!def}" ] ||
				die "$flag '${!var}' has no $ckey to agree with in the amh.conf this run keeps: the file unsets it, so the shipped scripts have no value for it at all. Set $ckey='${!var}' in amh.conf first, or drop the option."
			;;
		esac
	done
fi

# Which name a validation message should blame. A value read from the kept amh.conf is that
# key's; a typed option is the option's; and on a run that keeps amh.conf, anything else is the
# shipped default, which the file omits, repeats or derives. Telling an upgrading adopter that
# `--compress-to-kb` is wrong when they typed no such option sends them looking in the wrong place.
origin_of() { # <variable>
	local triple var ckey flag
	for triple in $CONF_BACKED; do
		IFS=: read -r var ckey flag <<<"$triple"
		[ "$var" = "$1" ] || continue
		case $RETAINED in
		*" $var "*) printf '%s in the kept amh.conf' "$ckey" ;;
		*)
			case $EXPLICIT in
			*" $flag "*) printf '%s' "$flag" ;;
			*) if [ "$KEEPS_CONF" = 1 ]; then printf 'the shipped default for %s' "$ckey"; else printf '%s' "$flag"; fi ;;
			esac
			;;
		esac
		return 0
	done
	printf '%s' "$1"
}

# --- validation -------------------------------------------------------------
#
# Every one of these is a value that would otherwise fail LATER, inside a guard, in a repo
# whose owner has no idea this script chose it.

# Validated HERE rather than tolerated and reported later, for the --merge-mode reason: a
# typo'd profile that fell through to "install everything" would hand an adopter more process
# than they asked for and say nothing, and one that fell through to "install nothing" would
# hand them a tree with no constitution.
#
# `light` is refused by name rather than read as `standard`: a command line copied from an
# older brief would otherwise believe it still chose a smaller install, and nothing would
# tell it the tree it got has a runbook and a ledger.
case $PROFILE in
standard) PROFILE_RANK=1 ;;
full) PROFILE_RANK=2 ;;
light) die "the light profile was removed in AMH 17.0.0 — every install now has the runbook, docs/PROTOCOLS.md and the ledger; use --profile standard (the default)" ;;
*) die "--profile must be standard or full, not '$PROFILE'" ;;
esac

# The placeholders this script fills, as DATA rather than ten near-identical sed lines.
# Each name is also the name of a variable set above, which is what makes the table
# self-consistent: adding a placeholder here and forgetting its value is a shell error, not
# a silently unsubstituted file. It also keeps the literal `{{…}}` spellings out of this
# file — they are built at runtime — so the placeholder guard does not have to carve out an
# exemption for the one script whose whole job is filling placeholders in. An exemption
# would have been a standing hole: it would also hide a placeholder this script forgot.
INIT_PLACEHOLDERS='AMH_VERSION PROFILE DEFAULT_BRANCH BRANCH_PREFIX MERGE_MODE_KEY REMOTE_FLAG COMPRESS_TO_KB COMPRESS_TO_SENTENCES WARN_KB HARD_KB LINE_CAP CITATION_SCAN_PATHS'

# Which profile first installs each seed file. The table is EXHAUSTIVE and unmatched is fatal
# — a new seed file added without a line here would otherwise land silently in whichever
# bucket the catch-all named, for every adopter, with no diagnostic. It dies for the harness
# maintainer, never for an adopter (nobody runs this script against their own repo), and
# scripts/tests/test-init-e2e.sh instantiates the real tree, so the omission fails there
# rather than at somebody's adoption (the D-025 shape). It runs first in the scan below, before
# anything is written.
#
# The ordering is cumulative: `full` installs everything `standard` does. Nothing records the choice in the target tree — see the usage text.
#
# It reports through a global rather than stdout, deliberately: `die` inside a command
# substitution kills only the subshell, so an unclassified file would print its diagnostic and
# let the run carry on — a fatal check that is not fatal, which is worse than no check.
SEED_RANK=0
seed_min_rank() { # <rel> -> sets SEED_RANK to 1 (standard) or 2 (full)
	case $1 in
	# .gitattributes rides with `standard`, the smallest profile, because the rungs it protects
	# are the ones every profile has: the secret scan and the manifest rung do not become
	# optional at a smaller profile, and a CRLF worktree is what a Windows adopter gets by
	# default (AMH ledger row DC030). docs/PROTOCOLS.md rides there too: the constitution sends
	# every session to it, so no profile may lack it.
	AGENTS.md | CLAUDE.md | .gitattributes | docs/STATE.md | scripts/verify.sh) SEED_RANK=1 ;;
	docs/PROTOCOLS.md | docs/RUNBOOK.md | docs/LEDGER.md) SEED_RANK=1 ;;
	docs/history/README.md) SEED_RANK=2 ;;
	*) die "seed file has no profile classification: $1 (add it to seed_min_rank)" ;;
	esac
}

# The keep-policy configuration files, as <path under harness/templates>:<path in the target>.
# ONE list, read twice — by the scan below and by the install loop — so a file added to one is
# in the other.
KEEP_CONFIGS='amh.conf.example:amh.conf configs/ci.yml:.github/workflows/ci.yml configs/claude-settings.json:.claude/settings.json configs/codex-config.toml:.codex/config.toml configs/codex-amh.rules:.codex/rules/amh.rules configs/codex-agents/amh-rule-reviewer.toml:.codex/agents/amh-rule-reviewer.toml configs/gemini-settings.json:.gemini/settings.json configs/gemini-agents/amh-rule-reviewer.md:.gemini/agents/amh-rule-reviewer.md configs/gemini-skills/amh-session-start/SKILL.md:.gemini/skills/amh-session-start/SKILL.md configs/gemini-skills/amh-acceptance-ladder/SKILL.md:.gemini/skills/amh-acceptance-ladder/SKILL.md configs/gemini-skills/amh-rule-review/SKILL.md:.gemini/skills/amh-rule-review/SKILL.md configs/gemini-skills/amh-host-rails/SKILL.md:.gemini/skills/amh-host-rails/SKILL.md configs/antigravity-hooks.json:.agents/hooks.json configs/antigravity-agents/amh-rule-reviewer.md:.agents/agents/amh-rule-reviewer.md configs/antigravity-rules/amh-session-start.md:.agents/rules/amh-session-start.md configs/antigravity-rules/amh-acceptance-ladder.md:.agents/rules/amh-acceptance-ladder.md configs/antigravity-rules/amh-rule-review.md:.agents/rules/amh-rule-review.md configs/antigravity-rules/amh-host-rails.md:.agents/rules/amh-host-rails.md'

# Which placeholders a file this run will WRITE carries — the same decisions the writing section
# makes: shipped scripts always, a seed or config only when absent and (for a seed) inside the
# profile, the brief only on a fresh install. On a run that keeps amh.conf, a value is checked
# only if it is about to be rendered. Every check below exists to keep a bad value out of a
# file, and a kept value that reaches no file this run writes can only BLOCK the run: the
# shipped scripts are copied whatever amh.conf says, and a value the adopter's own ladder
# already runs on is theirs. A run that writes amh.conf itself renders every value there, so it
# checks every value.
RENDER_SRCS=()
for src in "$TPL"/scripts/*; do
	[ -f "$src" ] && RENDER_SRCS+=("$src")
done
while IFS= read -r src; do
	rel=${src#"$TPL"/seed/}
	seed_min_rank "$rel"
	[ -e "$TARGET/$rel" ] && continue
	[ "$SEED_RANK" -gt "$PROFILE_RANK" ] && continue
	RENDER_SRCS+=("$src")
done < <(find "$TPL/seed" -type f | sort)
for pair in $KEEP_CONFIGS; do
	[ -e "$TARGET/${pair#*:}" ] || RENDER_SRCS+=("$TPL/${pair%%:*}")
done
if [ "$FRESH" = 1 ] && [ ! -e "$TARGET/AMH-ADOPT.md" ]; then
	RENDER_SRCS+=("$TPL/AMH-ADOPT.md")
fi
RENDERED=' '
for name in $INIT_PLACEHOLDERS; do
	if grep -qF -- "{{$name}}" ${RENDER_SRCS[@]+"${RENDER_SRCS[@]}"} 2>/dev/null; then
		RENDERED="$RENDERED$name "
	fi
done
checked() { # <variable> — does validation reach this value on this run?
	[ "$KEEPS_CONF" = 0 ] && return 0
	case $RENDERED in *" $1 "*) return 0 ;; esac
	return 1
}

if checked MERGE_MODE_KEY; then
	case $MERGE_MODE_KEY in
	branch-per-change | branch-train) ;;
	*) die "$(origin_of MERGE_MODE_KEY) must be branch-per-change or branch-train, not '$MERGE_MODE_KEY'" ;;
	esac
fi

# REMOTE_FLAG becomes the NAME of a shell variable the bootstrap reads indirectly. A value
# like AMH-REMOTE is not a shell identifier, so the read fails at runtime and the toolchain
# bootstrap is skipped — quietly, which is the worst way for it to fail. Reject it here.
# An existing adopter can still carry a malformed value in amh.conf: a run that keeps it refuses
# here only when a file it writes would carry the value, naming the file, and session-start.sh
# validates the same input downstream and reports the skipped bootstrap explicitly.
if checked REMOTE_FLAG; then
	case $REMOTE_FLAG in
	[A-Za-z_]*) [[ $REMOTE_FLAG =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || die "$(origin_of REMOTE_FLAG) must be a valid shell variable name (letters, digits, underscore; not starting with a digit): '$REMOTE_FLAG'" ;;
	*) die "$(origin_of REMOTE_FLAG) must be a valid shell variable name: '$REMOTE_FLAG'" ;;
	esac
fi

# Both branch values are written into amh.conf as UNQUOTED assignments that every shipped script
# sources, and into seed prose; DEFAULT_BRANCH also into JSON strings in the Claude adapter,
# Starlark strings in the Codex rules and a YAML comment in the CI workflow. Each grammar has
# characters that change meaning, and git allows most of them in a branch name —
# `release/"stable"` is valid to git, produced adapter JSON that does not parse, and reached
# amh.conf as `release/stable`; a `$(...)` would run on every ladder run. Escaping for every
# grammar is one more chance to be wrong each, so both are narrowed to a character set all of
# them read literally, and git's own rules settle the rest (`..`, a leading `-`, a trailing
# `.lock`, an empty path component).
for name in DEFAULT_BRANCH BRANCH_PREFIX; do
	checked "$name" || continue
	[[ ${!name} =~ ^[A-Za-z0-9._/-]+$ ]] ||
		die "$(origin_of "$name") may contain only letters, digits, '.', '_', '-' and '/', which every file it is written into reads literally: '${!name}'"
done
if checked DEFAULT_BRANCH; then
	git check-ref-format --branch "$DEFAULT_BRANCH" >/dev/null 2>&1 ||
		die "$(origin_of DEFAULT_BRANCH) is not a valid git branch name: '$DEFAULT_BRANCH'"
fi
if checked BRANCH_PREFIX; then
	git check-ref-format --branch "$BRANCH_PREFIX/codename" >/dev/null 2>&1 ||
		die "$(origin_of BRANCH_PREFIX) does not form valid branch names of the shape '$BRANCH_PREFIX/<codename>'"
fi
# CITATION_SCAN_PATHS is written inside single quotes in amh.conf, where one more quote ends the
# string and the rest of the value is read as shell.
if checked CITATION_SCAN_PATHS; then
	case $CITATION_SCAN_PATHS in
	*"'"*) die "$(origin_of CITATION_SCAN_PATHS) may not contain a single quote: '$CITATION_SCAN_PATHS'" ;;
	esac
fi

# The size band is checked as one, because its checks relate the numbers to each other.
if checked COMPRESS_TO_KB || checked COMPRESS_TO_SENTENCES || checked WARN_KB || checked HARD_KB || checked LINE_CAP; then
	for pair in "COMPRESS_TO_KB:$COMPRESS_TO_KB" "COMPRESS_TO_SENTENCES:$COMPRESS_TO_SENTENCES" "WARN_KB:$WARN_KB" "HARD_KB:$HARD_KB" "LINE_CAP:$LINE_CAP"; do
		case ${pair#*:} in
		'' | *[!0-9]*) die "$(origin_of "${pair%%:*}") must be a whole number, not '${pair#*:}'" ;;
		esac
	done
	[ "$WARN_KB" -gt "$COMPRESS_TO_KB" ] || die "$(origin_of WARN_KB) ($WARN_KB) must exceed $(origin_of COMPRESS_TO_KB) ($COMPRESS_TO_KB): the band between them IS the debounce"
	# The sentence post-action ceiling has no unit in common with the compression trigger, so it cannot be ordered
	# against it. What CAN be checked is that it is a real limit rather than a vacuous one: a
	# ceiling of 0 asks for an empty file, and a ceiling larger than the compression trigger could hold at any
	# plausible sentence length is a landing check that can never fail. One sentence per 20
	# bytes is denser than any prose and leaves the bound loose enough never to argue with.
	[ "$COMPRESS_TO_SENTENCES" -gt 0 ] || die "$(origin_of COMPRESS_TO_SENTENCES) must be a positive sentence count, not 0: a zero ceiling asks for an empty file"
	[ "$COMPRESS_TO_SENTENCES" -le $((WARN_KB * 1024 / 20)) ] || die "$(origin_of COMPRESS_TO_SENTENCES) ($COMPRESS_TO_SENTENCES) is more sentences than $WARN_KB KB can hold at 20 bytes each: the landing check would never fail, which is a vacuous gate rather than a lenient one"
	[ "$HARD_KB" -gt "$WARN_KB" ] || die "$(origin_of HARD_KB) ($HARD_KB) must exceed $(origin_of WARN_KB) ($WARN_KB)"
fi

# The placeholder table above is bound to harness/PLACEHOLDERS.md, whose `init` rows are the
# same set said in prose. Nothing bound them before: they agreed, and a new template
# placeholder documented as `init` but left out of the list above would have been written
# into an adopter's live config unfilled, reported by the run's own summary as something
# THEY had to fill in. Silent divergence between a list and the document describing it is
# the whole failure (D-025).
#
# The check dies rather than warns, and it dies for the HARNESS maintainer, never for an
# adopter — nobody runs this script against their own repo. An empty derived set is a
# mismatch like any other, so the pattern drifting away from the table cannot make the
# check vacuously pass, which is the way a binding like this usually rots.
PLACEHOLDER_DOC="$ROOT/harness/PLACEHOLDERS.md"
[ -f "$PLACEHOLDER_DOC" ] ||
	die "cannot find harness/PLACEHOLDERS.md — the init placeholder list has nothing to check against"
# shellcheck disable=SC2016 # the backticks belong to the sed script: it matches the
# markdown code span in the table's first cell. Expanding them would run the cell text.
doc_init=$(sed -n 's/^| *`\([^`]*\)` *| *init *|.*/\1/p' "$PLACEHOLDER_DOC" | sort)
list_init=$(printf '%s\n' "$INIT_PLACEHOLDERS" | tr ' ' '\n' | sort)
if [ "$doc_init" != "$list_init" ]; then
	printf 'amh-init: INIT_PLACEHOLDERS and the init rows of harness/PLACEHOLDERS.md disagree.\n' >&2
	printf '  only in this script: %s\n' "$(comm -13 <(printf '%s\n' "$doc_init") <(printf '%s\n' "$list_init") | tr '\n' ' ')" >&2
	printf '  only in the document: %s\n' "$(comm -23 <(printf '%s\n' "$doc_init") <(printf '%s\n' "$list_init") | tr '\n' ' ')" >&2
	die 'fix whichever is wrong — a placeholder in one and not the other ships unfilled'
fi

# The substitutions run through sed with `|` as the delimiter, so four characters are
# refused rather than escaped: a silently mangled config is worse than a refusal, and no
# legitimate value here needs any of them.
#
#   |   ends the s|| command, so the rest of the value is read as sed syntax
#   &   is "the whole match" in a replacement, so `a&b` writes the placeholder back in
#       and produces a live file with an unfilled {{...}} in it
#   \   escapes the next character, and \n injects a NEWLINE into amh.conf — a file every
#       shipped script SOURCES at runtime, so that line is executed on every future ladder
#       run of the adopter's repo
#
# All three were silent: exit 0, a broken config, no warning. Checked, not escaped.
#
# A value no file this run writes carries is left out entirely, on a run that keeps amh.conf:
# substituting it would change nothing, and a malformed one would break the sed expression for
# every file — the same reach `checked` gives the other checks.
SED_ARGS=()
for name in $INIT_PLACEHOLDERS; do
	checked "$name" || continue
	case ${!name} in
	*'|'* | *'&'* | *"$BS"* | *"$NL"*)
		die "$(origin_of "$name") may not contain '|', '&', a backslash or a newline: '${!name}'"
		;;
	esac
	SED_ARGS+=(-e "s|{{$name}}|${!name}|g")
done

# --- writing ----------------------------------------------------------------

WROTE=0
KEPT=0
DECLINED=0

# FRESH and seed_min_rank were settled above, before the kept amh.conf was read.
# Paths this run installed or kept, for the leftover-placeholder report. Scanning the
# whole target instead would report every Jinja, Handlebars or Go template in the
# adopter's repo — and, run against a harness checkout, its own template tree.
INSTALLED=()

substitute() { # <src> -> stdout, with the init-time placeholders filled in
	# No expressions at all is a real state — an upgrade that writes nothing carrying a
	# placeholder — and `sed -- file` would read the file's PATH as its script.
	if [ "${#SED_ARGS[@]}" -eq 0 ]; then
		cat -- "$1"
	else
		sed "${SED_ARGS[@]}" -- "$1"
	fi
}

install_file() { # <src> <dest-relative> <overwrite|keep> <mode>
	local src=$1 rel=$2 policy=$3 mode=$4 dest="$TARGET/$2"
	INSTALLED+=("$rel")
	if [ -e "$dest" ] && [ "$policy" = keep ]; then
		# CONTENT is the adopter's; the EXECUTE BIT is not a judgement call. The ladder
		# refuses to run a verification set it cannot execute, so a seed script that lost
		# its mode makes the ladder red — and "re-run init" is the documented recovery,
		# which used to return here without repairing anything.
		if [ "$mode" = 755 ] && [ ! -x "$dest" ] && [ "$DRY_RUN" = 0 ]; then
			chmod "$mode" "$dest" || die "cannot chmod $rel"
			printf '   keep   %s (yours — content untouched, execute bit restored)\n' "$rel"
			KEPT=$((KEPT + 1))
			return 0
		fi
		printf '   keep   %s (yours — not overwritten)\n' "$rel"
		KEPT=$((KEPT + 1))
		return 0
	fi
	local verb=write
	[ -e "$dest" ] && verb=update
	if [ "$DRY_RUN" = 1 ]; then
		printf '   %-6s %s (dry run)\n' "$verb" "$rel"
		WROTE=$((WROTE + 1))
		return 0
	fi
	mkdir -p -- "$(dirname -- "$dest")" || die "cannot create $(dirname -- "$rel")"
	# Write to a temporary and rename, because `> "$dest"` truncates BEFORE sed runs: a
	# substitution failure left a zero-byte file and then reported "cannot write", which
	# was false — it had already emptied it. On a re-run that turns an adopter's rail into
	# an empty file. `mv` within the same directory is atomic.
	substitute "$src" >"$dest.amh-init.tmp" || {
		rm -f -- "$dest.amh-init.tmp"
		die "cannot write $rel"
	}
	chmod "$mode" "$dest.amh-init.tmp" || {
		rm -f -- "$dest.amh-init.tmp"
		die "cannot chmod $rel"
	}
	mv -f -- "$dest.amh-init.tmp" "$dest" || die "cannot install $rel"
	printf '   %-6s %s\n' "$verb" "$rel"
	WROTE=$((WROTE + 1))
}

printf 'amh-init: AMH %s (%s profile) -> %s\n\n' "$AMH_VERSION" "$PROFILE" "$TARGET"
[ "$KEEPS_CONF" = 1 ] && printf ' amh.conf kept: every value written below comes from it\n\n'
printf ' shipped scripts (overwritten — this is the upgrade path)\n'
# Every file in the template directory, not only the *.sh ones: MANIFEST.sha256 ships beside
# the scripts it hashes, and it has to arrive in the SAME pass that writes them or the
# adopter's next ladder run reports the scripts it just received as locally edited. Keeping
# the manifest in that directory is what makes a plain `cp .../scripts/* scripts/` upgrade
# correct too.
#
# `overwrite` for the manifest, like the scripts: it is a shipped artifact, never the
# adopter's. Mode by extension — only the scripts are executable.
for src in "$TPL"/scripts/*; do
	[ -f "$src" ] || continue
	case $src in
	*.sh) install_file "$src" "scripts/$(basename -- "$src")" overwrite 755 ;;
	*) install_file "$src" "scripts/$(basename -- "$src")" overwrite 644 ;;
	esac
done

printf '\n yours (written only when absent) — %s profile\n' "$PROFILE"
# The seed scripts are executable for the same reason the shipped ones are: the ladder
# refuses to run a verification set it cannot execute, so a seed arriving as 0644 makes an
# adopter's very first full run red for a reason that has nothing to do with their repo.
while IFS= read -r src; do
	rel=${src#"$TPL"/seed/}
	seed_min_rank "$rel"
	# PRESENCE OUTRANKS THE PROFILE, and the order of these two tests is the whole point.
	# docs/UPGRADING.md documents a bare `amh-init.sh <target>` as the upgrade path, and the
	# default is not the largest profile — so gating first would tell an adopter who has an
	# archive that it is "not in the standard profile — add it with --profile full", print a
	# tally counting it as declined, and, silently, drop it from the unfilled-placeholder
	# report while its real {{...}} slots sat there. That is the defect the profile
	# mechanism's own review found, when the default was the since-removed `light` and the
	# files at stake were a runbook and a ledger. A file that exists is the adopter's,
	# whatever profile this run names: it falls through to the keep path below, which says
	# so and counts it.
	if [ "$SEED_RANK" -gt "$PROFILE_RANK" ] && [ ! -e "$TARGET/$rel" ]; then
		# Named, not silently omitted: an adopter must be able to see what they did not get
		# and the command that would give it to them. A file that is simply absent teaches
		# nothing, and the profile is recorded nowhere else in their tree.
		printf '   skip   %s (not in the %s profile — add it with --profile full)\n' \
			"$rel" "$PROFILE"
		DECLINED=$((DECLINED + 1))
		continue
	fi
	case $rel in
	scripts/*) install_file "$src" "$rel" keep 755 ;;
	*) install_file "$src" "$rel" keep 644 ;;
	esac
done < <(find "$TPL/seed" -type f | sort)

# amh.conf, the CI workflow and every agent adapter, from KEEP_CONFIGS — the list the rendered
# scan above read. Agent adapters are adopter-owned configuration, just like the CI workflow:
# install the complete adapter only where each canonical path is absent. Codex and Antigravity
# read the canonical AGENTS.md seed directly and the Gemini CLI's settings file names it, so they
# need configuration and command policy here, not another constitution pointer beside them.
for pair in $KEEP_CONFIGS; do
	install_file "$TPL/${pair%%:*}" "${pair#*:}" keep 644
done

# --- git-native pre-push rail (P13) ----------------------------------------
# A non-clobbering install of .git/hooks/pre-push, matching what scripts/session-start.sh
# writes every session. amh-init runs ONCE, so this is the developer-machine convenience; the
# session bootstrap is what keeps the rail present in ephemeral clones where .git/hooks does not
# survive. Both write a hook carrying the 'AMH pre-push rail' marker, so neither clobbers the
# other. Never touch a foreign hook, and step aside under core.hooksPath. Fails open — the rail
# is a guardrail, not a reason to abort an install.
printf '\n git-native pre-push rail (P13)\n'
install_prepush_hook() {
	local hooks_dir hook
	git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1 || {
		printf '   skip   pre-push hook (target is not a git repository)\n'
		return 0
	}
	if [ -n "$(git -C "$TARGET" config --get core.hooksPath 2>/dev/null)" ]; then
		printf '   skip   pre-push hook (core.hooksPath is set — your hooks are left alone; chain in scripts/command-guard.sh --pre-push to keep the rail)\n'
		return 0
	fi
	hooks_dir=$(git -C "$TARGET" rev-parse --git-path hooks 2>/dev/null)
	[ -n "$hooks_dir" ] || hooks_dir="$(git -C "$TARGET" rev-parse --git-dir 2>/dev/null)/hooks"
	[ -n "$hooks_dir" ] || return 0
	case $hooks_dir in /*) ;; *) hooks_dir="$TARGET/$hooks_dir" ;; esac
	hook="$hooks_dir/pre-push"
	if [ -e "$hook" ] || [ -L "$hook" ]; then # -L: a dangling link is a hook too, and a write would go through it
		grep -q 'AMH pre-push rail' "$hook" 2>/dev/null && {
			printf '   keep   pre-push hook (AMH rail already present)\n'
			return 0
		}
		printf '   keep   pre-push hook (yours — left untouched; chain in scripts/command-guard.sh --pre-push to add the rail)\n'
		return 0
	fi
	if [ "$DRY_RUN" = 1 ]; then
		printf '   write  pre-push hook (dry run)\n'
		return 0
	fi
	mkdir -p -- "$hooks_dir" 2>/dev/null || {
		printf '   skip   pre-push hook (cannot create %s)\n' "$hooks_dir"
		return 0
	}
	# The wrapper is literal text; its variables must NOT expand here. It is byte for byte the text
	# `prepush_wrapper` in scripts/session-start.sh writes: the bootstrap leaves any other alone.
	# shellcheck disable=SC2016
	{
		printf '%s\n' '#!/usr/bin/env bash' \
			'# AMH pre-push rail (P13) — installed by scripts/session-start.sh or scripts/amh-init.sh.' \
			'# Git runs this on every push, whatever agent (or none) drives the shell.' \
			'# A guardrail, not a boundary: --no-verify skips it. Delete this file to remove it.' \
			'root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0' \
			'guard=$root/scripts/command-guard.sh' \
			'if [ ! -f "$guard" ] || [ ! -r "$guard" ]; then' \
			'	echo "AMH pre-push rail: no readable scripts/command-guard.sh here, so this push was NOT checked." >&2' \
			'	exit 0' \
			'fi' \
			'exec bash "$guard" --pre-push "$@"'
	} >"$hook" 2>/dev/null || {
		printf '   skip   pre-push hook (cannot write %s)\n' "$hook"
		return 0
	}
	chmod +x "$hook" 2>/dev/null
	printf '   write  pre-push hook (%s)\n' "$hook"
}
install_prepush_hook

# The adoption brief: the work this tool cannot do, addressed to the agent that can.
#
# FRESH INSTALLS ONLY, and that condition is the whole design. The brief ends by telling the
# agent to delete it, so `keep` alone would resurrect it on the next upgrade run — handing a
# finished adopter a document telling them to adopt a harness they have run for a year.
#
# `keep` is still the policy rather than `overwrite`, and it is NOT redundant with the gate
# even though a re-run can never be fresh: an adopter who ran init, kept notes in the brief,
# and then deleted `amh.conf` or `scripts/ladder.sh` reaches this line fresh again, and their
# annotated brief survives. The narrow case is the point — the wide one is handled above.
if [ "$FRESH" = 1 ]; then
	install_file "$TPL/AMH-ADOPT.md" AMH-ADOPT.md keep 644
else
	# Counted as a keep, not printed outside the tally: a line the summary does not account
	# for reads as something that went wrong.
	printf '   skip   %s\n' 'AMH-ADOPT.md (already adopted — the one-time brief is not re-issued)'
	KEPT=$((KEPT + 1))
fi

printf '\n %d written, %d kept, %d not in the %s profile\n' "$WROTE" "$KEPT" "$DECLINED" "$PROFILE"

# --- what is left for a human ----------------------------------------------
#
# Reported, never guessed. The remaining placeholders are the repo's invariants, test
# commands and module map: a tool that invented them would hand back a constitution that
# looks complete and asserts nothing, which is the one outcome worse than a blank one.
printf '\n Left for you:\n'
if [ "$DRY_RUN" = 1 ]; then
	printf '   (dry run — nothing written, so nothing to fill in yet)\n'
	exit 0
fi
# Mirrors scripts/guards/placeholder-integrity.sh: {{PLACEHOLDER}} and {{X}} are the
# metasyntactic words prose uses for a slot in general, and the guard exempts them. A
# report that lists them tells an adopter to fill in something the guard says is not a
# slot, and the first thing they learn about the harness is that it contradicts itself.
remaining=''
for rel in ${INSTALLED[@]+"${INSTALLED[@]}"}; do
	f="$TARGET/$rel"
	[ -f "$f" ] || continue
	# Captured, then matched, as the guard does: a pipe into `grep -qv` under `pipefail` reads
	# an unfilled slot as none once the reader exits early (DD-110).
	if toks=$(grep -ohE '\{\{[A-Z_][A-Z0-9_]*\}\}' "$f" 2>/dev/null) &&
		grep -qvE '^\{\{(PLACEHOLDER|X)\}\}$' <<<"$toks"; then
		remaining="$remaining$rel$NL"
	fi
done
remaining=$(printf '%s' "$remaining" | sort -u)
if [ -n "$remaining" ]; then
	# Indented through sed, not `printf '   %s\n'`: the list is one multi-line string, and
	# printf's format is re-applied per ARGUMENT, not per line, so only the first file
	# would have been indented.
	printf '%s\n' "$remaining" | sed 's/^/   /'
	# Says where the doc is FROM THE ADOPTER'S POSITION — their tree has no harness/ — and
	# does not claim a guard they were not given. The placeholder guard is repo-local to the
	# harness; a fresh instantiation ships no guards at all, so a leftover placeholder fails
	# nothing in the tree this text is being printed about. Claiming otherwise is the reason
	# nobody would then check by hand.
	printf '\n   Search for {{ and fill each one in. Each slot is documented in\n'
	printf '   harness/PLACEHOLDERS.md in THIS checkout (%s).\n' "$ROOT"
	printf '   Nothing in your repo checks these — grep for {{ before you call it done.\n'
else
	printf '   no placeholders remain\n'
fi

# --- an install that predates docs/PROTOCOLS.md ----------------------------
#
# AMH 17.0.0 moved the procedures every session is bound by out of the runbook into
# docs/PROTOCOLS.md. A re-run writes that file where it is absent, but by keep policy it never
# touches the constitution, state file or runbook that still carry the old copy or point at
# it — so after an upgrade the tree can hold two authorities for one rule, or a constitution
# that never sends a session to the new one. The hand migration is the adopter's (this
# checkout's harness/CHANGELOG.md, 17.0.0, Upgrading); this only says when it is unfinished.
# It reports, never gates: the exit status does not change, because every file it reads is
# the adopter's to edit and a red installer run cannot edit them.
#
# Pointers are matched on the file with its line breaks flattened, so one wrapped across two
# lines (`docs/RUNBOOK.md` → **Session / discipline**) is still seen. Three shapes, each one a
# seed used before 17.0.0: a runbook path or the word RUNBOOK before a moved section's name, the
# constitution's "the incident playbook in `docs/RUNBOOK.md`", and the runbook's own doc-index
# row "this runbook → **Working-memory compression**". The two configuration steps of the hand
# migration are checked as well, because the report going quiet is what the Upgrading notes
# call done: RULE_FILES must cover docs/PROTOCOLS.md, and a Codex reviewer agent must not send
# its reviewer to the runbook for the review classes.
MOVED_SECTIONS='Session discipline|Adversarial review protocol|Rule-review protocol|Incident: leaked credential|Acceptance ladder|Working-memory compression'
migrate=''
if [ -f "$TARGET/docs/PROTOCOLS.md" ]; then
	if [ -f "$TARGET/AGENTS.md" ] && ! grep -qF 'docs/PROTOCOLS.md' "$TARGET/AGENTS.md"; then
		migrate="${migrate}   AGENTS.md never mentions docs/PROTOCOLS.md, so no session is sent to it$NL"
	fi
	# A docs/PROTOCOLS.md the adopter already had is kept like any other file, so it is the
	# destination's completeness that is checked here, not its presence.
	missing=''
	IFS='|' read -r -a moved <<<"$MOVED_SECTIONS"
	for sec in "${moved[@]}"; do
		grep -qE "^#{1,6}[[:space:]]+$sec([[:space:]]|\$)" "$TARGET/docs/PROTOCOLS.md" ||
			missing="${missing:+$missing, }$sec"
	done
	[ -n "$missing" ] &&
		migrate="${migrate}   docs/PROTOCOLS.md has no section for: $missing$NL"
	# The constitution is also checked for a folded "Change-type playbooks" section: the
	# light-profile brief told adopters to fold the playbooks in with the protocols, and those
	# belong in the runbook now that every install has one.
	for rel in AGENTS.md docs/RUNBOOK.md; do
		[ -f "$TARGET/$rel" ] || continue
		heads=$MOVED_SECTIONS
		[ "$rel" = AGENTS.md ] && heads="$heads|Change-type playbooks"
		dup=$(grep -E "^#{1,6}[[:space:]]+($heads)([[:space:]]|\$)" "$TARGET/$rel" |
			sed -E 's/^#+[[:space:]]+//' | sed -E "s/^($heads).*/\\1/" |
			sort -u | paste -sd, - | sed 's/,/, /g' || true)
		[ -n "$dup" ] &&
			migrate="${migrate}   $rel still has a section that now lives elsewhere: $dup$NL"
	done
	for rel in AGENTS.md docs/STATE.md docs/RUNBOOK.md; do
		[ -f "$TARGET/$rel" ] || continue
		n=$(tr '\n' ' ' <"$TARGET/$rel" | tr -s ' ' |
			grep -oE "RUNBOOK(\\.md)?\`? ?(→ ?)?\\*{0,2}($MOVED_SECTIONS)|incident playbook in \`?docs/RUNBOOK\\.md|this runbook ?→ ?\\*{0,2}($MOVED_SECTIONS)" |
			wc -l | tr -d ' ')
		[ "$n" -gt 0 ] &&
			migrate="${migrate}   $rel sends $n pointer(s) to the runbook for a section docs/PROTOCOLS.md now holds$NL"
	done
	# RULE_FILES is judged by its EFFECTIVE value and by the ladder's own matching, not by
	# grepping the assignment: a `docs` entry covers the file and a later reassignment can drop
	# it, and the text of the first line says neither (rule_files_cover_protocols). A kept
	# amh.conf was already read once, above, and is not run a second time; one this run wrote is
	# read here, as the ladder reads it, from the shipped scripts' empty default.
	# Called only inside a command substitution: it changes directory and sources the file.
	rule_files_cover_written_conf() {
		local ROOT RULE_FILES=''
		cd -- "$TARGET" || return 1
		ROOT=$(pwd)
		set +u
		# shellcheck source=/dev/null
		. "$ROOT/amh.conf" </dev/null >/dev/null 2>&1
		rule_files_cover_protocols
	}
	if [ -f "$TARGET/amh.conf" ] && [ -z "$RULE_FILES_COVER" ]; then
		RULE_FILES_COVER=$(rule_files_cover_written_conf)
	fi
	case $RULE_FILES_COVER in
	1) ;;
	0) migrate="${migrate}   amh.conf: RULE_FILES does not cover docs/PROTOCOLS.md, so an edit to it raises no legislation advisory$NL" ;;
	*) [ -f "$TARGET/amh.conf" ] &&
		migrate="${migrate}   amh.conf did not load to its end, so whether RULE_FILES covers docs/PROTOCOLS.md is unknown$NL" ;;
	esac
	if [ -f "$TARGET/.codex/agents/amh-rule-reviewer.toml" ] &&
		grep -qF 'already defined by docs/RUNBOOK.md' "$TARGET/.codex/agents/amh-rule-reviewer.toml"; then
		migrate="${migrate}   .codex/agents/amh-rule-reviewer.toml still sends its reviewer to docs/RUNBOOK.md for the review classes$NL"
	fi
fi
if [ -n "$migrate" ]; then
	printf '\n Migrate to docs/PROTOCOLS.md by hand — %s/harness/CHANGELOG.md, 17.0.0, Upgrading:\n' "$ROOT"
	printf '%s' "$migrate"
fi
printf '\n   Then: scripts/ladder.sh\n'
