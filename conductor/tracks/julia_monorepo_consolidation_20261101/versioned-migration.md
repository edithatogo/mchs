# Versioned Julia migration — 29 November 2026

## Decision

Use the existing registered name and UUID
`58dad789-f56a-4ab3-a66f-c15139bf9cbe`, but designate the unreleased monorepo
candidate 0.2.0. The incompatible API already exists in MCHS; do not change
its return semantics or duplicate its implementation solely to match 0.1.0.
This is a proposed breaking pre-1.0 transition, not publication or approval
to migrate actual consumers. Keep 0.1.0 and the NwauCore direct-Git UUID
`69dd8659-98b3-47a3-b428-c6dad20e2275` accessible.

| Contract | Registered 0.1.0 | Unreleased 0.2.0 |
| --- | --- | --- |
| Return | Path String | CalculationResult; use .output_csv |
| Overrides | python, cli_module keywords | CliFileAdapter(python=..., cli_module=...) |
| Commands | Generic subcommand | Existing explicit allowlist; no new commands |
| Failure | ProcessFailedException | ErrorException by default; check=false yields diagnostics |
| Julia | 1.10 or newer | 1.11 or newer; no claim for 1.10 |
| Default configuration | Precompiled environment snapshot | Resolve at adapter construction; explicit overrides win |

No formulas, native ABI, lockfiles, old repository source, registry metadata,
published versions or release permissions are changed by this increment.
Use native General repo/subdir delivery after history and consumer acceptance;
do not introduce a projection pipeline without a demonstrated need.

## Reproduced defect and regression gate

[Run 46256160664](https://github.com/edithatogo/mchs/actions/runs/46256160664)
at exact head `1b085a93528a1d8e4e0d6708ee95664e3d9436b8` records
`environment_override_after_precompile = false` on both representative
configurations for all three routes. This is the observed negative baseline.
The test-first commit adds constructor/fallback/explicit-precedence assertions
and requires the candidate's real child process to use the fresh environment
following separate precompilation. The implementation moves the ENV lookup
into the keyword defaults without changing the calculation or transport
contract. The local execution environment lacks Julia and cannot resolve the
download or GitHub hosts, so the new test-first commit was not independently
executed here; its green evidence must come from hosted CI. No passed new-head
runtime claim is made.

## Bounded consumer search

On 29 November 2026 GitHub indexed code search with per_page=100 returned
the following complete result pages (complete search responses do not mean
complete consumer coverage):

| Query, exact quoted term | Account-scoped count (user:edithatogo) | Global count | Observed matches |
| --- | ---: | ---: | --- |
| Registered UUID | 8 | 10 | MCHS/standalone metadata and General records |
| NwauCore UUID | 1 | 1 | Standalone Project.toml |
| using NationalWeightedActivityUnitWrapper | 6 | not searched | Package tests/docs and MCHS parity/track tests |
| using NwauCore | 2 | not searched | Standalone tests/docs |
| github.com/edithatogo/NwauCore.jl | not searched | 6 | Citation and ecosystem inventories |
| github.com/edithatogo/NationalWeightedActivityUnitWrapper.jl | not searched | 13 | Registry, MCHS release records, citation and ecosystem inventories |

No external executable consumer Project/Manifest dependency pin was identified
in these results. The registry and ecosystem catalogues are not proof of an
installed consumer. Indexing, unindexed branches, inaccessible private repos,
local projects, downloads, indirect pins and external installations are
unobserved; do not infer zero consumers. No pin or catalogue was changed.

## Next gates

1. Qualify the 0.2.0 candidate at its exact head with the existing hosted
   installed-consumer matrix. Require a true runtime environment receipt,
   native tests, old-route observations and exact restoration of 0.1.0.
2. Obtain consumer disposition; inventory local/private installations and
   direct-Git pins with their owners. Preserve or migrate each separately.
3. Qualify supported Julia versions/platforms and native binary distribution,
   including Windows. Keep 1.10 on the old release unless separately tested.
4. Demonstrate preservation of the original registered tree in the destination
   history and a registry-resolution rollback before a General repo/subdir
   change. Review release ownership, licence, provenance and TagBot route.
5. Integrate sequentially after independent exact-head review and required
   checks, then verify receiving default branch. Retire standalone development
   only after delivery and consumer acceptance. Keep migration_accepted false
   until those gates are met.
