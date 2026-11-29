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
| Full merge plus immediate standalone archival | Fewer repository settings | Freezes registry-facing release work; API/version mismatch unresolved | Reject for this increment |
| Monorepo development plus generated registry-facing projection | One implementation; existing installation route retained | Deterministic projection, package/CI ownership, installed compatibility | Preferred after qualification |
| Keep independent development in all three | Minimal immediate migration effort | Repeated fixes, tests and drift | Retain only temporarily for known consumers |
| Retire only duplicated NwauCore feature maintenance | Small reversible documentation change | Identify direct-Git consumers; preserve old identity and refs | First step |

GitHub [archival](https://docs.github.com/en/repositories/archiving-a-github-repository/archiving-repositories)
makes tags and releases read-only; it does not itself delete the existing source.
The gate is continued release ownership and a qualified registry handoff.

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
at the revisions above. After the execution environment returned, a clean
isolated checkout of candidate `46d3fd4e7fc82eb1283de96fe371b8050bb25aff`
was prepared with locked dev/test dependencies on Python 3.15.1.

- Ruff 0.17.3 `ruff check .`: passed.
- `python -m pytest -q tests/test_maintenance_configuration.py`: 3 passed.
- Metadata JSON, seven local Markdown links and `git diff --check`: passed.
- `CI=true .venv/bin/python -m pytest --maxfail=1 -q`: collection blocked in
  `tests/test_hardware_acceleration.py` because the native `nwau_py._rust`
  extension is not built in this environment. No full-suite pass is claimed.
- Julia `Pkg.test()`, native-library execution and installed-package/API
  comparisons remain unexecuted and are explicit migration gates.

The final documentation evidence update receives the same affected static and
maintenance checks. No native source, package manifest, dependency lock or
workflow changes are included. Current hosted checks and native prerequisites
remain required before integration or any package migration.
