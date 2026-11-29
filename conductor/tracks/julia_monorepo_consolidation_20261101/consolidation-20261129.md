# Julia consolidation assessment — 29 November 2026

## Verified source snapshot

| Repository | Revision | Role |
| --- | --- | --- |
| [NwauCore.jl](https://github.com/edithatogo/NwauCore.jl) | `35490a07b15c8a0919eed59eb887732db5bca0e5` | Earlier name, UUID `69dd8659-98b3-47a3-b428-c6dad20e2275` |
| [NationalWeightedActivityUnitWrapper.jl](https://github.com/edithatogo/NationalWeightedActivityUnitWrapper.jl) | `5a7851d20f6f8f8fa39ff0519563b0412811c3a4` | Current standalone registry source |
| [mchs/julia-binding](https://github.com/edithatogo/mchs/tree/48e94ccd77bfc847332df0bfbb89d2c59197c6b1/julia-binding) | `48e94ccd77bfc847332df0bfbb89d2c59197c6b1` | Development candidate with CLI, service and native adapters |

The two standalone implementations are identical after module-name substitution.
The [General package record](https://github.com/JuliaRegistries/General/blob/master/N/NationalWeightedActivityUnitWrapper/Package.toml)
points to the standalone URL and UUID `58dad789-f56a-4ab3-a66f-c15139bf9cbe`.
The observed `0.1.0` registry tree is `bb22d4bd44689549064bd441092fd540b5d852cf`;
it corresponds to standalone commit `56ddec5ae29513e80717d4625f82c024a211c949`.
Registry release evidence is distinct from a GitHub Releases listing.

## Package parity remains open

| Contract | Registered/standalone implementation | Monorepo candidate |
| --- | --- | --- |
| `calculate` result | Output path `String` | `CalculationResult` |
| Interpreter/module overrides | `python=`, `cli_module=` keywords | `adapter=CliFileAdapter(...)` |
| Commands | Generic subcommand forwarded | Acute, ED and non-admitted allowlist |
| Failed command | Process exception | Captured diagnostics; error by default, `check=false` inspection |
| Julia manifest | 1.10 compatibility | `>= 1.11` |
| Dependencies | Standard Test target | Adds Downloads/Libdl and native library requirement for C-ABI |
| Additional adapters | None in the small wrapper | Service, C-ABI and batch source |

Both National manifests say `0.1.0`; matching version text does not establish
parity. Actual consumer counts and direct-Git pins are unverified. The existing
Rust/Python checks do not establish that Julia `Pkg.test()` ran on this revision.

## Options and decision

| Option | Benefit | Cost / gate | Decision |
| --- | --- | --- | --- |
| Full merge plus immediate standalone archival | Fewer repository settings | Breaks the current registry route; API/version mismatch | Reject for this increment |
| Monorepo development plus generated registry-facing projection | One implementation; existing installation route retained | Deterministic projection, package/CI ownership, installed compatibility | Preferred after qualification |
| Keep independent development in all three | Minimal immediate migration effort | Repeated fixes, tests and drift | Retain only temporarily for known consumers |
| Retire only duplicated NwauCore feature maintenance | Small reversible documentation change | Identify direct-Git consumers; preserve old identity and refs | First step |

All three repositories are public. Preserve each existing licence and notices;
a shared owner is not a relicensing decision. Source movement must retain origin
commits and the exact registered tree. Do not fold registry administration into
ordinary source CI or assume existing security/release checks execute Julia tests.

Rollback for this increment is a documentation revert. Later consumer migration
must restore the old package name/UUID, version or Git pin and configuration;
keep the previous release available until that restoration has been exercised.

Owned paths for this increment are this existing track and `julia-binding/README.md`.
PR #411 owns unrelated Dapane/shared-costing roadmap files; #418 owns numerical
property work. This increment does not take over those branches or alter their
tracks. `archive-govt-nz` and its donor lanes are excluded.

## Validation record

This is a documentation candidate. Source files and package manifests were read
at the revisions above. JSON and changed-text structure can be checked through
the connector, but the local execution environment became unavailable before
Ruff, pytest or Julia package validation for this candidate. Those checks are
not reported as passed; preserve required hosted checks and independent review.
No native source, package manifest or workflow is modified here.
