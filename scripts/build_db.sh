#!/bin/bash

# Build docs.db from the combined JSON file: insert records, enable full-text
# search, and (if an OpenAI key is configured for llm) generate embeddings.
# This script should be run from the repository root directory
# Usage: bash scripts/build_db.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$REPO_ROOT"

COMBINED="data/processed/all_sanctions_combined.json"
DB="docs.db"

if [ ! -f "$COMBINED" ]; then
    echo "Missing $COMBINED — run 'make combine' first."
    exit 1
fi

echo "Rebuilding $DB from $COMBINED..."
rm -f "$DB"

jq '.items' "$COMBINED" | uv run sqlite-utils insert "$DB" sanctions -

echo "Enabling full-text search on name, action, reason..."
uv run sqlite-utils enable-fts "$DB" sanctions name action reason

count=$(uv run sqlite-utils query "$DB" "SELECT COUNT(*) AS n FROM sanctions" | jq '.[0].n')
echo "Inserted $count records."

EMBED_MODEL="qwen3-embedding:4b"

if curl -sf http://localhost:11434/api/version >/dev/null 2>&1; then
    echo "Generating embeddings (Ollama $EMBED_MODEL)..."
    if uv run llm embed-multi sanctions -d "$DB" -m "$EMBED_MODEL" --store --sql "SELECT rowid, reason FROM sanctions"; then
        echo "Embeddings stored in collection 'sanctions'."
    else
        echo "WARN: embedding generation failed — database built without embeddings."
        echo "Make sure the model is available ('ollama pull $EMBED_MODEL') and re-run this script."
    fi
else
    echo "Ollama server not reachable at localhost:11434 — skipping embeddings."
    echo "Start Ollama, then re-run this script to add them."
fi

echo "Done: $DB"
