"""
rename-by-csv.py

Renames files in a folder based on a CSV mapping.

The CSV needs two columns: `original_file` and `filename`. Comma- and
semicolon-separated files are both accepted (Excel on a German system
exports with semicolons).

Missing files, empty rows, unchanged names, and targets that already exist
are skipped so existing files are never overwritten.

Usage:
    python3 rename-by-csv.py <mapping.csv> <target-folder> [--dry-run]
"""

import argparse
import csv
import sys
from pathlib import Path

REQUIRED_COLUMNS = {"original_file", "filename"}


def read_rows(csv_path):
    with open(csv_path, newline="", encoding="utf-8-sig") as f:
        sample = f.read(4096)
        f.seek(0)
        try:
            dialect = csv.Sniffer().sniff(sample, delimiters=",;")
        except csv.Error:
            dialect = csv.excel
        reader = csv.DictReader(f, dialect=dialect)
        missing = REQUIRED_COLUMNS - set(reader.fieldnames or [])
        if missing:
            sys.exit(f"CSV is missing column(s): {', '.join(sorted(missing))}")
        return list(reader)


def rename_files(rows, target_dir, dry_run=False):
    renamed = 0
    skipped = 0

    for row in rows:
        old_name = (row["original_file"] or "").strip()
        new_name = (row["filename"] or "").strip()

        if not old_name or not new_name:
            continue

        if old_name == new_name:
            print(f"SKIP: {old_name} unchanged")
            skipped += 1
            continue

        old_path = target_dir / old_name
        new_path = target_dir / new_name

        if not old_path.is_file():
            print(f"SKIP: {old_name} not found")
            skipped += 1
            continue

        # Allow case-only renames on case-insensitive filesystems (e.g. macOS APFS)
        if new_path.exists() and not old_path.samefile(new_path):
            print(f"SKIP: {new_name} already exists")
            skipped += 1
            continue

        if dry_run:
            print(f"DRY RUN: {old_name} -> {new_name}")
        else:
            old_path.rename(new_path)
            print(f"RENAMED: {old_name} -> {new_name}")
        renamed += 1

    return renamed, skipped


def parse_args():
    parser = argparse.ArgumentParser(
        description="Rename files in a folder based on a CSV mapping (original_file, filename)."
    )
    parser.add_argument("csv_path", type=Path, help="Path to the CSV mapping file")
    parser.add_argument("target_folder", type=Path, help="Folder containing the files to rename")
    parser.add_argument(
        "-n",
        "--dry-run",
        action="store_true",
        help="Preview renames without modifying any files",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    csv_path = args.csv_path.expanduser()
    target_dir = args.target_folder.expanduser()

    if not csv_path.is_file():
        sys.exit(f"CSV file not found: {csv_path}")
    if not target_dir.is_dir():
        sys.exit(f"Target folder not found: {target_dir}")

    rows = read_rows(csv_path)
    renamed, skipped = rename_files(rows, target_dir, dry_run=args.dry_run)

    if args.dry_run:
        print(f"\nDry run: {renamed} would be renamed, {skipped} skipped")
    else:
        print(f"\nDone: {renamed} renamed, {skipped} skipped")


if __name__ == "__main__":
    main()
