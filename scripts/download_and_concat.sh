#!/bin/bash

# Download PDFs for fiscal years 2017-2026, convert to text, and concatenate results
# This script should be run from the repository root directory

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

OUTFILE="all_sanctions.txt"
tmpdir="tmp_sanctions"
mkdir -p "$tmpdir"

# Remove previous output if exists
rm -f "$OUTFILE"

for year in {17..26}
do
    url="https://www.courts.state.md.us/sites/default/files/import/attygrievance/pdfs/sanctionsfy${year}.pdf"
    pdf_file="$tmpdir/sanctionsfy${year}.pdf"
    txt_file="$tmpdir/sanctionsfy${year}.txt"
    echo "Downloading $url..."
    curl -s -o "$pdf_file" "$url"
    if [ -f "$pdf_file" ]; then
        echo "Converting $pdf_file to text..."
        pdftotext "$pdf_file" "$txt_file"
        cat "$txt_file" >> "$OUTFILE"
    fi
done

echo "All text files concatenated into $OUTFILE."

    # Remove non-ASCII characters from the concatenated file
    tmp_cleaned="${OUTFILE}.cleaned"
    LC_ALL=C tr -cd '\11\12\15\40-\176\n' < "$OUTFILE" > "$tmp_cleaned"
    mv "$tmp_cleaned" "$OUTFILE"

echo "All text files concatenated and cleaned into $OUTFILE."
