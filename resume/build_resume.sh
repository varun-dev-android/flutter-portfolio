#!/bin/bash
# Renders resume/resume.html to the PDF the site serves from its Download
# Resume button. Chrome's print-to-PDF keeps the text selectable, which is
# what applicant tracking systems parse — an exported image would not be.
set -e
cd "$(dirname "$0")/.."
OUT="assets/resume/Arun_Suman_Flutter_Developer_CV.pdf"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

"$CHROME" --headless=new --no-sandbox --disable-gpu \
  --no-pdf-header-footer \
  --print-to-pdf="$PWD/$OUT" \
  "file://$PWD/resume/resume.html" >/dev/null 2>&1

echo "Wrote $OUT ($(du -h "$OUT" | cut -f1))"
