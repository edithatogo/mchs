"""Synthetic process boundary used by Julia qualification; no calculator logic."""

import os
import shutil
import sys
from pathlib import Path


def main() -> int:
    """Validate the delegated argument contract and copy only the fixture CSV."""
    args = sys.argv[1:]
    if len(args) not in (4, 8):
        return 24
    command, input_csv, output_flag, output_csv = args[:4]
    if command != os.environ.get("NWAU_EXPECTED_COMMAND") or output_flag != "--output":
        return 24
    if len(args) == 8:
        if args[4] != "--params" or not Path(args[5]).is_dir():
            return 24
        if args[6:] != ["--year", "2025"]:
            return 24
    if Path(input_csv).name == "failure.csv":
        print("synthetic failure", file=sys.stderr)
        return 23
    shutil.copyfile(input_csv, output_csv)
    print("synthetic success")
    print("synthetic diagnostic", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
