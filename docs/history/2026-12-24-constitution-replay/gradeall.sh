#!/usr/bin/env bash
# gradeall.sh <label:unit:patch>...   two units side by side is what this machine holds
: "${S:?work directory holding src.git, kit/, runs/ and grade/}"; export SRC=$S/src.git
one(){ IFS=: read -r l u p <<<"$1"; s=$(date +%s); "$S/kit/grade.sh" "$u" "$p" "$S/grade/$l" >"$S/grade/$l.txt" 2>&1; echo "secs $(($(date +%s)-s))" >>"$S/grade/$l.txt"; }
while [ $# -gt 0 ]; do one "$1" & [ -z "${2:-}" ] || one "$2" & wait; shift; shift || true; done
