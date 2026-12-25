#!/bin/sh
# Proves that code which skips the person does not compile.
# Each file in Tests/CompileFailures starts with "// error: " and the message the compiler has to give.
set -eu

cd "$(dirname "$0")/.."
swift build --target AssentKit --quiet
modules="$(swift build --show-bin-path)/Modules"

check() {
  swiftc -swift-version 6 -parse-as-library -I "$modules" -module-name Fixture -emit-sil "$1" -o /dev/null 2>&1
}

failed=0
for file in Tests/CompileFailures/*.swift; do
  expected=$(sed -n '1s|^// error: ||p' "$file")
  if output=$(check "$file"); then
    echo "✗ $file compiles, and it must not" >&2
    failed=1
  elif printf '%s\n' "$output" | grep -F "error: " | grep -Fq "$expected"; then
    echo "✓ $file"
  else
    printf '✗ %s fails for another reason:\n%s\n' "$file" "$output" >&2
    failed=1
  fi
done

exit "$failed"
