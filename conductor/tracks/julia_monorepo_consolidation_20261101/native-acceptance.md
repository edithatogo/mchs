# Installed Julia consumer qualification

The Rust core remains the calculation owner. This gate reuses `nwau-c-abi` and
the committed Julia tests, and checks the installed package boundary using only
synthetic CSV/process fixtures. It does not publish a package or change a real
consumer's dependency, General metadata or repository lifecycle.

## Run the same check locally or in CI

The read-only workflow is
[`julia-consumer-qualification.yml`](../../../.github/workflows/julia-consumer-qualification.yml).
The updated candidate workflow checks Linux with Julia 1.11.9, macOS with Julia
1.13.4 and Windows with Julia 1.13.4. These are representative configurations,
not every platform/version combination. Julia 1.10 remains excluded by the
candidate manifest. New-head results remain pending.

Build the existing native crate from the exact candidate checkout:

```sh
cargo build --locked --manifest-path rust/Cargo.toml -p nwau-c-abi --release
```

Then run the existing script with a receipt location outside the checkout:

```sh
export JULIA_DEPOT_PATH="/path/to/temporary/bootstrap:"
export NWAU_NATIVE_SOURCE_REV="$(git rev-parse HEAD)"
export LIBNWAU_C_ABI_PATH="$PWD/rust/target/release/libnwau_c_abi.so"
export NWAU_NATIVE_SHA256="$(sha256sum "$LIBNWAU_C_ABI_PATH" | cut -d " " -f 1)"
julia --startup-file=no scripts/qualify_julia_consumer.jl registered /path/to/registered.toml
julia --startup-file=no scripts/qualify_julia_consumer.jl nwaucore /path/to/nwaucore.toml \
  https://github.com/edithatogo/NwauCore.jl.git \
  22f115c2dfed7b51cf9bf4c0aaaa86a92cc0a358 \
  7847417cedd1fc70fad24ffd906f9c882401cb22
julia --startup-file=no scripts/qualify_julia_consumer.jl candidate /path/to/candidate.toml \
  "$PWD" "$NWAU_NATIVE_SOURCE_REV" "$(git rev-parse HEAD:julia-binding)"
```

Use `libnwau_c_abi.dylib` on macOS, and compute SHA-256 with `shasum -a 256`
if `sha256sum` is unavailable. The hosted workflow uses platform-aware PowerShell.
Preserve the trailing colon in
`JULIA_DEPOT_PATH`: it retains Julia's bundled standard-library caches while the
script excludes the user's package depot. No `Pkg.develop` path installation is
used. The script creates disposable projects/depots, changes away from the
checkout, and copies the native artifact outside the source tree before tests.

## What the receipt proves

- Exact package name, UUID, version, Git revision and tree; installed source is
  under the disposable depot, not a development checkout.
- Strict precompilation, installed `Pkg.test()`, and fresh-process API checks.
- CLI command forwarding, paths with spaces, file output, return types and
  nonzero/error behavior through a synthetic child process.
- Whether environment overrides take effect after precompilation. At #426's
  original head all three routes recorded false. The 0.2.0 candidate must
  assert true and execute the actual child command using its runtime defaults;
  old registered/direct-Git routes remain unchanged observations.
- For the candidate, a native artifact SHA-256 and matching build/source
  revision, plus the existing five-stream scalar/batch native tests.
- Registered baseline installation, candidate upgrade, and restoration of the
  exact saved Project/Manifest bytes followed by the old API in a fresh process.

The candidate's known API differences are expected observations, not silently
normalized away. A passing declared-contract receipt still sets
`migration_accepted = false`. Actual consumer inventory/disposition, the
versioned compatibility decision, native binary distribution, registered-history
preservation, dependency assurance, device qualification and release acceptance
remain separate gates. A failed or absent receipt is not a pass.

## Local execution record

Julia 1.11.9 was provisioned from the official archive with verified SHA-256
`b36363356d7a05eaf8b7b9e7a91c710f6bd3d2940be4d4e6d14b9a9f2927de35`.
Rust 1.100.1 was installed in an isolated tool directory. Julia syntax parsing
and the synthetic command negative control passed. The registered installation
attempt was killed with exit 137 during registry setup; a single-job locked
native build was killed with SIGKILL while compiling dependency `syn` and exited
101. Neither attempt established installed-package or native acceptance, and no
calculation implementation or dependency lock was altered to bypass the failures.
The hosted workflow is the remaining execution gate. Its artifacts must be read
at the actual candidate head before the plan can be marked complete.

## Hosted baseline and versioned follow-up

[Run 46256160664](https://github.com/edithatogo/mchs/actions/runs/46256160664)
passed Linux 1.11.9 and macOS 1.13.4 on exact head
`1b085a93528a1d8e4e0d6708ee95664e3d9436b8`. Both inspected bundles record
the installed identities, five scalar stream test sets, batch tests and exact
rollback. Both expose the runtime environment gap. These are historical
receipts for the 0.1.0 development candidate, not evidence for the new 0.2.0
candidate. See [versioned migration](versioned-migration.md).

## 10 December receiving-base reconciliation

The Windows-capable candidate retains its historical native evidence, but
this merge with current master requires fresh exact-head execution. Preserve
master's newer Python lock (including filelock 4.3.0), registry-history
rehearsal and all migration criteria. The separate serde_json security update
is tracked in [#436](https://github.com/edithatogo/mchs/pull/436); dependency
and release acceptance remain open. Do not treat a successful native-only
check as full acceptance while the security gate fails.

## 12 December bootstrap and diagnostics reconciliation

The three-platform qualification and ordinary PR CI completed successfully at
`cf497a60bc8ea7a5c87723679456edb2cb6c22d7`. The earlier partial-result comment
on #431 is superseded by the [complete historical evidence](core-diagnostics.md).
The receiving base now contains the merged #436 dependency update and #429
registry-history rehearsal. The #431 reconciliation preserves both, along
with #418's bounded calculation properties, and requires fresh hosted checks
for its updated head. Earlier green results do not qualify the new merge or
complete native distribution, registry relocation or consumer migration.


## 10 December — native ED batch metamorphic qualification

The test-only increment is stacked on the exact #431 source
`cf497a60bc8ea7a5c87723679456edb2cb6c22d7`, not the legacy standalone
wrapper. Reuse the existing fixed synthetic eligible ED rows and the native
scalar and batch ABI. The package tests assert matched column permutation,
partition/reassembly, duplicate-row preservation, scalar/batch parity with
successful scalar error status, and nonmutation of input columns. The
original independently expected weights remain checked. These relations
apply to independent eligible rows with unchanged reference data; they do
not claim invariance for coupled cohort models or validate new pricing
formulae. No native source, dependency, package, workflow, registry or
release change. Execute the existing installed-consumer matrix on the exact
candidate; local Julia/native runtime is unavailable. Preserve the parent
stack and all prior source, migration and native-delivery holds. Central
assurance reference: [repository-standards #19](https://github.com/edithatogo/repository-standards/issues/19).
