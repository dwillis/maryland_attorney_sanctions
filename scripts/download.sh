#!/bin/bash

# Download sanction PDFs from FY2017 through the current fiscal year and
# convert each to cleaned text in tmp_sanctions/.
# Maryland fiscal years run July-June, so FY = calendar year + 1 from July on.
# This script should be run from the repository root directory
# Usage: bash scripts/download.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

tmpdir="tmp_sanctions"
mkdir -p "$tmpdir"

START_YEAR=17
month=$(date +%m)
year=$(date +%Y)
if [ "$month" -ge 7 ]; then
    END_YEAR=$(( (year + 1) % 100 ))
else
    END_YEAR=$(( year % 100 ))
fi

for year in $(seq "$START_YEAR" "$END_YEAR")
do
    url="https://www.courts.state.md.us/sites/default/files/import/attygrievance/pdfs/sanctionsfy${year}.pdf"
    pdf_file="$tmpdir/sanctionsfy${year}.pdf"
    txt_file="$tmpdir/sanctionsfy${year}.txt"
    echo "Downloading $url..."
    if ! curl -sSf -o "$pdf_file" "$url"; then
        echo "  WARN: download failed (HTTP error) — skipping FY${year}"
        rm -f "$pdf_file"
        continue
    fi
    echo "Converting $pdf_file to text..."
    pdftotext "$pdf_file" "$txt_file"
    # Strip non-ASCII characters (smart quotes, etc.) before LLM processing
    tmp_cleaned="${txt_file}.cleaned"
    LC_ALL=C tr -cd '\11\12\15\40-\176' < "$txt_file" > "$tmp_cleaned"
    mv "$tmp_cleaned" "$txt_file"
done

echo "Downloaded and converted PDFs in $tmpdir/."
