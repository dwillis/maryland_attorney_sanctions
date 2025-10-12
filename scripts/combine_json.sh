#!/bin/bash

# Combine all sanctionsfy*.json files into a single all_sanctions_combined.json
# This script should be run from the repository root directory
# Usage: bash scripts/combine_json.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

OUTPUT="data/processed/all_sanctions_combined.json"

echo "Combining all sanctionsfy*.json files..."

# Start the combined JSON structure
echo '{' > "$OUTPUT"
echo '  "items": [' >> "$OUTPUT"

first=true
shopt -s nullglob
for jsonfile in data/processed/sanctionsfy*.json; do
    # Skip if this is the combined file itself
    if [[ "$jsonfile" == "$OUTPUT" ]]; then
        continue
    fi
    
    echo "Adding $jsonfile..."
    
    # Extract the items array from each file and append
    if [ "$first" = true ]; then
        jq -r '.items[]' "$jsonfile" | jq -s '.' | jq '.[]' >> "$OUTPUT"
        first=false
    else
        echo ',' >> "$OUTPUT"
        jq -r '.items[]' "$jsonfile" | jq -s '.' | jq '.[]' >> "$OUTPUT"
    fi
done

# Close the JSON structure
echo '' >> "$OUTPUT"
echo '  ]' >> "$OUTPUT"
echo '}' >> "$OUTPUT"

# Pretty print the result
echo "Formatting combined file..."
tmpfile="${OUTPUT}.tmp"
jq . "$OUTPUT" > "$tmpfile" && mv "$tmpfile" "$OUTPUT"

echo "Combined file created: $OUTPUT"
