# Implementation Plan: Julia source and registry consolidation

## Phase 1: Reconcile source and consumers

- [x] Audit the three current source trees and registry route; record exact
  revisions and incompatible API details in [the assessment](consolidation-20261129.md).
- [x] Correct the local README's Julia requirement and distinguish the unreleased
  monorepo candidate from registered `0.1.0`.
- [ ] Integrate the reversible [NwauCore maintenance notice](https://github.com/edithatogo/NwauCore.jl/pull/13);
  preserve its UUID, history and any verified direct-Git consumers.
- [ ] Inventory actual installed consumers, lockfiles, supported platforms and
  callers of return values/keyword arguments; absence of access is an unknown.
- [ ] Independent review and receiving checks for this documentation increment.

## Phase 2: Qualify package and native contracts

- [~] Direct C-ABI loader, calculation and batch source exists in `src/c_abi.jl`;
  verify rather than reimplement it. Source presence is not native acceptance.
- [ ] Add differential installed-package cases for the assessment's API matrix,
  including errors, paths with spaces, environment configuration and file output.
- [ ] Decide and test a compatibility adapter or explicit versioned breaking
  change. Do not overwrite registered `0.1.0` semantics.
- [ ] Build the exact native library and run Julia `Pkg.test()` on Linux and
  macOS, with supported Julia versions and native-library provenance recorded.
- [ ] Retain Python/Rust numerical fixtures, pointer lifetime and ABI checks;
  separately qualify Arrow before describing it as an available transport.
- [ ] Map any consuming GUI actions to supported CLI invocations and compare
  outputs, failure behavior, side effects and recovery on identical fixtures.
- [ ] Automated review and checkpoint after the actual acceptance gates pass.

## Phase 3: One development source, preserved registry delivery

- [ ] Choose the minimal deterministic package-subtree projection; document
  branch protection, release owner, licence/notices, TagBot and General ownership.
- [ ] Compare a dry-run projection with the reviewed package tree. Do not dispatch
  writes, change the registry URL or alter historical tags in this track increment.
- [ ] Install the accepted candidate outside its checkout, upgrade from the old
  package and restore the prior exact pin on a disposable consumer.
- [ ] Publish only through the normal separately qualified release process,
  then verify receiving registry and consumer evidence.
- [ ] Reconcile duplicate maintenance after consumer disposition. Any repository
  archival remains separately gated; retain the registry source while required.
- [ ] Complete/checkpoint only with current release, CI and rollback evidence.
