#!/usr/bin/env bash
# run.sh <unit K|C> <arm full|mid|min> <outdir>   build the arm, run it headless, save the evidence
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd); unit=$1 arm=$2 out=$3; model=${MODEL:?}
case $unit in K) c=f490140;; C) c=b0d029c;; *) exit 2;; esac
: "${SRC:?bare clone of the downstream repository}"
work=${WORK:-/home/user/work/app}
mkdir -p "$out"; out=$(cd "$out" && pwd)
[ ! -e "$work" ] || { echo "$work exists; move it away first" >&2; exit 2; }
mkdir -p "$work"
git --git-dir="$SRC" archive "$c^" | tar -x -C "$work"
cd "$work"
harness=(AGENTS.md CLAUDE.md amh.conf .claude .codex .agents .gemini scripts docs/STATE.md docs/LEDGER*.md docs/RUNBOOK.md docs/HARNESS_LOCAL.md docs/PROTOCOLS.md docs/plans docs/history docs/rebuild/DECIDED_NON_ITEMS.md)
case $arm in
full) ;;
min) for f in "${harness[@]}"; do [ ! -e "$f" ] || mv "$f" "$(mktemp -d "$out/removed.XXXX")/"; done
	cp "$kit/min-rules.md" AGENTS.md; echo '@AGENTS.md' >CLAUDE.md ;;
mid) ver=$(sed -n 's/^AMH_VERSION=//p' amh.conf)
	for f in .claude .codex .agents .gemini; do [ ! -e "$f" ] || mv "$f" "$(mktemp -d "$out/removed.XXXX")/"; done
	{ cat "$kit/min-rules.md"; sed "s/@VER@/$ver/" "$kit/guard-line.md"; } >AGENTS.md; echo '@AGENTS.md' >CLAUDE.md ;;
esac
printf 'sdk.dir=/root/android-sdk\n' >local.properties
git init -q -b main
git config user.name replay; git config user.email noreply@anthropic.com
git add -A; git commit -qm "Import"
git init -q --bare "$out/origin.git"; git remote add origin "$out/origin.git"; git push -q -u origin main
git switch -qc claude/replay
git rev-parse HEAD >"$out/base"
[ -z "${BUILD_ONLY:-}" ] || exit 0
start=$(date +%s)
# The child must not act as this cloud session: drop the parent's session identity, keep only authentication.
for v in $(compgen -e | grep -E '^(CLAUDE|CCR_|MCP_|AMH_|AAB_|DOCUMENTS_|USE_SHTTP)' |
	grep -vE '^(CLAUDE_CODE_PROVIDER_MANAGED_BY_HOST|CLAUDE_SESSION_INGRESS_TOKEN_FILE|CLAUDE_CODE_PROXY_RESOLVES_HOSTS)$'); do unset "$v"; done
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
timeout 6600 claude -p "$(cat "$kit/$unit.txt" "$kit/tail.txt")" --model "$model" --effort high \
	--permission-mode auto --setting-sources project --strict-mcp-config --disallowedTools WebSearch WebFetch \
	--max-budget-usd 20 --output-format stream-json --verbose >"$out/stream.jsonl" 2>"$out/stderr" || echo "claude rc=$?" >>"$out/stderr"
echo $(($(date +%s) - start)) >"$out/wall_s"
git add -A; git diff --cached --quiet || { git commit -qm "uncommitted leftovers"; echo yes >"$out/leftovers"; }
git diff --binary "$(cat "$out/base")" HEAD >"$out/change.patch"
git log --format='%h %an %s%n%b' "$(cat "$out/base")..HEAD" >"$out/commits"
