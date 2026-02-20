#!/usr/bin/env bash
set -euo pipefail

# Oncology Diagnostics Report — Deploy to GitHub Pages
# Usage: ./deploy.sh

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUTPUT_DIR="$PROJECT_DIR/data/output"
DOCS_DIR="$PROJECT_DIR/docs"

echo "=== Step 1: Re-run analysis pipeline ==="
cd "$PROJECT_DIR"
python3 main.py "Oncology Diagnostics" --years 5

echo ""
echo "=== Step 2: Inject research narratives ==="
python3 inject_research.py

echo ""
echo "=== Step 3: Copy output to docs/ ==="
rm -rf "$DOCS_DIR"
mkdir -p "$DOCS_DIR"
cp "$OUTPUT_DIR/report.html" "$DOCS_DIR/index.html"
for chart in "$OUTPUT_DIR"/*.html; do
    name="$(basename "$chart")"
    [ "$name" = "report.html" ] && continue
    cp "$chart" "$DOCS_DIR/$name"
done
echo "  Copied files to docs/:"
ls -lh "$DOCS_DIR"

echo ""
echo "=== Step 4: Commit and push ==="
cd "$PROJECT_DIR"
git add docs/
git commit -m "Update report $(date +%Y-%m-%d)"
git push

echo ""
echo "=== Done! ==="
echo "Site will be live at your GitHub Pages URL shortly."
