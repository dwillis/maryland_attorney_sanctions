.PHONY: help download process format combine validate db serve clean all

help:
	@echo "Maryland Attorney Sanctions - Available targets:"
	@echo ""
	@echo "  download  - Download PDFs and convert to text"
	@echo "  process   - Process text files to JSON"
	@echo "  format    - Pretty-print JSON files"
	@echo "  combine   - Combine all JSON files into one"
	@echo "  validate  - Validate the processed JSON files"
	@echo "  db        - Build docs.db (records, full-text search, embeddings)"
	@echo "  serve     - Serve docs.db with Datasette"
	@echo "  all       - Run download, process, format, combine, validate, and db"
	@echo "  clean     - Remove temporary files"
	@echo ""

download:
	@echo "Downloading and processing PDFs..."
	@bash scripts/download.sh

process:
	@echo "Processing text files to JSON..."
	@bash scripts/process_sanctionsfy_txt.sh

format:
	@echo "Formatting JSON files..."
	@bash scripts/pretty_print_sanctionsfy_json.sh

combine:
	@echo "Combining JSON files..."
	@bash scripts/combine_json.sh

validate:
	@echo "Validating JSON files..."
	@bash scripts/validate_json.sh

db:
	@echo "Building docs.db..."
	@bash scripts/build_db.sh

serve:
	@uv run datasette docs.db --metadata metadata.yaml

all: download process format combine validate db
	@echo "All processing complete!"

clean:
	@echo "Cleaning temporary files..."
	@rm -rf tmp_sanctions/
	@echo "Clean complete!"
