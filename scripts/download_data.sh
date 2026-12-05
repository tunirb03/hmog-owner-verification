#!/usr/bin/env bash
# Gets the H-MOG data set and unpacks it into ./public_dataset, the layout the notebooks expect:
#   public_dataset/<person>/<person>/<person>_session_<n>/{Activity,Accelerometer,Gyroscope,...}.csv
#
# The data set is NOT included in this repository: its Terms of Use forbid redistribution.
# Official source (accept the Terms of Use there first): https://hmog-dataset.github.io/hmog
#   File: hmog_dataset.zip, MD5 4fd46756abec13815f426c66a58e626f
#
# Usage:
#   bash scripts/download_data.sh                 # team copy in our Google Cloud bucket (needs access)
#   bash scripts/download_data.sh hmog_dataset.zip # a zip you downloaded yourself from the official page
set -euo pipefail

ZIP="${1:-}"
if [ -z "$ZIP" ]; then
  ZIP=hmog_dataset.zip
  gsutil cp gs://hmog_dataset/hmog_dataset.zip "$ZIP"
fi

# Check the file is the official one before unpacking
if command -v md5sum >/dev/null; then
  echo "4fd46756abec13815f426c66a58e626f  $ZIP" | md5sum -c - || echo "warning: MD5 differs from the official file"
fi

unzip -q -o "$ZIP"                                   # creates public_dataset/ with one zip per person
cd public_dataset
for f in *.zip; do unzip -q -o "$f" -d "${f%.zip}"; done
echo "sessions found: $(ls -d */*/*_session_* | wc -l)   (expected 2398)"
