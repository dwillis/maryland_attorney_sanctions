# Maryland Attorney Sanctions

A repository for tracking and processing attorney disciplinary sanctions from the Maryland Attorney Grievance Commission.

## Overview

This project downloads, processes, and structures attorney sanction data from the [Maryland Courts website](https://www.courts.state.md.us/attygrievance/sanctions). The data covers fiscal years 2017-2026 and includes information about attorney disciplinary actions such as disbarments, suspensions, and reprimands.

## Repository Structure

```
.
├── data/
│   ├── processed/          # Processed JSON files by fiscal year
│   │   ├── sanctionsfy17.json
│   │   ├── sanctionsfy18.json
│   │   ├── ...
│   │   └── all_sanctions_combined.json
│   └── raw/               # Raw PDF and text files (generated, not tracked)
├── scripts/               # Processing and utility scripts
│   ├── download_and_concat.sh
│   ├── process_sanctionsfy_txt.sh
│   ├── compare_sanctionsfy_json.sh
│   └── pretty_print_sanctionsfy_json.sh
├── sanctions.schema.json  # JSON schema for sanctions data
└── README.md             # This file
```

## Data Schema

Each sanction record includes:
- `name`: Attorney's full name
- `action`: Type of disciplinary action (e.g., "Disbarred", "Indefinite Suspension")
- `date`: Date of the sanction (YYYY-MM-DD)
- `effective_date`: Effective date of the sanction, if different
- `reciprocal`: State or court that originated the action (if reciprocal)
- `reason`: Description of the misconduct

For detailed field descriptions and usage examples, see [DATA_DICTIONARY.md](DATA_DICTIONARY.md).

## Documentation

- **[DATA_DICTIONARY.md](DATA_DICTIONARY.md)** - Detailed field definitions and usage examples
- **[CONTRIBUTING.md](CONTRIBUTING.md)** - Development setup and contribution guidelines
- **[REORGANIZATION.md](REORGANIZATION.md)** - History of repository reorganization

## Usage

### Download and Process Data

**Quick start:** Run the entire pipeline:
```bash
make all
```

This will download, process, format, and combine all data.

**Individual steps:**

1. **Download PDFs and convert to text:**
   ```bash
   make download
   # or: bash scripts/download_and_concat.sh
   ```
   This downloads sanction PDFs from the Maryland Courts website, converts them to text, and concatenates them.

2. **Process text files to JSON:**
   ```bash
   make process
   # or: bash scripts/process_sanctionsfy_txt.sh
   ```
   This uses LLM to parse the text files according to the schema and generate JSON files.

3. **Pretty-print JSON files:**
   ```bash
   make format
   # or: bash scripts/pretty_print_sanctionsfy_json.sh
   ```
   Formats all JSON files for readability.

4. **Combine all JSON files:**
   ```bash
   make combine
   # or: bash scripts/combine_json.sh
   ```
   Merges all yearly JSON files into a single combined file.

5. **Compare JSON files:**
   ```bash
   make compare
   # or: bash scripts/compare_sanctionsfy_json.sh
   ```
   Generates side-by-side comparisons of JSON files.

### Other Commands

- **Clean up temporary files:**
  ```bash
  make clean
  ```

- **See all available commands:**
  ```bash
  make help
  ```

## Semantic Search with Embeddings

You can create a searchable database with embeddings to find sanctions similar to specific topics or keywords.

### Setup

**Note:** The `llm` tool requires an OpenAI API key. Set it with:
```bash
uv run llm keys set openai
```

1. **Create a SQLite database and insert the combined JSON data:**
   ```bash
   uv run sqlite-utils insert docs.db sanctions data/processed/all_sanctions_combined.json
   ```

   This creates a `docs.db` SQLite database and inserts all sanctions from the combined JSON file.

2. **Generate embeddings for the sanctions:**
   ```bash
   uv run llm embed-multi -d docs.db -m 3-small --sql "SELECT rowid, reason from sanctions"
   ```

   This command:
   - Creates embeddings for each sanction's `reason` field
   - Uses the `3-small` model (OpenAI's text-embedding-3-small)
   - Stores the embeddings in the database with a reference to each sanction's `rowid`

3. **Verify the embeddings collection was created:**
   ```bash
   uv run llm collections list -d docs.db
   ```

4. **Search for similar sanctions:**
   ```bash
   uv run llm similar -d docs.db sanctions -c "stealing"
   ```

   This finds sanctions with reasons similar to the concept of "stealing" (e.g., misappropriation, theft of client funds).

### Example Queries

Find sanctions related to specific misconduct types:

```bash
# Trust account violations
uv run llm similar -d docs.db sanctions -c "trust account misuse"

# Communication failures
uv run llm similar -d docs.db sanctions -c "failing to communicate with client"

# Criminal conduct
uv run llm similar -d docs.db sanctions -c "criminal conviction"

# Substance abuse related
uv run llm similar -d docs.db sanctions -c "drug or alcohol abuse"

# Dishonesty and fraud
uv run llm similar -d docs.db sanctions -c "lying to court"
```

**Limit results:**
```bash
uv run llm similar -d docs.db sanctions -c "stealing" -n 5
```

## Requirements

### Core Tools
- bash
- curl
- pdftotext (from poppler-utils)
- jq
- uv (Python package installer)

### LLM Tools
- **llm** - Command-line tool for LLM access
  - Install: `uv tool install llm`
  - For embeddings: `uv run llm install llm-embed-models`
  - Set API key: `uv run llm keys set openai`
- **sqlite-utils** - SQLite database manipulation tool
  - Install: `uv tool install sqlite-utils`

### Installation

**macOS:**
```bash
brew install poppler jq
curl -LsSf https://astral.sh/uv/install.sh | sh
uv tool install llm
uv tool install sqlite-utils
```

**Ubuntu/Debian:**
```bash
sudo apt-get install poppler-utils jq curl
curl -LsSf https://astral.sh/uv/install.sh | sh
uv tool install llm
uv tool install sqlite-utils
```

## Data Source

Data is sourced from the Maryland Attorney Grievance Commission:
https://www.courts.state.md.us/attygrievance/sanctions

## License

See [LICENSE](LICENSE) file for details.