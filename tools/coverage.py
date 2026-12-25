"""Prints line coverage of the library and fails below the limit."""

import json
import sys
from pathlib import Path

# What is left are the messages of preconditions: a test sees the crash, the report does not.
LIMIT = 99.0
MODULES = ("AssentKit", "AssentChat")


def main() -> int:
    report = json.loads(Path(sys.argv[1]).read_text())
    covered = total = 0
    for file in report["data"][0]["files"]:
        parts = Path(file["filename"]).parts
        if "Sources" not in parts or parts[parts.index("Sources") + 1] not in MODULES:
            continue
        lines = file["summary"]["lines"]
        covered += lines["covered"]
        total += lines["count"]
        if lines["covered"] < lines["count"]:
            missed = sorted({segment[0] for segment in file["segments"] if segment[2] == 0 and segment[3]})
            print(f"{lines['percent']:6.1f} %  {'/'.join(parts[parts.index('Sources'):])}  lines {missed}")
    if not total:
        print("The report has no files of the library", file=sys.stderr)
        return 1
    percent = 100 * covered / total
    print(f"{percent:6.1f} %  of {total} lines in {', '.join(MODULES)}")
    return 0 if percent >= LIMIT else 1


if __name__ == "__main__":
    sys.exit(main())
