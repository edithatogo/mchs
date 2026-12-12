"""Exercise the synthetic transfer contract without external data or runners."""

import hashlib
import json
import zipfile

import pytest

from scripts.rehearse_julia_native_transfer import produce, verify

REV = "1" * 40
TREE = "2" * 40


def _digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def test_round_trip(tmp_path):
    archive = tmp_path / "transfer.zip"
    digest = produce(archive, REV, TREE)
    receipt = verify(archive, REV, TREE, digest)
    assert receipt["archive_sha256"] == _digest(archive)
    assert receipt["fixture_kind"] == "synthetic"
    assert receipt["release_accepted"] is False
    assert receipt["migration_accepted"] is False


@pytest.mark.parametrize("revision,tree", [("3" * 40, TREE), (REV, "3" * 40)])
def test_wrong_identity(tmp_path, revision, tree):
    archive = tmp_path / "transfer.zip"
    digest = produce(archive, REV, TREE)
    with pytest.raises(ValueError):
        verify(archive, revision, tree, digest)


def test_wrong_archive_digest(tmp_path):
    archive = tmp_path / "transfer.zip"
    produce(archive, REV, TREE)
    with pytest.raises(ValueError):
        verify(archive, REV, TREE, "0" * 64)


@pytest.mark.parametrize("change", ["payload", "release", "extra", "duplicate"])
def test_reject_repacked_archive(tmp_path, change):
    original = tmp_path / "original.zip"
    produce(original, REV, TREE)
    with zipfile.ZipFile(original) as source:
        entries = {name: source.read(name) for name in source.namelist()}
    if change == "payload":
        entries["synthetic-payload.txt"] = b"x" * len(entries["synthetic-payload.txt"])
    elif change == "release":
        metadata = json.loads(entries["native-staging.json"])
        metadata["release_accepted"] = True
        entries["native-staging.json"] = json.dumps(metadata, sort_keys=True).encode()
    elif change == "extra":
        entries["../unexpected"] = b"synthetic"
    target = tmp_path / "repacked.zip"
    with zipfile.ZipFile(target, "w") as output:
        for name, content in entries.items():
            output.writestr(name, content)
        if change == "duplicate":
            with pytest.warns(UserWarning, match="Duplicate name"):
                output.writestr("synthetic-payload.txt", b"duplicate")
    with pytest.raises(ValueError):
        verify(target, REV, TREE, _digest(target))
