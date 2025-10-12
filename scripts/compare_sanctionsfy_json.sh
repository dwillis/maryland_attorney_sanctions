#!/bin/bash

# Compare all sanctionsfy*.json files in data/processed/ pairwise using sdiff
# This script should be run from the repository root directory
# Usage: bash scripts/compare_sanctionsfy_json.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

shopt -s nullglob
files=(data/processed/sanctionsfy*.json)

if [ ${#files[@]} -lt 2 ]; then
    echo "Need at least two sanctionsfy*.json files in data/processed/ to compare."
    exit 1
fi

for ((i=0; i<${#files[@]}-1; i++)); do
    for ((j=i+1; j<${#files[@]}; j++)); do
        file1="${files[$i]}"
        file2="${files[$j]}"
        base1=$(basename "$file1" .json)
        base2=$(basename "$file2" .json)
        echo "Comparing $file1 and $file2..."
        sdiff "$file1" "$file2" > "${base1}_vs_${base2}.sdiff.txt"
        echo "Result saved to ${base1}_vs_${base2}.sdiff.txt"
    done
done
