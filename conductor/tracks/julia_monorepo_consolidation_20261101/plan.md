# Implementation Plan: Julia source and registry consolidation

## Phase 1: Reconcile source and consumers

- [x] Audit the three current source trees and registry route; record exact
  revisions and incompatible API details in [the assessment](consolidation-20261129.md).
- [x] Correct the local README's Julia requirement and distinguish the unreleased
  monorepo candidate from registered `0.1.0`.
- [x] Correct the README wording regression in commit `e01158bc03254e3366f9a2461330a2d5e41ed75c`;
  all ten focused maintenance/Julia documentation tests passed locally.
- [x] Record MCHS/Rust core ownership, inventory standalone priorities and prefer
  native General subdirectory delivery over an unproven projection requirement.
- [ ] Integrate the reversible [NwauCore maintenance notice](https://github.com/edithatogo/NwauCore.jl/pull/13);
  preserve its UUID, history and any verified direct-Git consumers.
- [ ] Inventory actual installed consumers, lockfiles, supported platforms and
  callers of return values/keyword arguments; absence of access is an unknown.
  Indexed GitHub search found no downstream dependency pin; see [bounded inventory](versioned-migration.md).
- [ ] Independent review and receiving checks for this documentation increment.

## Phase 2: Qualify package and native contracts

- [~] Direct C-ABI loader, calculation and batch source exists in `src/c_abi.jl`;
  verify rather than reimplement it. Source presence is not native acceptance.
- [~] Implemented the [installed-consumer qualification](native-acceptance.md)
  script and read-only CI workflow, including errors, paths with spaces,
  environment configuration, file output and exact temporary-environment
  restoration. Both representative configurations passed on #426 at
  `1b085a93528a1d8e4e0d6708ee95664e3d9436b8`; exact artifacts inspected.
  Rerun at the versioned candidate head and receiving base before acceptance.
- [~] Select an explicit versioned breaking change: unreleased 0.2.0, existing
  UUID, documented 0.1.0 migration, strict runtime ENV regression tests.
  [Decision and evidence](versioned-migration.md). New-head execution and
  real-consumer disposition remain open. Do not overwrite registered 0.1.0.
  - [ ] Add differential installed-package cases for the assessment's API matrix,
  including errors, paths with spaces, environment configuration and file output.
- [ ] Decide and test a compatibility adapter or explicit versioned breaking
  change. Do not overwrite registered `0.1.0` semantics.
- [ ] Build the exact native library and run Julia `Pkg.test()` on Linux and
  macOS, with supported Julia versions and native-library provenance recorded.
- [~] Extend the existing qualification workflow to Windows and stage a digest-verified
  binary outside the checkout; [native delivery qualification](native-delivery-qualification.md).
  New receiving-head execution and licence/notice/dependency assurance remain open.
- [ ] Retain Python/Rust numerical fixtures, pointer lifetime and ABI checks;
  separately qualify Arrow before describing it as an available transport.
- [ ] Reconcile the existing advanced core capabilities with installed adapter
  coverage: acute 2026, community mental health, decimal transport, shared batch,
  bootstrap and backend diagnostics. Extend existing core/ABI contracts where
  needed; retain their owning tracks and numerical acceptance gates.
- [ ] Map any consuming GUI actions to supported CLI invocations and compare
  outputs, failure behavior, side effects and recovery on identical fixtures.
- [ ] Automated review and checkpoint after the actual acceptance gates pass.

## Phase 3: One development source, preserved registry delivery

- [ ] Qualify native `Pkg.add` repository/subdirectory installation and General's
  `repo`/`subdir` route. Verify preservation and restoration of registered trees,
  licence/notices, release ownership, branch protection and TagBot configuration.
- [ ] Use a deterministic projection only if a documented consumer or release
  constraint defeats native subdirectory delivery. Compare its dry-run tree if
  needed; do not change registry metadata or historical tags in this increment.
- [ ] Install the accepted candidate outside its checkout, upgrade from the old
  package and restore the prior exact pin on a disposable consumer.
- [ ] Publish only through the normal separately qualified release process,
  then verify receiving registry and consumer evidence.
- [ ] Reconcile duplicate maintenance after consumer disposition. Any repository
  archival remains separately gated; retain the registry source while required.
- [ ] Complete/checkpoint only with current release, CI and rollback evidence.
