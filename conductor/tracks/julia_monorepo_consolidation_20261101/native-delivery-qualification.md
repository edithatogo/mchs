# Native delivery qualification — staged binary and Windows

Reuse the existing Rust C ABI and installed-consumer workflow. The new matrix
adds Windows with Julia 1.13.4; Linux 1.11.9 and macOS 1.13.4 remain representative
configurations. No numerical implementation or dependency lock changes.

The synthetic process fixture now runs via actual Python interpreters, using two
isolated --without-pip virtual environments whose paths contain spaces. It
validates argv, file output, failure code and diagnostics on each platform.
The installed package test also uses that fixture. Environment search path
separators and installed path containment are platform-aware.

Each runner builds the locked shared library, computes its SHA-256, stages a
separate copy outside the checkout, creates a temporary ZIP containing the binary
and provenance manifest, and verifies the extracted binary and provenance before
passing it to Julia. Archive and native SHA-256 are recorded. The installed
qualification script must compare the copied binary against the
expected SHA-256 before native tests, then retain the existing identity,
precompile and exact-rollback receipts. The build and both consumers must fail
the job on a nonzero exit. Only evidence is uploaded, not a public binary.
The staged native binary is not an authenticated released distribution.

## Release hold

The Rust workspace and nwau-core/nwau-c-abi manifests declare Apache-2.0;
the repository root and Julia subdirectory contain MIT licences. The native
crates have no adjacent LICENSE at the audited head. Resolve the applicable
licence/notice and dependency rights in the existing dependency assurance lane
before distributing binary archives. Reuse existing release machinery, not a
separate numerical package. The native-staging receipt sets release_accepted
false; migration_accepted remains false in the consumer receipt. Windows
execution and all modified-platform receipts remain pending at the new head.

## Validation

The exact portable Python fixture was locally exercised against six synthetic
subprocess cases: short and full CLI success, unknown command, incorrect flag,
wrong year and a failure CSV with no output. Julia and native compilation are
unavailable locally; hosted execution is required. No released binary,
Windows pass, consumer migration or registry change is claimed.
