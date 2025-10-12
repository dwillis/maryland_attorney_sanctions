#!/bin/bash

# Process each sanctionsfyXX.txt file with the LLM command and output to data/processed/sanctionsfyXX.json
# This script should be run from the repository root directory
# Usage: bash scripts/process_sanctionsfy_txt.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

mkdir -p data/processed

shopt -s nullglob
for txtfile in tmp_sanctions/sanctionsfy*.txt; do
    base=$(basename "$txtfile" .txt)
    jsonfile="data/processed/${base}.json"
    echo "Processing $txtfile -> $jsonfile ..."
    cat "$txtfile" | uv run llm -m gpt-5-mini --schema-multi sanctions.schema.json > "$jsonfile"
done

echo "All sanctionsfyXX.txt files processed to data/processed/"
