#!/bin/sh
# Compiles the Swift code from the README, so that it cannot go out of date.
set -eu

cd "$(dirname "$0")/.."
swift build --quiet
modules="$(swift build --show-bin-path)/Modules"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

awk '/^```swift$/ { inside = 1; next } /^```$/ { inside = 0 } inside' README.md > "$work/README.swift"
grep '^import' "$work/README.swift" | sort -u > "$work/Example.swift"
grep -v '^import' "$work/README.swift" >> "$work/Example.swift"

swiftc -swift-version 6 -parse-as-library -typecheck -warnings-as-errors -I "$modules" \
  -target "$(uname -m)-apple-macosx14.0" "$work/Example.swift"
echo "✓ README.md"
