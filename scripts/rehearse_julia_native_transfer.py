"""Rehearse archive transport with fixed synthetic, non-executable bytes only."""

import argparse
import hashlib
import io
import json
import re
import zipfile
from pathlib import Path

PAYLOAD = b"MCHS synthetic transfer fixture\n"
PAYLOAD_NAME = "synthetic-payload.txt"
MANIFEST_NAME = "native-staging.json"
MAX_ARCHIVE_SIZE = 16_384
MAX_MANIFEST_SIZE = 2_048


def _sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _manifest(revision: str, tree: str) -> dict:
    if any(re.fullmatch(r"[0-9a-f]{40}", pin) is None for pin in (revision, tree)):
        raise ValueError("Expected full Git revision and package tree SHA-1")
    return {
        "fixture_kind": "synthetic",
        "source_revision": revision,
        "package_tree": tree,
        "file_name": PAYLOAD_NAME,
        "sha256": _sha256(PAYLOAD),
        "release_accepted": False,
        "migration_accepted": False,
    }


def produce(archive: Path, revision: str, tree: str) -> str:
    """Create only the fixed synthetic payload and its provenance manifest."""
    manifest = _manifest(revision, tree)
    with zipfile.ZipFile(archive, "x") as bundle:
        bundle.writestr(PAYLOAD_NAME, PAYLOAD)
        bundle.writestr(MANIFEST_NAME, json.dumps(manifest, sort_keys=True))
    return _sha256(archive.read_bytes())


def verify(archive: Path, revision: str, tree: str, digest: str) -> dict:
    """Fail closed on changed bytes, unexpected entries or provenance."""
    manifest = _manifest(revision, tree)
    if archive.stat().st_size > MAX_ARCHIVE_SIZE:
        raise ValueError("Unexpected synthetic archive size")
    data = archive.read_bytes()
    if _sha256(data) != digest:
        raise ValueError("Archive SHA-256 mismatch")
    with zipfile.ZipFile(io.BytesIO(data)) as bundle:
        if sorted(bundle.namelist()) != sorted([PAYLOAD_NAME, MANIFEST_NAME]):
            raise ValueError("Unexpected or duplicate archive entries")
        if (
            bundle.getinfo(PAYLOAD_NAME).file_size != len(PAYLOAD)
            or bundle.getinfo(MANIFEST_NAME).file_size > MAX_MANIFEST_SIZE
        ):
            raise ValueError("Unexpected entry size")
        if bundle.read(PAYLOAD_NAME) != PAYLOAD:
            raise ValueError("Synthetic payload mismatch")
        if bundle.read(MANIFEST_NAME) != json.dumps(manifest, sort_keys=True).encode():
            raise ValueError("Provenance manifest mismatch")
    return {**manifest, "archive_sha256": digest, "transfer_verified": True}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["produce", "verify"])
    parser.add_argument("archive", type=Path)
    parser.add_argument("revision")
    parser.add_argument("tree")
    parser.add_argument("--digest")
    args = parser.parse_args()
    if args.mode == "produce":
        print(produce(args.archive, args.revision, args.tree))
    else:
        if not args.digest:
            parser.error("verify requires --digest")
        receipt = verify(args.archive, args.revision, args.tree, args.digest)
        print(json.dumps(receipt, sort_keys=True))


if __name__ == "__main__":
    main()
