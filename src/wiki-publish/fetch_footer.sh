#!/usr/bin/env bash
set -euo pipefail

# Usage function
usage() {
  cat <<EOF
Usage: $(basename "$0") -r repository [-p path] [-f ref]
Fetches a footer from a repository via the GitHub API and writes it to wiki/_Footer.md, so that several
wikis can publish the same footer. An existing wiki/_Footer.md is replaced. Requires the GitHub CLI (gh)
with a token in GH_TOKEN.
Defaults: path=wiki/_Footer.md, ref=the repository's default branch

Options:
  -r repository     Repository to fetch the footer from, as <owner>/<repo>
  -p path           Path of the footer in that repository
  -f ref            Branch, tag or commit to fetch the footer from
  -h                Show this help
Example:
  $(basename "$0") -r SE-UUlm/snowballr -p wiki/_Footer.md -f main
EOF
}

# Default values
repository=""
path="wiki/_Footer.md"
ref=""
target="wiki/_Footer.md"

# Parse short options
while getopts ":r:p:f:h" opt; do
  case $opt in
  r) repository="$OPTARG" ;;
  p) path="$OPTARG" ;;
  f) ref="$OPTARG" ;;
  h)
    usage
    exit 0
    ;;
  \?)
    echo "Invalid option: -$OPTARG" >&2
    usage
    exit 2
    ;;
  :)
    echo "Option -$OPTARG requires an argument." >&2
    usage
    exit 2
    ;;
  esac
done

if [ -z "$repository" ]; then
  echo "Missing repository (-r)." >&2
  usage
  exit 2
fi

query=()
if [ -n "$ref" ]; then
  query=(-f "ref=$ref")
fi

# Fetch into a temporary file first, so a failed request leaves the existing footer untouched
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "Fetching $path from $repository${ref:+ at $ref}..."
gh api --method GET -H "Accept: application/vnd.github.raw+json" \
  "repos/$repository/contents/$path" "${query[@]}" > "$tmp"

if [ -f "$target" ]; then
  echo "::warning file=$target::Replacing $target with the footer from $repository."
fi
mkdir -p "$(dirname "$target")"
cp "$tmp" "$target"
echo "Wrote $target."
