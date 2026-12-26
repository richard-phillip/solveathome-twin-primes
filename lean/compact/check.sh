#!/bin/sh
# Check only the compact local chart and its dependencies, with its own Mathlib.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
root=$(dirname "$here")
repo="$root/.lake/compact-source"
url=https://github.com/lsernau/grh-lean.git
rev=72fead102f663d5c7a407964a13dc0cf9d977207
if [ ! -d "$repo/.git" ]; then
    git clone --filter=blob:none --no-checkout "$url" "$repo"
    git -C "$repo" sparse-checkout set grh-compact
    git -C "$repo" checkout --detach "$rev"
fi
test "$(git -C "$repo" rev-parse HEAD)" = "$rev" || {
    echo "Expected compact proof at $rev in $repo" >&2
    exit 1
}
git -C "$repo" diff --exit-code HEAD -- grh-compact
test -z "$(git -C "$repo" ls-files --others --exclude-standard -- grh-compact/src)" || {
    echo "The compact source tree includes untracked modules." >&2
    exit 1
}
# A change in the scalar law requires a fresh comparison, even for the quick check.
grep -Eq '^def Lift[.]KummerChart[.]cost a n := padicValInt p n \+ \([a-zA-Z]+ \+ 3 \* a\)$' \
    "$repo/grh-compact/src/New/Lift/ExponentLattices.lean"
cd "$repo/grh-compact"
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-1}
if [ ! -f .lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean ]; then
    lake exe cache get
fi
out="$PWD/.lake/build/lib/lean"
mkdir -p "$out/Core"
lake env lean -R "$root" -o "$out/Core/MarkedDepth.olean" "$root/Core/MarkedDepth.lean"
lake env lean "$here/CoreAudit.lean"
lake env lean -R "$root" -o "$out/Core/TwinDepth.olean" "$root/Core/TwinDepth.lean"
lake env lean "$here/TwinAudit.lean"
lake env lean -R "$root" -o "$out/Core/TwinSchedule.olean" "$root/Core/TwinSchedule.lean"
lake env lean "$here/ScheduleAudit.lean"
lake env lean -R "$root" -o "$out/Core/PairCover.olean" "$root/Core/PairCover.lean"
lake env lean "$here/CoverAudit.lean"
lake env lean -R "$root" -o "$out/Core/LocalPair.olean" "$root/Core/LocalPair.lean"
lake env lean "$here/LocalPairAudit.lean"
lake env lean -R "$root" -o "$out/Core/SharedDegree.olean" "$root/Core/SharedDegree.lean"
lake env lean "$here/SharedAudit.lean"
lake env lean -R "$root" -o "$out/Core/SharedSuccessor.olean" "$root/Core/SharedSuccessor.lean"
lake env lean "$here/SuccessorAudit.lean"
lake env lean -R "$root" -o "$out/Core/SharedEscape.olean" "$root/Core/SharedEscape.lean"
lake env lean "$here/EscapeAudit.lean"
case "${1:-arithmetic}" in
    arithmetic) exit 0 ;;
    chart) lake build +New.Lift.ExponentLattices ;;
    *) echo 'Usage: check.sh [arithmetic|chart]' >&2; exit 2 ;;
esac
lake env lean -R "$here" -o "$out/ChartDepth.olean" "$here/ChartDepth.lean"
lake env lean "$here/Audit.lean"
lake env lean -R "$here" -o "$out/TwinChart.olean" "$here/TwinChart.lean"
lake env lean "$here/TwinChartAudit.lean"
lake env lean -R "$here" -o "$out/SharedChart.olean" "$here/SharedChart.lean"
lake env lean "$here/SharedChartAudit.lean"
lake build +New.Lift.HodgeExpansion
lake env lean -R "$here" -o "$out/TwinLift.olean" "$here/TwinLift.lean"
lake env lean "$here/TwinLiftAudit.lean"
