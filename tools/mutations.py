"""Breaks the library in small ways, one at a time, and checks that the tests notice.

A change the tests do not notice is either a missing test or a line that is not needed.
"""

import argparse
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ("Sources/AssentKit", "Sources/AssentChat")
TIMEOUT = 300

REPLACEMENTS = (
    (r" == ", " != "),
    (r" != ", " == "),
    (r" <= ", " < "),
    (r" >= ", " > "),
    (r" < ", " <= "),
    (r" > ", " >= "),
    (r"&&", "||"),
    (r"\|\|", "&&"),
    (r"\btrue\b", "false"),
    (r"\bfalse\b", "true"),
    (r"(?<=[ (])!(?=[\w.])", ""),
    (r" \+= 1\b", " += 2"),
    (r" - 1\b", " - 2"),
    (r"\.approve\b(?!L)", ".decline"),
    (r"\.reviewAndAuthentication\b", ".review"),
)
REMOVABLE = re.compile(
    r"^\s+(?:try )?(?:await )?[\w.]+(?:\(.*\)|(?:\?)?\.\w+\(.*\)| \+?= .+)$"
)
SKIPPED = re.compile(r"^\s*(//|#|import |case |@|public init|init|private let|let |var |public (?:let|var|static)|precondition|self\.(\w+) = \2$)")


@dataclass(frozen=True)
class Mutant:
    path: Path
    line: int
    before: str
    after: str

    def __str__(self) -> str:
        return f"{self.path.relative_to(ROOT)}:{self.line + 1}: {self.before.strip()}  →  {self.after.strip() or '(removed)'}"


def mutants_of(path: Path) -> list[Mutant]:
    mutants = []
    for number, line in enumerate(path.read_text().splitlines()):
        if SKIPPED.match(line) and " ? " not in line:
            continue
        for pattern, replacement in REPLACEMENTS:
            for match in re.finditer(pattern, line):
                changed = line[: match.start()] + replacement + line[match.end():]
                mutants.append(Mutant(path, number, line, changed))
        if REMOVABLE.match(line):
            mutants.append(Mutant(path, number, line, ""))
    return mutants


def run(*command: str) -> bool:
    try:
        return subprocess.run(command, cwd=ROOT, capture_output=True, timeout=TIMEOUT).returncode == 0
    except subprocess.TimeoutExpired:
        return False


def verdict(mutant: Mutant) -> str:
    original = mutant.path.read_text()
    lines = original.splitlines(keepends=True)
    lines[mutant.line] = mutant.after + "\n"
    mutant.path.write_text("".join(lines))
    try:
        if not run("swift", "build", "--build-tests"):
            return "does not compile"
        return "survived" if run("swift", "test", "--skip-build", "--parallel") else "killed"
    finally:
        mutant.path.write_text(original)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--shard", default="1/1", help="run one part of the list, for example 2/8")
    parser.add_argument("--limit", type=float, default=90, help="lowest accepted share of noticed changes, in percent")
    parser.add_argument("--list", action="store_true", help="print the changes and stop")
    arguments = parser.parse_args()
    shard, shards = map(int, arguments.shard.split("/"))

    files = sorted(file for source in SOURCES for file in (ROOT / source).rglob("*.swift"))
    mutants = [mutant for file in files for mutant in mutants_of(file)][shard - 1 :: shards]
    if arguments.list:
        print(*mutants, sep="\n")
        return 0
    if not run("swift", "test", "--parallel"):
        print("The tests have to pass before anything is changed", file=sys.stderr)
        return 1

    counts = {"killed": 0, "survived": 0, "does not compile": 0}
    for mutant in mutants:
        result = verdict(mutant)
        counts[result] += 1
        print(f"{result:>16}  {mutant}", flush=True)
    tested = counts["killed"] + counts["survived"]
    score = 100 * counts["killed"] / tested if tested else 100
    print(f"{score:.1f} % of {tested} changes noticed, {counts['does not compile']} did not compile")
    return 0 if score >= arguments.limit else 1


if __name__ == "__main__":
    sys.exit(main())
