.PHONY: help download process format compare combine clean all

help:
	@echo "Maryland Attorney Sanctions - Available targets:"
	@echo ""
	@echo "  download  - Download PDFs and convert to text"
	@echo "  process   - Process text files to JSON"
	@echo "  format    - Pretty-print JSON files"
	@echo "  combine   - Combine all JSON files into one"
	@echo "  compare   - Compare JSON files side-by-side"
	@echo "  all       - Run download, process, format, and combine"
	@echo "  clean     - Remove temporary files"
	@echo ""

download:
	@echo "Downloading and processing PDFs..."
	@bash scripts/download_and_concat.sh

process:
	@echo "Processing text files to JSON..."
	@bash scripts/process_sanctionsfy_txt.sh

format:
	@echo "Formatting JSON files..."
	@bash scripts/pretty_print_sanctionsfy_json.sh

combine:
	@echo "Combining JSON files..."
	@bash scripts/combine_json.sh

compare:
	@echo "Comparing JSON files..."
	@bash scripts/compare_sanctionsfy_json.sh

all: download process format combine
	@echo "All processing complete!"

clean:
	@echo "Cleaning temporary files..."
	@rm -rf tmp_sanctions/
	@rm -f all_sanctions.txt
	@rm -f *.sdiff.txt
	@echo "Clean complete!"
