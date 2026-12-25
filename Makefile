.PHONY: bootstrap lint test compile-failures documentation-examples check coverage mutations example docs

DOCC_FLAGS ?=

bootstrap:
	git config core.hooksPath .githooks

lint:
	swiftlint lint --strict

test:
	swift test --parallel

compile-failures:
	tools/check-compile-failures.sh

documentation-examples:
	tools/check-documentation.sh

check: lint test compile-failures documentation-examples

coverage:
	swift test --parallel --enable-code-coverage
	python3 tools/coverage.py "$$(swift test --show-codecov-path)"

mutations:
	python3 tools/mutations.py

example:
	xcodebuild test -project Examples/DemoBank/DemoBank.xcodeproj -scheme DemoBank -destination "platform=iOS Simulator,name=iPhone 17"

docs:
	xcodebuild docbuild \
		-scheme AssentKit \
		-destination "generic/platform=iOS" \
		-derivedDataPath .build/docbuild \
		OTHER_DOCC_FLAGS="$(DOCC_FLAGS)" \
		-quiet
