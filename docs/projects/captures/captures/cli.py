"""The captures command."""

import argparse
import sys
from pathlib import Path

from . import __version__, dupes, organise


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="captures", description="Tidy a folder of screenshots and recordings.")
    parser.add_argument("--version", action="version", version=f"captures {__version__}")
    sub = parser.add_subparsers(dest="command", required=True)
    org = sub.add_parser("organise", help="rename by date, one folder per month")
    org.add_argument("folder", type=Path)
    org.add_argument("-n", "--dry-run", action="store_true", help="show the moves, change nothing")
    dup = sub.add_parser("dupes", help="list files with identical contents")
    dup.add_argument("folder", type=Path)
    args = parser.parse_args(argv)

    if not args.folder.is_dir():
        print(f"captures: {args.folder} is not a folder", file=sys.stderr)
        return 2
    if args.command == "organise":
        for old, new in organise.run(args.folder, args.dry_run):
            print(f"{old.name} -> {new.relative_to(args.folder)}")
        return 0
    groups = dupes.find(args.folder)
    for group in groups:
        print("\n".join(str(p.relative_to(args.folder)) for p in group), end="\n\n")
    return 1 if groups else 0


if __name__ == "__main__":
    sys.exit(main())
