# Synthetic independent-runner transfer rehearsal

This is a separate, qualification-only descendant of native delivery PR #428.
The producer uploads a ZIP containing only a fixed, non-executable text
fixture and a canonical provenance manifest. No compiled library, source
archive, credentials, patient data or other native artifact is uploaded.
The consumer is a separate hosted job at the exact same source revision;
it downloads the named artifact from the same run, independently resolves
the Julia package subtree, compares the producer's archive digest conveyed
through job outputs, validates exactly two bounded archive entries, and
compares both payload and manifest against locally derived expected bytes.
It emits a receipt only after all checks pass. Both acceptance flags remain
false. No arbitrary binary is accepted by this script.

Local verification: eight tests passed on Python 3.13 (new-module
collection failure before implementation; green after implementation).
Cases cover correct transport, wrong revision/tree/digest, changed
same-length payload, modified release flag, unexpected and duplicate
entries, including repacking with a recomputed archive hash.
Hosted producer and consumer results remain to be inspected on the exact
head. The standalone test is included in the existing pytest suite.

This rehearses the cross-job transport contract, not independent delivery
or execution of the actual Rust native binary. Before enabling the latter,
resolve native licensing/notices and dependency rights, use an authorised
non-public transfer channel, bind exact platform/toolchain and library
SHA-256, and execute the existing installed/native/rollback contracts on the
receiving runner. No publication, migration or registry route change follows
from the synthetic receipt. Preserve the qualified #428 and #429 heads.
