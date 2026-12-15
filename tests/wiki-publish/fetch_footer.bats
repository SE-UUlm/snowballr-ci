#!/usr/bin/env bats

# Stubs the GitHub CLI, so no network access or token is needed.

SCRIPT="$BATS_TEST_DIRNAME/../../src/wiki-publish/fetch_footer.sh"

setup() {
    cd "$BATS_TEST_TMPDIR" || return 1
    mkdir -p bin wiki
    # The stub records its arguments and prints $GH_STUB_OUTPUT, or fails if $GH_STUB_FAIL is set.
    cat > bin/gh <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$BATS_TEST_TMPDIR/gh_args"
if [ -n "${GH_STUB_FAIL:-}" ]; then
    echo "gh: Not Found (HTTP 404)" >&2
    exit 1
fi
printf '%s' "$GH_STUB_OUTPUT"
EOF
    chmod +x bin/gh
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
    export GH_STUB_OUTPUT="Shared footer"
}

@test "When a repository is given, then its footer is written to wiki/_Footer.md" {
    run bash "$SCRIPT" -r owner/repo
    [ "$status" -eq 0 ]
    [ "$(cat wiki/_Footer.md)" = "Shared footer" ]
    grep -qx "repos/owner/repo/contents/wiki/_Footer.md" gh_args
    ! grep -q "^ref=" gh_args
}

@test "When a path and ref are given, then the footer is fetched from them" {
    run bash "$SCRIPT" -r owner/repo -p docs/Footer.md -f v1.0.0
    [ "$status" -eq 0 ]
    grep -qx "repos/owner/repo/contents/docs/Footer.md" gh_args
    grep -qx "ref=v1.0.0" gh_args
}

@test "When the wiki already has a footer, then it is replaced with a warning" {
    echo "Old footer" > wiki/_Footer.md
    run bash "$SCRIPT" -r owner/repo
    [ "$status" -eq 0 ]
    [ "$(cat wiki/_Footer.md)" = "Shared footer" ]
    [[ "$output" == *"::warning"* ]]
}

@test "When fetching fails, then it fails and keeps the existing footer" {
    echo "Old footer" > wiki/_Footer.md
    GH_STUB_FAIL=1 run bash "$SCRIPT" -r owner/repo
    [ "$status" -ne 0 ]
    [ "$(cat wiki/_Footer.md)" = "Old footer" ]
}

@test "When no repository is given, then it fails" {
    run bash "$SCRIPT"
    [ "$status" -eq 2 ]
    [ ! -f wiki/_Footer.md ]
}
