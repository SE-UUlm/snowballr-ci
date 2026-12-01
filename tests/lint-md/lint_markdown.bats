#!/usr/bin/env bats

# Requires markdownlint-cli on the PATH (installed by test.yml, as it is by the action).

SCRIPT="$BATS_TEST_DIRNAME/../../src/lint-md/lint_markdown.sh"

setup() {
    cd "$BATS_TEST_TMPDIR" || return 1
    echo '{}' > markdownlint.json
}

# Writes a Markdown file that violates MD009 (trailing spaces).
invalid_md() {
    mkdir -p "$(dirname "$1")"
    printf '# Title\n\nTrailing spaces   \n' > "$1"
}

# Writes a Markdown file without violations.
valid_md() {
    mkdir -p "$(dirname "$1")"
    printf '# Title\n\nSome text.\n' > "$1"
}

@test "When a top-level Markdown file has a violation, then it fails" {
    valid_md wiki/Home.md
    invalid_md README.md
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"README.md"* ]]
}

@test "When a deeply nested Markdown file has a violation, then it fails" {
    valid_md README.md
    valid_md wiki/Home.md
    invalid_md docs/guides/setup/Install.md
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"docs/guides/setup/Install.md"* ]]
}

@test "When all Markdown files are valid, then it passes" {
    valid_md README.md
    valid_md wiki/Home.md
    valid_md docs/guides/setup/Install.md
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -eq 0 ]
}

@test "When only CHANGELOG.md has a violation, then it passes" {
    valid_md README.md
    invalid_md CHANGELOG.md
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -eq 0 ]
}

@test "When violating files are listed in .markdownlintignore, then it passes" {
    valid_md README.md
    invalid_md AGENTS.md
    invalid_md node_modules/pkg/README.md
    printf 'AGENTS.md\nnode_modules\n' > .markdownlintignore
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -eq 0 ]
}

@test "When a violating file is not listed in .markdownlintignore, then it fails" {
    invalid_md wiki/Home.md
    invalid_md node_modules/pkg/README.md
    printf 'node_modules\n' > .markdownlintignore
    run bash "$SCRIPT" -c markdownlint.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"wiki/Home.md"* ]]
    [[ "$output" != *"node_modules/pkg/README.md"* ]]
}
