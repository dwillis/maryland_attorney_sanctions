#!/bin/bash

# Combine all sanctionsfy*.json files into a single all_sanctions_combined.json
# Each record is tagged with its fiscal year, derived from the source filename.
# This script should be run from the repository root directory
# Usage: bash scripts/combine_json.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

OUTPUT="data/processed/all_sanctions_combined.json"

shopt -s nullglob
files=(data/processed/sanctionsfy*.json)

if [ ${#files[@]} -eq 0 ]; then
    echo "No sanctionsfy*.json files found in data/processed/."
    exit 1
fi

echo "Combining ${#files[@]} files..."

tmpfile="${OUTPUT}.tmp"
for jsonfile in "${files[@]}"; do
    fy=$(basename "$jsonfile" .json | sed 's/sanctionsfy//')
    # Normalize records: fill missing optional fields with empty strings so
    # every record has the same columns, and tag with the source fiscal year.
    jq --argjson fy "$((2000 + fy))" '.items[] | {
        name,
        action,
        date,
        effective_date: (.effective_date // ""),
        reciprocal: (.reciprocal // ""),
        reason,
        fiscal_year: $fy
    }' "$jsonfile"
done | jq -s '{items: .}' > "$tmpfile"
mv "$tmpfile" "$OUTPUT"

count=$(jq '.items | length' "$OUTPUT")
echo "Combined file created: $OUTPUT ($count records)"
