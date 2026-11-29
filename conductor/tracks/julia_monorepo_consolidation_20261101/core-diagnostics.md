# Rust bootstrap and diagnostics adapter

This bounded child of [#430](https://github.com/edithatogo/mchs/pull/430) uses
the existing Rust C ABI without changing the core, ABI version, formula,
dependency, registry, release or existing consumer identity.

The Julia adapter forwards cohort values to `nwau_abi_bootstrap_cohort` and
returns its five statistics. The input copy is contiguous and preserved
through the native call, invalid empty/non-finite inputs and nonpositive
iterations are rejected, and non-finite returned statistics fail closed.
The existing diagnostic entry points become explicit exports. Backend
strings are bounded and checked rather than read past the buffer.

Synthetic tests cover the known constant-cohort result, a non-contiguous
view and unchanged input, bounded nonconstant results, invalid input,
the core's pinned 1000-episode invariant checksum and a nonempty backend.
The test specification is committed before implementation. Local Julia
is unavailable; the red and green Julia runtime tests have not been
executed locally. The existing installed-consumer workflow must qualify
the exact new head on Linux, macOS and Windows.

Hold acute 2026 exposure: at the parent head its C ABI symbol delegates to
acute 2025; a separate core-owned numerical gate is required. Community
mental health, exact-decimal transport, genuine accelerated batch and
device-specific bootstrap remain unqualified. Backend selection is
diagnostic information, not an execution receipt. No GPU or decimal
parity claim is made.
