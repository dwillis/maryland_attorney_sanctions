# Maryland Attorney Sanctions

A repository for tracking and processing attorney disciplinary sanctions from the Maryland Attorney Grievance Commission.

## Overview

This project downloads, processes, and structures attorney sanction data from the [Maryland Courts website](https://www.courts.state.md.us/attygrievance/sanctions). The data covers fiscal years 2017 to the present and includes information about attorney disciplinary actions such as disbarments, suspensions, and reprimands.

## Repository Structure

```
.
├── data/
│   └── processed/          # Processed JSON files by fiscal year
│       ├── sanctionsfy17.json
│       ├── sanctionsfy18.json
│       ├── ...
│       └── all_sanctions_combined.json
├── scripts/                # Processing and utility scripts
│   ├── download.sh
│   ├── process_sanctionsfy_txt.sh
│   ├── pretty_print_sanctionsfy_json.sh
│   ├── combine_json.sh
│   ├── validate_json.sh
│   └── build_db.sh
├── sanctions.schema.json   # JSON schema for sanctions data
├── metadata.yaml           # Datasette configuration for the web interface
├── docs.db                 # SQLite database (records, full-text search, embeddings)
├── DATA_DICTIONARY.md      # Detailed field documentation
├── Makefile                # Task runner for common commands
└── README.md               # This file
```

## Data Schema

Each sanction record includes:
- `name`: Attorney's full name (`SURNAME, First Middle`)
- `action`: Type of disciplinary action (e.g., "Disbarred", "Indefinite Suspension")
- `date`: Date of the sanction (YYYY-MM-DD)
- `effective_date`: Effective date of the sanction, if different
- `reciprocal`: State or court that originated the action (if reciprocal)
- `reason`: Description of the misconduct

Records in `all_sanctions_combined.json` also carry a `fiscal_year` field derived from the source report.

For detailed field descriptions and usage examples, see [DATA_DICTIONARY.md](DATA_DICTIONARY.md).

## Usage

### Download and Process Data

**Quick start:** Run the entire pipeline:
```bash
make all
```

This will download, process, format, combine, and validate all data, then build the SQLite database.

**Individual steps:**

1. **Download PDFs and convert to text:**
   ```bash
   make download
   # or: bash scripts/download.sh
   ```
   This downloads sanction PDFs from the Maryland Courts website (FY2017 through the current fiscal year) and converts them to cleaned text files in `tmp_sanctions/`.

2. **Process text files to JSON:**
   ```bash
   make process
   # or: bash scripts/process_sanctionsfy_txt.sh
   ```
   This uses `llm` and gpt-5-mini to parse the text files according to the schema and generate JSON files.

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
   Merges all yearly JSON files into a single combined file, tagging each record with its fiscal year and normalizing missing optional fields.

5. **Validate the data:**
   ```bash
   make validate
   # or: bash scripts/validate_json.sh
   ```
   Checks all JSON files for parse errors, missing required fields, malformed dates, and inconsistent conventions. Because the processing step relies on an LLM, run this after every `make process` to catch extraction drift before it lands in the data.

6. **Build the database:**
   ```bash
   make db
   # or: bash scripts/build_db.sh
   ```
   Rebuilds `docs.db` from the combined file, enables full-text search, and generates embeddings (if an OpenAI key is configured; see below).

### Web Interface

Browse the data with [Datasette](https://datasette.io/):

```bash
make serve
```

Then open http://localhost:8001. The interface (configured in `metadata.yaml`) provides:
- Full-text search across names, actions, and reasons
- Facets by action type, fiscal year, and reciprocal jurisdiction
- Canned queries: sanctions per year, sanctions by action type, all disbarments, reciprocal actions by jurisdiction, and attorneys with multiple sanctions
- JSON and CSV export of any view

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

`make db` stores embeddings of each sanction's `reason` field in `docs.db`, enabling semantic similarity search. Embeddings are generated locally with [Ollama](https://ollama.com/) and the `qwen3-embedding:4b` model — no API key needed.

**Setup:**
```bash
# Install Ollama (see https://ollama.com/download), then:
ollama pull qwen3-embedding:4b
```
If the Ollama server isn't running, `make db` still builds the database and full-text search, and skips embeddings; re-run it after starting Ollama.

**Search for similar sanctions:**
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
- **llm** - Command-line tool for LLM access (installed via `uv sync`)
  - An OpenAI API key is only needed for the extraction step (`make process`, which uses gpt-5-mini): `uv run llm keys set openai`
- **llm-ollama** - llm plugin for Ollama models, used for embeddings (installed via `uv sync`)
- **Ollama** - Local model server for embeddings ([install](https://ollama.com/download), then `ollama pull qwen3-embedding:4b`)
- **sqlite-utils** - SQLite database manipulation tool (installed via `uv sync`)
- **datasette** - Web interface for the database (installed via `uv sync`)

### Installation

**macOS:**
```bash
brew install poppler jq
curl -LsSf https://astral.sh/uv/install.sh | sh
uv sync
```

**Ubuntu/Debian:**
```bash
sudo apt-get install poppler-utils jq curl
curl -LsSf https://astral.sh/uv/install.sh | sh
uv sync
```

## Data Source

Data is sourced from the Maryland Attorney Grievance Commission:
https://www.courts.state.md.us/attygrievance/sanctions

## Data Quality Notes

- Extraction is LLM-based, so always run `make validate` after processing; it fails on structural problems and warns about cross-year duplicates and dates outside the expected fiscal year.
- A few records legitimately appear in more than one fiscal year report (the Commission occasionally lists the same action twice); validation reports these as warnings.

## License

See [LICENSE](LICENSE) file for details.
