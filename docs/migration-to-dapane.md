# Migration from MCHS to Dapane

Decision: 12 December 2026. The owner instructed that MCHS migrate into Dapane
and requested evidence before making this repository private and archiving it.

The implementation and authoritative plan are in
[Dapane PR #141](https://github.com/edithatogo/dapane/pull/141) and its
[migration track](https://github.com/edithatogo/dapane/tree/codex/mchs-migration-20261212/conductor/tracks/mchs_repository_migration_20261212).
The receiving location is `providers/mchs/`, retaining the standalone provider
rather than duplicating its equations in the generic Dapane valuation kernel.
This new decision supersedes historical instructions to keep future calculator
development in a separate MCHS repository.

## Compatibility and preservation

- Preserve Python `nwau_py`, `funding-calculator`, `mchs-mcp`, `mchs-mcp-http`,
  Rust crate names and versioned contracts. Source relocation is not expanded
  numerical, clinical, native-platform or registry qualification.
- Carry source, tests, bindings, historical plans, open issues and component
  notices into Dapane with source commit and digest records.
- Keep raw third-party archives external under ADR 0001, with their original
  rights/status and a checksum-verified restoration route.
- Preserve existing published downloads and source history until working
  public successors and recovery have been demonstrated.
- Keep operational tenant evidence within its existing controls. The public
  receiving source uses synthetic placeholders rather than republishing live
  account and tenant details.

## Retirement status

**Not ready to make private. Not ready to archive.**

The receiving PR must be reviewed, merged and qualified with current required
security/privacy checks. Public release downloads, source packs, documentation,
Go module paths and registry consumers need deliberate migration. Current open
work and every retained branch/tag require a recorded disposition. A final
readback must ensure no subsequent donor change is lost.

The Dapane migration track holds the current readiness receipt. Archiving a
public repository and making it private affect public access differently and
are separate decisions. This handoff changes neither setting and deletes no
source, tags, issues, releases or evidence.

## Where to work

Place migration implementation and new receiving changes in Dapane PR #141.
Until the receiving source is accepted, this repository and its existing
qualified release artifacts remain the rollback reference. Preserve urgent
MCHS fixes and explicitly reconcile their commit identities into the receiving
migration; do not assume the original donor snapshot includes later changes.
