# design-production-scripts

Small scripts that take the repetitive work out of design production — renaming exports, setting up documents, formatting pasted content, and other things that shouldn't require manual effort.

Built for InDesign, Illustrator, and macOS.

## Usage

- **InDesign (`.jsx`)** — Copy into your InDesign `Scripts Panel` folder and run from **Window → Utilities → Scripts**.
- **Illustrator (`.jsx`)** — Run via **File → Scripts → Other Script…**, or copy into Illustrator's `Presets/<locale>/Scripts` folder.
- **macOS (`.applescript`)** — Open in Script Editor to run or export as an app/Quick Action, or run from the terminal with `osascript <script>`.
- **Python (`.py`)** — Run with `python3 <script>`. Most use the standard library only; check the top of each script for optional dependencies (e.g. `piexif`, `openpyxl`).
- **Node (`general/csv-to-chart/`)** — Run `npm install` inside the folder; see its own [README](general/csv-to-chart/README.md).

## Scripts

### InDesign
Adobe InDesign scripts (ExtendScript/JSX and Python).

| Script | Description |
|--------|-------------|
| [`indesign/apply-markdown.jsx`](indesign/apply-markdown.jsx) | Converts pasted Markdown text (e.g. from LLM output) into InDesign paragraph and character styles, including native table conversion with applied paragraph and table styles |
| [`indesign/batch-export-pdf.jsx`](indesign/batch-export-pdf.jsx) | Batch-exports all `.indd` files in a selected folder to PDF using the High Quality Print preset — saves into a `PDF/` subfolder |
| [`indesign/batch-export-interactive.jsx`](indesign/batch-export-interactive.jsx) | Batch-exports all `.indd` files in a selected folder to Interactive PDF — saves into a `PDF_Interactive/` subfolder |
| [`indesign/batch-export-jpeg.jsx`](indesign/batch-export-jpeg.jsx) | Batch-exports all `.indd` files in a selected folder to JPEG (one file per page, high quality) — saves into a `JPEG/` subfolder |
| [`indesign/clean-up-layers.jsx`](indesign/clean-up-layers.jsx) | Sorts all page items into three layers (Text, Images, Vectors) based on content type — useful for organizing old, unstructured documents |
| [`indesign/export-web-print.jsx`](indesign/export-web-print.jsx) | Exports two PDFs at once — web-optimized (`-web.pdf`) for client delivery and high-res (`-print.pdf`) for print and mockups — saves to the project's `PDFs/` subfolder |
| [`indesign/md-to-text-frame.jsx`](indesign/md-to-text-frame.jsx) | Places the contents of a Markdown file into the selected text frame — opens a file picker and inserts the raw text |
| [`indesign/rename-by-week.py`](indesign/rename-by-week.py) | Renames InDesign exports by ISO calendar week (German `KW` format, e.g. `2026-KW03`), sorted by modified date — adds a sequence suffix only when multiple files share a week ([docs](indesign/rename-by-week.md)) |
| [`indesign/restructure-xml.py`](indesign/restructure-xml.py) | Restructures an XML file for InDesign import by extracting category values from rows into standalone elements |
| [`indesign/save-version.jsx`](indesign/save-version.jsx) | Freezes the active document as the next numbered version — copies it to `Versionen/<name>-vNN.indd` and exports `PDFs/<name>-vNN.pdf` with a selectable PDF preset ([docs](indesign/save-version.md)) |
| [`indesign/setup-layers.jsx`](indesign/setup-layers.jsx) | Sets up a standardized layer structure (Images, Vectors, Text) with assigned colors, renaming default layers if present |
| [`indesign/xml-tags-to-styles.jsx`](indesign/xml-tags-to-styles.jsx) | Creates matching paragraph styles from all XML tags in the document — useful for bootstrapping an XML import workflow |

### Illustrator
Adobe Illustrator scripts (ExtendScript/JSX).

| Script | Description |
|--------|-------------|
| [`illustrator/setup-layers-en.jsx`](illustrator/setup-layers-en.jsx) | Builds the nine-layer structure for brand/logo master documents with English layer names (Notes → Background), locks the three non-printing guide layers, and leaves Logo-Color active |
| [`illustrator/setup-layers-de.jsx`](illustrator/setup-layers-de.jsx) | Same layer structure with German layer names (Anmerkungen → Hintergrund), leaving Logo-Farbig active |
| [`illustrator/colorize-layers-en.jsx`](illustrator/colorize-layers-en.jsx) | Duplicates the artwork from Logo-Color onto Logo-Positive (100% black) and Logo-Negative (white), applying the respective CMYK fill to each copy |
| [`illustrator/colorize-layers-de.jsx`](illustrator/colorize-layers-de.jsx) | Same for the German layer set: Logo-Farbig → Logo-Positiv and Logo-Negativ |
| [`illustrator/export-layers.jsx`](illustrator/export-layers.jsx) | Saves each layer as a separate `.ai` file named after the document and layer |
| [`illustrator/export-layers-svg.jsx`](illustrator/export-layers-svg.jsx) | Exports each layer as a separate SVG file into an `SVG/` subfolder next to the source file |
| [`illustrator/export-print.jsx`](illustrator/export-print.jsx) | Exports EPS, SVG, and PDF into separate subfolders next to the source file |
| [`illustrator/export-web.jsx`](illustrator/export-web.jsx) | Exports SVG and high-res PNG (300 DPI, transparent) into separate subfolders next to the source file |

### macOS
macOS automation scripts (AppleScript).

| Script | Description |
|--------|-------------|
| [`macos/create-mailboxes.applescript`](macos/create-mailboxes.applescript) | Creates a mailbox tree in Mail.app from a list of `Parent/Child` paths — skips existing mailboxes and runs as a dry run unless passed `create` |
| [`macos/create-project-folder.applescript`](macos/create-project-folder.applescript) | Creates a numbered Adobe project folder (`CCCC-YYPPP`, e.g. `0001-26001`) with `Links/`, `PDFs/`, `Versionen/`, and `Zuarbeit/` subfolders, pre-filling the next free project number |
| [`macos/rename-file.applescript`](macos/rename-file.applescript) | Renames a single file to `typ-gegenstand[-kontext]-YYYY-MM-DD.ext` via interactive prompts, applying kebab-case, German umlaut transliteration, and today's ISO date without overwriting existing files |
| [`macos/rename-images.applescript`](macos/rename-images.applescript) | Batch-renames image files in a folder using `{project-id}_{location}_{sequence}.ext` — prompts for project ID, location, and start number, sorted by modification date (oldest first) |

### General
Cross-platform utilities — renaming, data conversion, image metadata, and charts.

| Script | Description |
|--------|-------------|
| [`general/create-folders.py`](general/create-folders.py) | Creates a folder hierarchy from a Markdown list — each `- item` becomes a folder, indentation (2 spaces) defines nesting |
| [`general/rename-by-csv.py`](general/rename-by-csv.py) | Renames files in a folder based on a CSV mapping (`original_file`, `filename`; comma or semicolon) — skips missing files and name conflicts, supports `--dry-run` (`python3 rename-by-csv.py <csv> <folder> [--dry-run]`) |
| [`general/csv-to-xml.py`](general/csv-to-xml.py) | Converts a CSV file to XML — each row becomes a `<Row>` element with child elements per column, UTF-8 encoded |
| [`general/excel-titlecase.py`](general/excel-titlecase.py) | Converts a specified column in an Excel file to title case and saves the result as a new file |
| [`general/image-exif-description.py`](general/image-exif-description.py) | Writes captions from a CSV (`filename`, `description`) into the EXIF `ImageDescription` field of JPEGs without re-encoding — saves copies to an output folder (requires `piexif`) |
| [`general/csv-to-chart/`](general/csv-to-chart/) | Renders CSV data (`category`, `value` columns) as SVG bar charts using Observable Plot — single file (`chart.js`) or batch mode for all CSVs in a folder (`batch.js`) |
