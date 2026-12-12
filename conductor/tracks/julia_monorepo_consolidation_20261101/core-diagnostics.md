# Rust bootstrap and diagnostics adapter

This bounded child of [#430](https://github.com/edithatogo/mchs/pull/430), now
reconciled with `master`, uses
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
The test specification was committed before implementation. Local Julia was
unavailable for that implementation; no local red/green runtime execution was
claimed. Hosted qualification subsequently passed on all three platforms.

## Historical qualification reconciled on 12 December 2026

The original head is `cf497a60bc8ea7a5c87723679456edb2cb6c22d7`.
[Installed-consumer run 46262618381](https://github.com/edithatogo/mchs/actions/runs/46262618381)
passed with native build, installed-package tests and evidence upload on each
representative configuration:

| Platform | Julia | Successful job |
| --- | --- | --- |
| Linux | 1.11.9 | [141345481377](https://github.com/edithatogo/mchs/actions/runs/46262618381/job/141345481377) |
| macOS | 1.13.4 | [141345481076](https://github.com/edithatogo/mchs/actions/runs/46262618381/job/141345481076) |
| Windows | 1.13.4 | [141345481409](https://github.com/edithatogo/mchs/actions/runs/46262618381/job/141345481409) |

All three inspected job logs record bootstrap/diagnostics 16/16, five scalar
streams 10/10, batch 11/11, installed candidate 25/25, runtime defaults 4/4,
and original registered and NwauCore contracts 13/13 each. Evidence upload
logs and artifact metadata were inspected; the ZIPs were not independently
downloaded for this reconciliation.

[Ordinary PR CI 46262618387](https://github.com/edithatogo/mchs/actions/runs/46262618387)
also passed all nine executed jobs; label-gated slow validation was skipped.
The existing Codex review completed without findings at this head. These
results supersede the earlier partial-result PR comment, and remain historical
evidence for that SHA only.

The conflict-resolution head must receive fresh three-platform installed
qualification, ordinary CI and review. The merge retains master's dependency
security fixes, registered-history rehearsal and calculation-property tests.
See [the receiving actions](plan.md#pr-431-receiving-actions-12-december-2026)
for the remaining merge steps.

## Local conflict-resolution validation

On the merged tree, Python 3.15.2 ran the Julia binding/native-transfer,
maintenance-configuration and Conductor-review tests: 20 passed. Repository-wide
`ruff check .` passed and `ruff format --check .` found all 998 files formatted.
`git diff --check` and track metadata JSON validation passed.

The full `pytest -q` attempt stopped during collection because the local
`nwau_py._rust` extension is not built (three native-dependent test modules).
No full-suite or new Julia runtime pass is claimed locally. Hosted CI builds
the extension and runs Python 3.15.1 and the three-platform Julia qualification.

Hold acute 2026 exposure: at the parent head its C ABI symbol delegates to
acute 2025; a separate core-owned numerical gate is required. Community
mental health, exact-decimal transport, genuine accelerated batch and
device-specific bootstrap remain unqualified. Backend selection is
diagnostic information, not an execution receipt. No GPU or decimal
parity claim is made.
