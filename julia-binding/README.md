# NationalWeightedActivityUnitWrapper

## Package migration status

This directory is the MCHS development candidate. The General registry still
points to the [standalone package](https://github.com/edithatogo/NationalWeightedActivityUnitWrapper.jl).
The unreleased MCHS candidate declares version `0.2.0` under the registered
package's existing UUID. This is an explicit breaking pre-1.0 version transition,
not an overwrite of the registered `0.1.0` tree. Existing consumers can keep
their exact old pin. See the
[source and compatibility assessment](../conductor/tracks/julia_monorepo_consolidation_20261101/consolidation-20261129.md)
before changing an installation, registry entry or release.

MCHS is the development home for the consolidated package. Calculation rules,
precision, shared validation, batch algorithms and acceleration belong in
`rust/crates/nwau-core`; `nwau-c-abi` exposes the shared native boundary.
Julia provides marshalling, transport and consumer compatibility. Native source
presence does not establish that a stream or installed package is qualified.

The existing CLI/file adapter invokes the Python `nwau_py` CLI and preserves its
current consumer contract while Rust stream promotion is qualified. The direct
C-ABI adapter calls the Rust core. Neither route reimplements formulas in Julia.

## What this package provides

- `CliFileAdapter` for local CLI/file execution against the shared core
- `ServiceAdapter` for opaque JSON service handoff experiments
- `calculate(...)` for generic CLI/file execution
- `calculate_acute(...)`, `calculate_ed(...)`, and `calculate_non_admitted(...)`
  convenience helpers
- `interop_contract(...)` to persist the shared CLI/file contract emitted by the
  Python CLI
- `execute_service_request(...)` to POST a JSON request file and write the raw
  JSON response without interpreting calculator payloads
- Experimental direct C-ABI functions and batch helpers in `src/c_abi.jl`;
  these require a separately built `libnwau_c_abi` and native qualification

## Contract

The wrapper shells out to:

```text
python -m nwau_py.cli.main <subcommand> <input_csv> --output <output_csv>
```

Optional arguments are forwarded when supplied:

- `--year`
- `--params`

For this CLI/file route, Julia coordinates file paths and process execution;
the Python entry point retains its current validation and calculation behavior.
The native adapter delegates calculation to the Rust core instead.

The CLI/file adapter captures stdout, stderr, exit code, input path, output
path, and the exact command vector in a `CalculationResult`. Non-zero exits
raise by default so callers do not accidentally treat a failed shared-core run
as a completed calculation; pass `check = false` when a caller needs to inspect
failure diagnostics directly.

## Requirements

- Julia 1.11 or newer, as declared in `Project.toml`
- Python 3 with the `nwau_py` package available on the selected interpreter
- The archived calculator data under `archive/sas/<YEAR>/`

The wrapper defaults to `python3` and `nwau_py.cli.main`, but both can be
overridden through environment variables. In the 0.2.0 candidate, defaults
are resolved each time a new `CliFileAdapter()` is constructed, including
after precompilation. Explicit adapter arguments take precedence; an existing
adapter retains its own settings.


```julia
ENV["NWAU_PYTHON"] = "/path/to/python"
ENV["NWAU_MODULE"] = "nwau_py.cli.main"
```

## Example

```julia
using NationalWeightedActivityUnitWrapper

output_csv = calculate_acute(
    "tests/fixtures/golden/acute_2025/input.csv";
    year = 2025,
    params_dir = "archive/sas/2025",
)

println(output_csv.output_csv)
```

The returned value is a `CalculationResult`; `result.output_csv` is the path to
the Python-produced output CSV. If you want the data as a Julia table, load it
separately with your preferred CSV package.

To write the shared CLI/file contract for audit or packaging checks:

```julia
interop_contract(output_json = "build/cli-file-interop.contract.json")
```

For service-backed experiments, Julia keeps the request and response opaque:

```julia
adapter = ServiceAdapter("https://example.invalid/mchs/bindings")
result = execute_service_request(
    adapter;
    request_json = "request.json",
    response_json = "response.json",
)
```

Arrow is the target interchange format for larger cross-language batches after
the shared CLI/file contract supports it. The current executable prototype is
CSV-only because that is the active shared CLI contract.

## Experimental Rust bootstrap and diagnostics

With a qualified native library, the unreleased candidate exposes
`bootstrap_cohort_c_abi(values; iterations=1000)` for the existing Rust
cohort-mean bootstrap, returning the five ABI statistics as a named tuple.
The adapter copies the input into a contiguous Float64 vector and rejects
empty/non-finite input or nonpositive iteration counts. It does not implement
resampling or percentile calculation in Julia.

`verify_128bit_invariants_c_abi()` checks the core's standard synthetic
invariant checksum. `get_acceleration_backend_c_abi()` reports the backend
selected by the native diagnostic call, not proof of GPU execution by a
different calculation. Bootstrap remains floating point; exact-decimal
transport, accelerated batch coverage and device-specific qualification
are separate gates. No release or real-consumer migration is implied.

## Boundary

This package is intentionally wrapper-only.

- CLI/file formula logic stays in Python; input validation stays in Python
- Direct C-ABI formula logic stays in `rust/crates/nwau-core`
- Julia handles the selected adapter boundary and native data marshalling
- Service requests remain opaque JSON transport envelopes in Julia

## Rename note

The local Julia payload previously used the short package/module name
`NWAUJulia`. That name is retained only in historical track evidence. The active
package and module name is `NationalWeightedActivityUnitWrapper`.

## Migrating from registered 0.1.0

Keep the old Project and Manifest until the new contract is qualified for your
application. In the unreleased 0.2.0 candidate, pass interpreter/module overrides
through an explicit `CliFileAdapter` and read `result.output_csv` instead of
assuming that `calculate` returns a path string. Only the documented calculator
commands are accepted; unknown commands are rejected. Failed child processes
raise an error by default, or return diagnostics with `check=false`. Julia 1.10
remains supported by the old registered release, not this candidate. Do not
change General or migrate a production dependency on the strength of synthetic
qualification alone. See [the versioned migration and consumer inventory](../conductor/tracks/julia_monorepo_consolidation_20261101/versioned-migration.md).
