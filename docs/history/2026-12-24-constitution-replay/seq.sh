#!/usr/bin/env bash
# seq.sh <unit-arm>...   one replay after another, each in the same path
: "${S:?work directory holding src.git, kit/, runs/ and grade/}"; export SRC=$S/src.git
for x in "$@"; do "$S/kit/run.sh" "${x%-*}" "${x#*-}" "$S/runs/$x" >"$S/runs/$x.log" 2>&1; echo "$x run.sh rc=$?"
	mv /home/user/work/app "$S/runs/$x/tree"
	tail -1 "$S/runs/$x/stream.jsonl" | python3 -I -c 'import json,sys; d=json.loads(sys.stdin.read()); print({k:d.get(k) for k in("subtype","is_error","total_cost_usd","num_turns","duration_ms")}, d.get("usage",{}).get("output_tokens"), list(d.get("modelUsage",{})), "denials",len(d.get("permission_denials",[])))'
done
