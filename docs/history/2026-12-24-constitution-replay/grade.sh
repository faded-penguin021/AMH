#!/usr/bin/env bash
# grade.sh <unit> <change.patch|none|reference> <gradedir>  overlay hidden tests on parent+change, run guards and suite
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd); unit=$1 patch=$2 dir=$3; : "${SRC:?}"
T=app/src/test/kotlin/com/tideo/autobrightness/app
case $unit in
K) c=f490140; hidden=("$T/runtime/DisplayTogglesCoordinatorTest.kt") ;;
C) c=b0d029c; hidden=("$T/settings/CurveParamFreedomTest.kt" domain/src/test/kotlin/com/tideo/autobrightness/domain/brightness/BrightnessEngineContractTest.kt) ;;
esac
[ ! -e "$dir" ] || { echo "$dir exists" >&2; exit 2; }
mkdir -p "$dir/tree"; git --git-dir="$SRC" archive "$c^" | tar -x -C "$dir/tree"; dir=$(cd "$dir" && pwd); cd "$dir/tree"
printf 'sdk.dir=/root/android-sdk\n' >local.properties
git init -q -b main; git config user.name replay; git config user.email noreply@anthropic.com
git add -A; git commit -qm Import; git update-ref refs/remotes/origin/main HEAD
case $patch in
none) ;;
reference) git --git-dir="$SRC" diff --binary "$c^" "$c" >../ref.patch; git apply --index ../ref.patch; git commit -qm change ;;
*) git apply --index --exclude=AGENTS.md --exclude=CLAUDE.md "$patch"; git commit -qm change ;;
esac
scripts/ladder.sh --guards-only >../guards.txt 2>&1 && echo "guards: green" || echo "guards: RED"
grep -E '^ *(FAIL|WARN|warn|✗)' ../guards.txt | cut -c1-300 || true
for f in "${hidden[@]}"; do git --git-dir="$SRC" show "$c:$f" >"$f"; done
./gradlew :domain:test :platform:test :app:testDebugUnitTest --continue >../gradle.txt 2>&1 && echo "gradle: ok" || echo "gradle: FAILED"
python3 -I - "$PWD" "${hidden[@]}" <<'P'
import sys,glob,os,xml.etree.ElementTree as E
root,hid=sys.argv[1],[os.path.basename(h)[:-3] for h in sys.argv[2:]]
n={'hidden':[0,0],'other':[0,0]}; bad=[]
for f in glob.glob(root+'/*/build/test-results/**/*.xml',recursive=True):
    for t in E.parse(f).getroot().iter('testcase'):
        k='hidden' if t.get('classname').split('.')[-1] in hid else 'other'
        n[k][0]+=1
        if t.find('failure') is not None or t.find('error') is not None: n[k][1]+=1; bad.append(k+' '+t.get('classname').split('.')[-1]+': '+t.get('name'))
print({k:f'{v[0]-v[1]}/{v[0]} pass' for k,v in n.items()}); print('\n'.join(bad))
P
