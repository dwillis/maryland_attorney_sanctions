#!/bin/bash

# Validate the processed JSON files. Hard failures (exit 1): unparseable JSON,
# missing/empty required fields, malformed dates, Yes/No reciprocal values.
# Warnings (reported, exit 0): duplicate records across years, sanction dates
# outside the file's fiscal year, names not in "SURNAME, First" format.
# This script should be run from the repository root directory
# Usage: bash scripts/validate_json.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

errors=0

fail() { echo "  ERROR: $1"; errors=$((errors + 1)); }
warn() { echo "  WARN:  $1"; }

shopt -s nullglob
files=(data/processed/sanctionsfy*.json)

if [ ${#files[@]} -eq 0 ]; then
    echo "No sanctionsfy*.json files found in data/processed/."
    exit 1
fi

total=0
for f in "${files[@]}"; do
    echo "Checking $f..."

    if ! jq empty "$f" 2>/dev/null; then
        fail "not valid JSON"
        continue
    fi

    count=$(jq '.items | length' "$f" 2>/dev/null)
    if [ -z "$count" ] || [ "$count" = "null" ]; then
        fail "missing .items array"
        continue
    fi
    if [ "$count" -eq 0 ]; then
        warn "contains no records"
    fi
    total=$((total + count))
    echo "  $count records"

    # Required fields must be present and non-empty
    bad=$(jq -r '[.items[] | select((.name // "") == "" or (.action // "") == "" or (.date // "") == "" or (.reason // "") == "")] | length' "$f")
    [ "$bad" -gt 0 ] && fail "$bad record(s) with missing/empty name, action, date, or reason"

    # Dates must be YYYY-MM-DD; effective_date may be empty
    bad=$(jq -r '[.items[] | select((.date // "" | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$") | not) or ((.effective_date // "") != "" and (.effective_date | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$") | not)))] | length' "$f")
    [ "$bad" -gt 0 ] && fail "$bad record(s) with malformed date or effective_date"

    # reciprocal must be a jurisdiction or empty, never Yes/No
    bad=$(jq -r '[.items[] | select(.reciprocal // "" | test("^(yes|no)$"; "i"))] | length' "$f")
    [ "$bad" -gt 0 ] && fail "$bad record(s) with Yes/No reciprocal value (should be a jurisdiction or empty)"

    # Names should follow "SURNAME, First Middle" convention
    jq -r '.items[] | select(.name // "" | contains(",") | not) | .name' "$f" | while read -r name; do
        warn "name not in 'SURNAME, First' format: $name"
    done

    # Sanction dates should fall within the file's fiscal year (July-June)
    fy=$((2000 + $(basename "$f" .json | sed 's/sanctionsfy//')))
    jq -r --argjson fy "$fy" '.items[] | select((.date // "") != "") |
        ((.date[0:4] | tonumber) + (if (.date[5:7] | tonumber) >= 7 then 1 else 0 end)) as $dfy |
        select($dfy != $fy) | "\(.name) (\(.date))"' "$f" | while read -r rec; do
        warn "date outside FY$fy: $rec"
    done
done

echo ""
echo "Checking for duplicate records across years..."
jq -rs '[.[] | .items[]] | group_by([.name, .action, .date]) | map(select(length > 1) | .[0] | "\(.name) | \(.action) | \(.date)") | .[]' "${files[@]}" | while read -r dup; do
    warn "duplicate across files: $dup"
done

COMBINED="data/processed/all_sanctions_combined.json"
echo ""
echo "Checking $COMBINED..."
if [ ! -f "$COMBINED" ]; then
    warn "combined file missing — run 'make combine'"
elif ! jq empty "$COMBINED" 2>/dev/null; then
    fail "combined file is not valid JSON"
else
    ccount=$(jq '.items | length' "$COMBINED")
    if [ "$ccount" != "$total" ]; then
        fail "combined file has $ccount records but yearly files total $total — run 'make combine'"
    else
        echo "  $ccount records (matches yearly total)"
    fi
    missing_fy=$(jq '[.items[] | select(.fiscal_year == null)] | length' "$COMBINED")
    [ "$missing_fy" -gt 0 ] && fail "$missing_fy record(s) missing fiscal_year"
fi

echo ""
if [ "$errors" -gt 0 ]; then
    echo "Validation FAILED: $errors error(s)."
    exit 1
fi
echo "Validation passed ($total records)."
exit 0
