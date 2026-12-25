# Contributing

Issues and pull requests are welcome. For anything bigger than a fix, please open an issue first, so that nobody writes code that will not be merged.

## Set up

You need Xcode 26 or Swift 6 on Linux, and [SwiftLint](https://github.com/realm/SwiftLint) of the version in `.swiftlint.yml`.

```sh
make bootstrap
make check
```

| Command | What it does |
| --- | --- |
| `make check` | Lints, tests, and proves that code which skips the person does not compile |
| `make coverage` | Tests with coverage and fails below the limit |
| `make mutations` | Breaks the core in many small ways and checks that the tests notice. Takes several minutes |
| `make example` | Tests the demo bank in a simulator |
| `make docs` | Builds the DocC archive |

## Rules of the code

- One type per file. A comment explains why, never what.
- The core uses Foundation only and builds on Linux. Apple frameworks live in their own modules.
- When something fails, nothing is done. A new failure path needs a test that shows it.
- A way to skip the person is not a feature.
- A new dependency needs a reason that the system frameworks cannot answer.
- A change that makes something impossible to write comes with a file in `Tests/CompileFailures`.

## Commits

[Conventional Commits](https://www.conventionalcommits.org), for example `feat(gate): stop asking after three refusals`. Describe a visible change in `CHANGELOG.md` under "Unreleased".

By contributing you agree that your work is licensed under [Apache-2.0](LICENSE).
