# Specification: Julia source consolidation and registry compatibility

## Objective

Develop the Julia wrapper in `julia-binding/` while preserving installed package
contracts and the General registry route. Reduce duplicate maintenance of
`NwauCore.jl` first. Qualify a single development source and a deterministic
standalone release projection only after the API and installation gates pass.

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
5. Choose the smallest deterministic release projection after qualification:
   keep the registry-facing repository and publish only the accepted package
   subtree with its licence, provenance, tests and release metadata. Identify
   who owns CI, tags, TagBot/registry submission and consumer verification before
   enabling any sync. No second hand-maintained implementation.
6. Retain old refs and an exact prior dependency pin for rollback. A new version
   may add a compatibility adapter or document a deliberate breaking migration;
   accepted consumers determine which option is sufficient.

## GUI and CLI requirement

The Julia package has no owned GUI. Any MCHS application operation using this
binding must have an equivalent supported CLI path: calculation, configuration,
input selection, validation, results/diagnostics, export and recovery. Use the
existing core/CLI contract. A C-ABI function or a test script by itself does not
prove an operator can perform the corresponding GUI action from the CLI.

## Boundaries and completion

This increment changes documentation and qualification planning only. No registry
URL, version, UUID, package implementation, accepted dependency, release workflow
or repository visibility changes. Archival is a later lifecycle decision after
consumer and release evidence, not an implementation shortcut. The standalone
repository remains usable while it is the General registry source.

Complete the track only with installed package/API evidence, native Julia runs,
licence/provenance retention, current receiving checks, a tested release projection
and a demonstrated rollback. Existing Rust/Python CI does not substitute for
`Pkg.test()` on the Julia package.
