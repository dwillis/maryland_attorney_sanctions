#!/bin/bash

# Pretty-print all sanctionsfy*.json files in data/processed/ directory using jq
# This script should be run from the repository root directory
# Usage: bash scripts/pretty_print_sanctionsfy_json.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

shopt -s nullglob
files=(data/processed/sanctionsfy*.json)

if [ ${#files[@]} -eq 0 ]; then
    echo "No sanctionsfy*.json files found in data/processed/."
    exit 1
fi

for file in "${files[@]}"; do
    echo "Pretty-printing $file..."
    tmpfile="${file}.pretty.tmp"
    jq . "$file" > "$tmpfile" && mv "$tmpfile" "$file"
done

echo "All sanctionsfy*.json files in data/processed/ have been pretty-printed."
