#!/usr/bin/env bash
# Read-only rehearsal: all clones, tags, commits and registry variants are disposable.
set -euo pipefail
export GIT_TERMINAL_PROMPT=0
export JULIA_PKG_SERVER=""
export JULIA_PKG_USE_CLI_GIT=true
export JULIA_PKG_PRECOMPILE_AUTO=0
export JULIA_LOAD_PATH="@:@stdlib"

receiver=$(git rev-parse --show-toplevel)
revision=$(git rev-parse HEAD)
receiver_tree=$(git rev-parse HEAD^{tree})
candidate_tree=$(git rev-parse HEAD:julia-binding)
script="$receiver/scripts/rehearse_julia_registry_resolution.jl"
evidence="$receiver/registry-history-evidence"
mkdir -p "$evidence"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

donor_url=https://github.com/edithatogo/NationalWeightedActivityUnitWrapper.jl.git
donor_head=5a7851d20f6f8f8fa39ff0519563b0412811c3a4
release=56ddec5ae29513e80717d4625f82c024a211c949
registered_tree=bb22d4bd44689549064bd441092fd540b5d852cf
tag_object=b351c6ed230d164e37a608d6c3764e9efd72e11b
legacy_tag=refs/tags/julia-legacy/NationalWeightedActivityUnitWrapper/v0.1.0

git clone --no-local "$donor_url" "$scratch/donor"
test "$(git -C "$scratch/donor" rev-parse refs/heads/main)" = "$donor_head"
test "$(git -C "$scratch/donor" rev-parse refs/tags/v0.1.0)" = "$tag_object"
test "$(git -C "$scratch/donor" rev-parse refs/tags/v0.1.0^{commit})" = "$release"
test "$(git -C "$scratch/donor" rev-parse "$release^{tree}")" = "$registered_tree"
test "$(git -C "$scratch/donor" rev-list --count "$release")" = 7
git -C "$scratch/donor" merge-base --is-ancestor "$release" "$donor_head"

git clone --no-local --no-tags "$receiver" "$scratch/rehearsal"
test "$(git -C "$scratch/rehearsal" rev-parse HEAD)" = "$revision"
git -C "$scratch/rehearsal" switch -c qualification-history
git -C "$scratch/rehearsal" fetch --no-tags "$scratch/donor" \
  refs/heads/main:refs/remotes/donor/main "refs/tags/v0.1.0:$legacy_tag"
git -C "$scratch/rehearsal" \
  -c user.name="Qualification only" -c user.email="qualification@example.invalid" \
  -c commit.gpgsign=false merge -s ours --allow-unrelated-histories --no-edit "$donor_head"

git clone --no-local --single-branch --branch qualification-history "$scratch/rehearsal" "$scratch/fresh"
test ! -f "$scratch/fresh/.git/objects/info/alternates"
test "$(git -C "$scratch/fresh" rev-parse HEAD^1)" = "$revision"
test "$(git -C "$scratch/fresh" rev-parse HEAD^2)" = "$donor_head"
test "$(git -C "$scratch/fresh" rev-parse HEAD^{tree})" = "$receiver_tree"
test "$(git -C "$scratch/fresh" rev-parse HEAD:julia-binding)" = "$candidate_tree"
git -C "$scratch/fresh" merge-base --is-ancestor "$release" HEAD
test "$(git -C "$scratch/fresh" rev-parse "$release^{tree}")" = "$registered_tree"
test "$(git -C "$scratch/fresh" cat-file -t "$registered_tree")" = tree
test "$(git -C "$scratch/fresh" rev-parse "$legacy_tag")" = "$tag_object"
test "$(git -C "$scratch/fresh" rev-parse "$legacy_tag^{commit}")" = "$release"

{
  printf 'receiver_revision=%s\n' "$revision"
  printf 'receiver_tree=%s\n' "$receiver_tree"
  printf 'candidate_tree=%s\n' "$candidate_tree"
  printf 'donor_head=%s\n' "$donor_head"
  printf 'registered_release=%s\n' "$release"
  printf 'registered_tree=%s\n' "$registered_tree"
  printf 'original_tag_object=%s\n' "$tag_object"
  printf 'synthetic_merge=%s\n' "$(git -C "$scratch/fresh" rev-parse HEAD)"
  printf 'fresh_clone_tree_and_ancestry_verified=true\n'
  printf 'actual_history_import=false\n'
  printf 'registry_mutation=false\n'
} > "$evidence/history.txt"

# Each route has an independent depot. No package server can mask missing Git objects.
for route in original relocated_old relocated_candidate restored_original; do
  route_dir="$scratch/$route"
  mkdir -p "$route_dir/depot" "$route_dir/project"
  JULIA_DEPOT_PATH="$route_dir/depot:" julia --startup-file=no \
    "$script" "$route" "$route_dir" "$scratch/donor" "$scratch/fresh" \
    "$candidate_tree" "$evidence/$route.toml" 2>&1 | tee "$evidence/$route.log"
done
