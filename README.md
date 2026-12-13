# design-production-scripts

Small scripts that take the repetitive work out of design production — renaming exports, setting up documents, formatting pasted content, and other things that shouldn't require manual effort.

Built for InDesign, Illustrator, and macOS.

## Usage

- **InDesign (`.jsx`)** — Copy into your InDesign `Scripts Panel` folder and run from **Window → Utilities → Scripts**.
- **Illustrator (`.jsx`)** — Run via **File → Scripts → Other Script…**, or copy into Illustrator's `Presets/<locale>/Scripts` folder.
- **macOS (`.applescript`)** — Open in Script Editor to run or export as an app/Quick Action, or run from the terminal with `osascript <script>`.
- **Python (`.py`)** — Check the settings and arguments in the tables below, then run `python3 <script> [arguments]`. Five scripts use only the standard library. The other two require packages you can install in a virtual environment.
  - For Excel workbooks, run `python3 -m pip install pandas openpyxl`.
  - For JPEG metadata, run `python3 -m pip install piexif`.
- **Node (`general/csv-to-chart/`)** — Run `npm install` inside the folder; see its own [README](general/csv-to-chart/README.md).

## Scripts

### InDesign
Adobe InDesign scripts (ExtendScript/JSX and Python).

| Script | Description |
|--------|-------------|
| [`apply-markdown.jsx`](indesign/apply-markdown.jsx) | Converts pasted Markdown text (e.g. from LLM output) into InDesign paragraph and character styles, including native table conversion with applied paragraph and table styles |
| [`batch-export-pdf.jsx`](indesign/batch-export-pdf.jsx) | Batch-exports all `.indd` files in a selected folder to PDF using the High Quality Print preset — saves into a `PDF/` subfolder |
| [`batch-export-interactive.jsx`](indesign/batch-export-interactive.jsx) | Batch-exports all `.indd` files in a selected folder to Interactive PDF — saves into a `PDF_Interactive/` subfolder |
| [`batch-export-jpeg.jsx`](indesign/batch-export-jpeg.jsx) | Batch-exports all `.indd` files in a selected folder to JPEG (one file per page, high quality) — saves into a `JPEG/` subfolder |
| [`clean-up-layers.jsx`](indesign/clean-up-layers.jsx) | Sorts all page items into three layers (Text, Images, Vectors) based on content type — useful for organizing old, unstructured documents |
| [`export-web-print.jsx`](indesign/export-web-print.jsx) | Requires InDesign PDF export presets named `Web` and `Print`. Their settings determine the quality of `<name>-web.pdf` and `<name>-print.pdf`, saved in `PDFs/` beside the document. |
| [`md-to-text-frame.jsx`](indesign/md-to-text-frame.jsx) | Places the contents of a Markdown file into the selected text frame — opens a file picker and inserts the raw text |
| [`rename-by-week.py`](indesign/rename-by-week.py) | **Renames every file in the folder in place**, including hidden files. Use a dedicated folder and check for name collisions first. Set `folder`, `starting_week`, `starting_year` and `files_per_week` in the script. It assigns ISO weeks in modification order, oldest first (e.g. `2026-KW03.jpg` or `2026-KW03-01.jpg` for multiple files per week). ([docs](indesign/rename-by-week.md)) |
| [`restructure-xml.py`](indesign/restructure-xml.py) | Reads `input.xml` and writes `output.xml` in the working directory. Expects rows inside a `<Story>` element, each with a `<Kategorie>` child. Moves each distinct category before its first row and removes the field from all rows. |
| [`save-version.jsx`](indesign/save-version.jsx) | Freezes the active document as the next numbered version — copies it to `Versionen/<name>-vNN.indd` and exports `PDFs/<name>-vNN.pdf` with a selectable PDF preset ([docs](indesign/save-version.md)) |
| [`setup-layers.jsx`](indesign/setup-layers.jsx) | Sets up a standardized layer structure (Images, Vectors, Text) with assigned colors, renaming default layers if present |
| [`xml-tags-to-styles.jsx`](indesign/xml-tags-to-styles.jsx) | Creates matching paragraph styles from all XML tags in the document — useful for bootstrapping an XML import workflow |

### Illustrator
Adobe Illustrator scripts (ExtendScript/JSX).

| Script | Description |
|--------|-------------|
| [`setup-layers-en.jsx`](illustrator/setup-layers-en.jsx) | Builds the nine-layer structure for brand/logo master documents with English layer names (Notes → Background), locks the three non-printing guide layers, and leaves Logo-Color active |
| [`setup-layers-de.jsx`](illustrator/setup-layers-de.jsx) | Same layer structure with German layer names (Anmerkungen → Hintergrund), leaving Logo-Farbig active |
| [`colorize-layers-en.jsx`](illustrator/colorize-layers-en.jsx) | Duplicates the artwork from Logo-Color onto Logo-Positive (100% black) and Logo-Negative (white), applying the respective CMYK fill to each copy |
| [`colorize-layers-de.jsx`](illustrator/colorize-layers-de.jsx) | Same for the German layer set: Logo-Farbig → Logo-Positiv and Logo-Negativ |
| [`export-layers.jsx`](illustrator/export-layers.jsx) | Saves each layer as a separate `.ai` file named after the document and layer |
| [`export-layers-svg.jsx`](illustrator/export-layers-svg.jsx) | Exports each layer as a separate SVG file into an `SVG/` subfolder next to the source file |
| [`export-print.jsx`](illustrator/export-print.jsx) | Exports EPS, SVG, and PDF into separate subfolders next to the source file |
| [`export-web.jsx`](illustrator/export-web.jsx) | Exports SVG and high-res PNG (300 DPI, transparent) into separate subfolders next to the source file |

### macOS
macOS automation scripts (AppleScript).

| Script | Description |
|--------|-------------|
| [`create-folder-tree.applescript`](macos/create-folder-tree.applescript) | Creates a folder tree in a chosen location from an editable list of relative paths, preserving existing contents |
| [`create-mailboxes.applescript`](macos/create-mailboxes.applescript) | Creates a mailbox tree in Mail.app from a list of `Parent/Child` paths — skips existing mailboxes and runs as a dry run unless passed `create` |
| [`create-project-folder.applescript`](macos/create-project-folder.applescript) | Creates a numbered Adobe project folder (`CCCC-YYPPP`, e.g. `0001-26001`) with `Links/`, `PDFs/`, `Versionen/`, and `Zuarbeit/` subfolders, pre-filling the next free project number |
| [`rename-file.applescript`](macos/rename-file.applescript) | Renames a single file to `typ-gegenstand[-kontext]-YYYY-MM-DD.ext` via interactive prompts, applying kebab-case, German umlaut transliteration, and today's ISO date without overwriting existing files |
| [`rename-images.applescript`](macos/rename-images.applescript) | Batch-renames image files in a folder using `{project-id}_{location}_{sequence}.ext` — prompts for project ID, location, and start number, sorted by modification date (oldest first) |

### General
Cross-platform utilities — renaming, data conversion, image metadata, and charts.

| Script | Description |
|--------|-------------|
| [`create-folders.py`](general/create-folders.py) | Place a UTF-8 `folders.md` beside the script. Each `- item` creates a folder under `output/` beside the script, with two spaces per nesting level. Edit `input_file` and `base_path` to change these paths. |
| [`rename-by-csv.py`](general/rename-by-csv.py) | Renames files in a folder based on a CSV mapping (`original_file`, `filename`; comma or semicolon) — skips missing files and name conflicts, supports `--dry-run` (`python3 rename-by-csv.py <csv> <folder> [--dry-run]`) |
| [`csv-to-xml.py`](general/csv-to-xml.py) | Converts a comma-separated UTF-8 CSV to XML, using headers as element names within each `<Row>`. Defaults to `Speisekarte-Grid view.csv` and `Speisekarte-Grid view.xml` in the working directory. Edit `csv_file` and `xml_file` to change them. |
| [`excel-titlecase.py`](general/excel-titlecase.py) | Uses `pandas` and `openpyxl` to title-case one column and write the selected sheet to a new workbook. Replace the hardcoded `file_path` and `output_file_path` and set `sheet_name` and `column_name` before running. |
| [`image-exif-description.py`](general/image-exif-description.py) | Requires `piexif`. Writes captions to the EXIF `ImageDescription` field of JPEG copies without re-encoding. Use a comma- or semicolon-separated CSV with `filename` and `description` columns. Run `python3 image-exif-description.py <descriptions.csv> <image-folder> <output-folder>`. |
| [`csv-to-chart/`](general/csv-to-chart/) | Renders CSV data (`category`, `value` columns) as SVG bar charts using Observable Plot — single file (`chart.js`) or batch mode for all CSVs in a folder (`batch.js`) |
