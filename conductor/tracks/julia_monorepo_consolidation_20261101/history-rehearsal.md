# Registered history and registry-route rehearsal

Independent sibling to native delivery qualification, stacked on the versioned
0.2.0 candidate. This lane preserves the existing implementation and does not
change any real consumer, registry, release or repository ref.

The existing General 0.1.0 tree is
`bb22d4bd44689549064bd441092fd540b5d852cf`. Donor release commit
`56ddec5ae29513e80717d4625f82c024a211c949` and annotated tag object
`b351c6ed230d164e37a608d6c3764e9efd72e11b` are pinned. The donor main
`5a7851d20f6f8f8fa39ff0519563b0412811c3a4` remains untouched.

The read-only workflow clones both sources in disposable storage, uses a
synthetic non-squash two-parent merge with the receiving tree unchanged, then
makes a fresh no-local clone. Verify original ancestry, tag object, exact
registered tree and candidate subtree. This does not upload a Git bundle or
copy donor history to the public destination. It proves the Git mechanism
only if the exact-head receipt passes.

Each Pkg route uses a separate fresh depot and a disposable mini registry
whose source is a local clone. Package-server fallback is disabled. Test
original 0.1.0, relocated 0.1.0, relocated 0.2.0, and original 0.1.0 again.
Check exact UUID, version, tree and module loading from the depot. No
publication or change to the real General registry. The local mini registry
is a rehearsal of repo/subdir resolution, not a General approval or
production release. Actual history preservation, source rights, native binary
distribution, consumer disposition and independent review remain required.

Local synthetic Git experiment passed a non-squash unchanged-tree merge,
fresh no-local clone, original ancestry, tree and annotated tag checks using
two throwaway repositories. Actual donor history and Pkg resolution await
hosted evidence. The local execution container has no Julia or GitHub DNS.
