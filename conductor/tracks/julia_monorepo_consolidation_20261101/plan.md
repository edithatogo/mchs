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
- [x] Integrate the reversible [NwauCore maintenance notice](https://github.com/edithatogo/NwauCore.jl/pull/13);
  merged as `011f7d390877f0bb85b79d9b06a02846d9ae3f2e` on 1 December 2026.
  Its UUID, history and direct-Git consumer compatibility remain preserved.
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
- [x] Build the exact native library and run installed Julia `Pkg.test()` at
  `cf497a60bc8ea7a5c87723679456edb2cb6c22d7` on Linux 1.11.9, macOS 1.13.4
  and Windows 1.13.4. [Historical jobs and evidence](core-diagnostics.md).
- [ ] Qualify #431's conflict-resolution head with fresh three-platform
  installed-consumer results and ordinary PR CI; retain exact source, package
  tree and native provenance in the workflow receipts.
- [~] Extend the existing qualification workflow to Windows and stage a digest-verified
  binary outside the checkout; [native delivery qualification](native-delivery-qualification.md).
  New receiving-head execution and licence/notice/dependency assurance remain open.
- [ ] Retain Python/Rust numerical fixtures, pointer lifetime and ABI checks;
  separately qualify Arrow before describing it as an available transport.
- [x] Expose the existing Rust bootstrap and diagnostic contracts through the
  thin Julia adapter; historical three-platform tests pass 16/16 at `cf497a60`.
  This establishes no GPU-execution, native-distribution or migration acceptance.
- [~] Reconcile the existing advanced core capabilities with installed adapter
  coverage: acute 2026, community mental health, decimal transport, shared batch,
  bootstrap and backend diagnostics. Extend existing core/ABI contracts where
  needed; retain their owning tracks and numerical acceptance gates. Bootstrap
  and diagnostics are implemented; acute 2026, community mental health, decimal
  transport and genuinely accelerated batch remain held.
- [ ] Map any consuming GUI actions to supported CLI invocations and compare
  outputs, failure behavior, side effects and recovery on identical fixtures.
- [ ] Automated review and checkpoint after the actual acceptance gates pass.

## PR #431 receiving actions (12 December 2026)

- [x] Reconcile master's track index, native-acceptance notes and plan with the
  bootstrap/diagnostics child; retain registered-history and synthetic-transfer
  evidence and remove duplicate API-matrix/version-decision actions.
- [x] Reconcile the partial-result PR comment with all three successful installed
  jobs and successful ordinary CI at the original head. The original Codex
  review completed without findings; no unresolved inline threads were present.
- [x] Independently review the merged bootstrap/diagnostic adapter against the
  native C ABI, buffer lifetime, string bounds and retained tests; no actionable
  regressions found. Hosted runtime execution remains a separate check.
- [x] Run local Ruff lint/format and the 20 focused Julia/track tests; retain
  the full-suite collection limitation in [the validation record](core-diagnostics.md).
- [ ] Record the updated head's hosted results on #431.
- [ ] Merge #431 through squash auto-merge when GitHub's required checks and
  merge conditions pass. The PR records the live auto-merge and check state.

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
