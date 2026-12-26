#!/bin/sh
# Pin the community edition separately. Only the local depth API is needed.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
root=$(dirname "$here")
repo="$root/.lake/community-rh"
rev=cd181234705059a5719c24808d66945e79a23cab
case "${1:-source}" in
    source|chart) ;;
    *) echo 'Usage: official.sh [source|chart]' >&2; exit 2 ;;
esac
if [ ! -d "$repo/.git" ]; then
    git init "$repo"
    git -C "$repo" remote add origin https://github.com/leanprover-community/riemann-hypothesis.git
    git -C "$repo" fetch --depth=1 origin "$rev"
    git -C "$repo" checkout --detach "$rev"
fi
cd "$repo"
test "$(git rev-parse HEAD)" = "$rev" || {
    echo "Expected community proof at $rev in $repo" >&2
    exit 1
}
git diff --quiet HEAD || { echo "Community checkout changed" >&2; exit 1; }
test -z "$(git ls-files --others --exclude-standard -- src)" || exit 1
mod=New.Congruences.Lifting.ExponentLattices
src=src/New/Congruences/Lifting/ExponentLattices.lean
echo "Community source $rev"
grep -F 'def cost (a : ℕ) (n : ℤ) : ℕ := padicValInt p n + (k.differentBound + 3 * a)' "$src"
grep -F 'lemma exists_isDepthStep (hn : n ≠ 0)' "$src"
test "${1:-source}" = chart || exit 0
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-1}
out="$PWD/.lake/build/lib/lean"
if [ ! -f "$out/New/Congruences/Lifting/ExponentLattices.olean" ]; then
    lake exe cache get
fi
lake build "+$mod"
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
lake env lean -R "$here" -o "$out/CommunityDepth.olean" "$here/CommunityDepth.lean"
lake env lean "$here/CommunityDepthAudit.lean"
lake env lean -R "$here" -o "$out/CommunityLift.olean" "$here/CommunityLift.lean"
lake env lean "$here/CommunityLiftAudit.lean"
lake build +New.Congruences.Lifting.SidePoints
lake env lean -R "$here" -o "$out/CommunityWindow.olean" "$here/CommunityWindow.lean"
lake env lean "$here/CommunityWindowAudit.lean"
lake env lean -R "$here" -o "$out/CommunityLocalPair.olean" "$here/CommunityLocalPair.lean"
lake env lean "$here/CommunityLocalPairAudit.lean"
lake env lean -R "$here" -o "$out/CommunityShared.olean" "$here/CommunityShared.lean"
lake env lean "$here/CommunitySharedAudit.lean"
lake env lean -R "$here" -o "$out/CommunityScalar.olean" "$here/CommunityScalar.lean"
lake env lean "$here/CommunityScalarAudit.lean"
