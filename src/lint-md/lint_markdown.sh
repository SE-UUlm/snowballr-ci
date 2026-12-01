#!/usr/bin/env bash
set -euo pipefail

# Usage function
usage() {
  cat <<EOF
Usage: $(basename "$0") [-c config-path]
Lints all Markdown files in the current directory and its subdirectories with markdownlint-cli.
The top-level CHANGELOG.md is skipped, as it is linted separately with hallmark. Further files or
directories can be excluded via a .markdownlintignore file, which markdownlint-cli reads automatically.
Defaults: config-path=.github/markdownlint.json

Options:
  -c config-path    Path to the markdownlint config file
  -h                Show this help
Example:
  $(basename "$0") -c markdownlint.json
EOF
}

# Default values
config=".github/markdownlint.json"

# Parse short options
while getopts ":c:h" opt; do
  case $opt in
  c) config="$OPTARG" ;;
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
shift $((OPTIND - 1))

# The glob must be quoted: markdownlint-cli expands it itself (recursively). Unquoted, bash
# expands it without globstar, so "**" behaves like "*" and only files one level deep are linted.
markdownlint --config "$config" --ignore CHANGELOG.md '**/*.md'
