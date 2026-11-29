# Specification: Julia source consolidation and registry compatibility

## Objective

Consolidate development in MCHS: calculations in `rust/crates/nwau-core`, the
shared native boundary in `rust/crates/nwau-c-abi`, and the thin Julia package
in `julia-binding/`. Preserve installed package contracts during qualification.
Prefer General's native repository/subdirectory support for eventual delivery;
keep a standalone projection only if a documented release or consumer need
cannot be met by that existing mechanism.

The [29 November assessment](consolidation-20261129.md) supersedes the original
assumption that moving the files and archiving the registered repository would
complete this track. Native bindings already exist in source; their presence is
not evidence that the installed Julia package passed native CI.

## Contracts

1. Preserve `NationalWeightedActivityUnitWrapper` and UUID
   `58dad789-f56a-4ab3-a66f-c15139bf9cbe`. Do not rewrite the registered `0.1.0`
   tree or silently publish the different monorepo API under that version.
2. Preserve existing CLI/file behavior until an explicit compatibility decision
   and versioned migration are tested. Direct C-ABI, service and batch adapters
   are separately qualified capabilities; they do not require removing the
   subprocess adapter used by current consumers.
3. Test return types, keyword forwarding, commands, exceptions, exit diagnostics,
   environment overrides, paths and supported Julia versions against both
   installed packages outside either source tree. Add consumer-derived cases;
   matching source text alone is insufficient.
4. Bind native tests to the exact native library and source revision. Preserve
   units, numerical fixtures and buffer lifetime rules. Retain differential
   Python/Rust gates and Linux/macOS qualification. Arrow integration remains
   a future interoperability gate, not a claim about the current CSV boundary.
5. Qualify General's native `repo` and `subdir` route before adding a projection
   or synchronization workflow. Retain the registered history and trees, package
   licence, provenance, tests and release metadata. Identify who owns CI, tags,
   TagBot/registry submission and consumer verification before any registry
   change. Keep the current standalone route until replacement and rollback
   work; do not maintain a second feature implementation.
6. Retain old refs and an exact prior dependency pin for rollback. A new version
   may add a compatibility adapter or document a deliberate breaking migration;
   accepted consumers determine which option is sufficient.

## Rust core ownership and advanced priorities

Calculation rules, precision/rounding, shared validation, batch algorithms,
resampling and acceleration belong in `nwau-core`. `nwau-c-abi` exposes reviewed
contracts. Julia owns marshalling, process/service transport, diagnostics
presentation and compatibility. Retain a separate component only for a concrete
consumer or delivery boundary; it must not become another formula authority.

The standalone Julia repositories contain the same small CLI wrapper and no
distinct advanced calculator implementation to port. Reuse existing MCHS work:

- Stream promotion and exact arithmetic remain with the existing Rust core
  continuation and core-first multi-stream tracks.
- Acute 2026, community mental-health boundary coverage, decimal transport,
  shared batch/bootstrap and backend diagnostics need coverage at each exposed
  ABI and installed consumer, not new Julia calculation implementations.
- Arrow buffer interchange and actual hardware execution require their own
  lifetime, precision, parity and device evidence. The current Julia row loop
  does not establish zero-copy Arrow transport or GPU execution.

See the [ownership and evidence inventory](consolidation-20261129.md#rust-core-ownership)
for existing owners and limitations. Preserve numerical work owned by PR #418
and shared-costing/Dapane work owned by PR #411.

## GUI and CLI requirement

The Julia package has no owned GUI. Any MCHS application operation using this
binding must have an equivalent supported CLI path: calculation, configuration,
input selection, validation, results/diagnostics, export and recovery. Use the
existing core/CLI contract. A C-ABI function or a test script by itself does not
prove an operator can perform the corresponding GUI action from the CLI.

## Boundaries and completion

The first increment reconciles documentation; its follow-up adds a synthetic
installed-consumer script and read-only qualification workflow. No registry URL,
version, UUID, package implementation, accepted dependency, release workflow or
repository visibility changes. Archival is a later lifecycle decision after
consumer and release evidence, not an implementation shortcut. The standalone
repository remains usable while it is the General registry source.

Complete the track only with installed package/API evidence, native Julia runs,
licence/provenance retention, current receiving checks, a tested delivery route
and a demonstrated rollback. Existing Rust/Python CI does not substitute for
`Pkg.test()` on the Julia package.
