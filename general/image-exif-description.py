"""
image-exif-description.py

Writes descriptions from a CSV into the EXIF ImageDescription field of JPEG
images, e.g. to prepare captions before uploading the images to WordPress
(WordPress reads this field on upload and uses it as the image caption).

The CSV needs two columns: `filename` and `description`. Comma- and
semicolon-separated files are both accepted (Excel on a German system
exports with semicolons).

Originals are never changed: each image is copied to the output folder and
the description is inserted into the copy's metadata without re-encoding,
so image quality and all other EXIF data (camera, date, orientation) are kept.

Usage:
    python3 image-exif-description.py <descriptions.csv> <image-folder> <output-folder>

Requires: piexif  (pip install piexif)
"""

import csv
import shutil
import sys
from pathlib import Path

import piexif

JPEG_EXTENSIONS = {".jpg", ".jpeg"}


def read_rows(csv_path):
    with open(csv_path, newline="", encoding="utf-8-sig") as f:
        sample = f.read(4096)
        f.seek(0)
        try:
            dialect = csv.Sniffer().sniff(sample, delimiters=",;")
        except csv.Error:
            dialect = csv.excel
        reader = csv.DictReader(f, dialect=dialect)
        missing = {"filename", "description"} - set(reader.fieldnames or [])
        if missing:
            sys.exit(f"CSV is missing column(s): {', '.join(sorted(missing))}")
        return list(reader)


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__.split("Usage:")[1].split("Requires:")[0].strip())

    csv_path, image_dir, output_dir = (Path(a).expanduser() for a in sys.argv[1:])

    if not image_dir.is_dir():
        sys.exit(f"Image folder not found: {image_dir}")
    if output_dir.resolve() == image_dir.resolve():
        sys.exit("Output folder must differ from the image folder (originals are kept).")
    output_dir.mkdir(parents=True, exist_ok=True)

    written = skipped = 0
    for row in read_rows(csv_path):
        filename = (row["filename"] or "").strip()
        description = (row["description"] or "").strip()
        source = image_dir / filename

        if not filename:
            continue
        if not source.is_file():
            print(f"SKIP: {filename} not found")
            skipped += 1
            continue
        if source.suffix.lower() not in JPEG_EXTENSIONS:
            print(f"SKIP: {filename} is not a JPEG")
            skipped += 1
            continue
        if not description:
            print(f"SKIP: {filename} has no description")
            skipped += 1
            continue

        target = output_dir / filename
        try:
            exif = piexif.load(str(source))  # empty structure if the image has no EXIF
            exif["0th"][piexif.ImageIFD.ImageDescription] = description.encode("utf-8")
            shutil.copy2(source, target)
            piexif.insert(piexif.dump(exif), str(target))
        except Exception as error:
            target.unlink(missing_ok=True)
            print(f"ERROR: {filename}: {error}")
            skipped += 1
            continue

        print(f"WROTE: {filename}")
        written += 1

    print(f"\nDone: {written} written, {skipped} skipped -> {output_dir}")


if __name__ == "__main__":
    main()
