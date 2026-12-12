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
| Julia manifest | Julia 1.x from 1.10 (`1.10.0 - 1` in General) | `>= 1.11` |
| Dependencies | Standard Test target | Adds Downloads/Libdl and native library requirement for C-ABI |
| Additional adapters | None in the small wrapper | Service, C-ABI and batch source |

Both National manifests say `0.1.0`; matching version text does not establish
parity. Actual consumer counts and direct-Git pins are unverified. The existing
Rust/Python checks do not establish that Julia `Pkg.test()` ran on this revision.

## Options and decision

| Option | Benefit | Cost / gate | Decision |
| --- | --- | --- | --- |
| Full merge plus immediate standalone archival | Fewer repository settings | Freezes registry-facing release work; API/version mismatch unresolved | Reject for this increment |
| Monorepo development plus native General repository/subdirectory route | One implementation and existing package-manager mechanism | Preserve registered trees/history, licence and release ownership; installed compatibility and rollback | Preferred after qualification |
| Generated registry-facing projection | Existing standalone delivery endpoint retained | Additional synchronization and drift control | Only if a documented consumer/release constraint requires it |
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

General documents [moving a registered package into a subdirectory](https://github.com/JuliaRegistries/General/blob/0bd989832b16c2d227e859ce84af74bf69292ae0/README.md#how-do-i-move-a-package-into-a-subdirectory-of-a-repository),
and [Pkg supports subdirectory installation](https://pkgdocs.julialang.org/v1/managing-packages/#Adding-a-package-in-a-subdirectory-of-a-repository).
Qualify those native mechanisms before building a projection workflow. The
existing General URL and both package identities remain unchanged during this
qualification; their retention is a consumer/release requirement, not a reason
to maintain independent feature development.

## Rust core ownership

The owner's follow-up selects MCHS consolidation with the Rust core as the
calculation authority. Neither standalone Julia repository contains a separate
advanced numerical implementation to transplant. Their source is the same thin
CLI wrapper; their remaining distinct concerns are package identity, historical
release availability and consumer compatibility.

| Capability or priority | Owner and current evidence | Remaining acceptance |
| --- | --- | --- |
| Calculation rules, shared validation and exact decimal arithmetic | `rust/crates/nwau-core`; existing core-first multi-stream and continuation tracks | Stream parity, rounding/scale, missingness and provenance gates remain with those owners |
| Acute 2026 and community mental health | Existing core source; acute 2026 C ABI exists, Julia currently exposes acute 2025; community MH needs boundary coverage | Extend the shared ABI and thin adapters where required; no Julia formula port |
| Batch and bootstrap | Existing Rust CPU/acceleration APIs and C ABI; Julia currently loops over scalar calls | Installed adapter coverage, shared numerical fixtures and precision |
| Hardware diagnostics | Core backend/device and invariant functions | Actual execution evidence; the GPU bootstrap path currently calls the CPU implementation, so no GPU-bootstrap acceptance is claimed |
| Arrow/table integration | Core Arrow/Parquet support; Julia row marshalling allocates an output vector | Buffer lifetime, copying, missingness and parity; source is not zero-copy Arrow evidence |
| CLI and service transport | Existing Python CLI and thin Julia adapters | Preserve current contracts and GUI/CLI parity; the Rust argument parser alone is not an operator executable |
| Registry delivery and rollback | Julia package/release boundary | Native General `repo`/`subdir` qualification and restoration of existing pins/trees |

The existing owners are [Rust core continuation](../rust_core_continuation_20260524/spec.md),
[core-first multi-stream](../rust_core_first_multi_stream_20261101/spec.md), and
[hardware qualification](../cross_platform_hardware_acceleration_matrix_20261101/plan.md).
The inventory is based on `rust/crates/nwau-core/src/lib.rs`,
`rust/crates/nwau-c-abi/src/lib.rs`, `rust/crates/nwau-core/src/accel/gpu.rs`,
the crate manifests and the Julia source at the pinned MCHS revision above.
Source presence, installed-consumer success, device execution and release
acceptance are separate evidence states. Preserve the dependency assurance
owner under [issue #424](https://github.com/edithatogo/mchs/issues/424).

Owned paths for this increment are this existing track, its `conductor/tracks.md`
entry and `julia-binding/README.md`.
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

### Independent review correction

The independent review reproduced 10 passing focused documentation tests on
base `48e94ccd77bfc847332df0bfbb89d2c59197c6b1` and 9 passing/1 failing on
candidate `2cf797324600be4b5f9e0281e547b38076c5803c`. The failing assertion was
`tests/test_julia_binding_track.py:145`: the README no longer contained the
existing CLI ownership wording. Commit
`e01158bc03254e3366f9a2461330a2d5e41ed75c` corrects that single sentence.
The same two test files then passed all 10 tests under Python 3.15.1 and pytest
9.2.0 in an isolated source export. This is documentation validation, not a
Julia or native execution receipt. Submitted GitHub approval remains a separate
gate; a review narrative does not stand in for that receipt.
