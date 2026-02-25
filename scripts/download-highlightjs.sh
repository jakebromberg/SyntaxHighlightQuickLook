#!/bin/bash
set -euo pipefail

VERSION="11.11.1"
CDNJS_BASE="https://cdnjs.cloudflare.com/ajax/libs/highlight.js/${VERSION}"
DEST_DIR="$(cd "$(dirname "$0")/.." && pwd)/SyntaxHighlightPreview/Resources"

echo "Downloading highlight.js v${VERSION}..."

mkdir -p "$DEST_DIR"

# Download the common bundle (includes ~35 languages)
echo "  Fetching highlight.min.js..."
curl -fsSL "${CDNJS_BASE}/highlight.min.js" -o "$DEST_DIR/highlight.min.js"

# Download atom-one-dark theme
echo "  Fetching atom-one-dark.min.css..."
curl -fsSL "${CDNJS_BASE}/styles/atom-one-dark.min.css" -o "$DEST_DIR/atom-one-dark.min.css"

# Download atom-one-light theme
echo "  Fetching atom-one-light.min.css..."
curl -fsSL "${CDNJS_BASE}/styles/atom-one-light.min.css" -o "$DEST_DIR/atom-one-light.min.css"

# Validate downloads are actual JS/CSS, not HTML error pages
for file in "$DEST_DIR/highlight.min.js" "$DEST_DIR/atom-one-dark.min.css" "$DEST_DIR/atom-one-light.min.css"; do
    if [ ! -s "$file" ]; then
        echo "Error: $file is empty" >&2
        exit 1
    fi
    if head -c 100 "$file" | grep -qi '<!doctype\|<html'; then
        echo "Error: $file appears to be an HTML error page, not a valid resource" >&2
        exit 1
    fi
done

JS_SIZE=$(wc -c < "$DEST_DIR/highlight.min.js" | tr -d ' ')
DARK_CSS_SIZE=$(wc -c < "$DEST_DIR/atom-one-dark.min.css" | tr -d ' ')
LIGHT_CSS_SIZE=$(wc -c < "$DEST_DIR/atom-one-light.min.css" | tr -d ' ')
echo "Done. highlight.min.js: ${JS_SIZE} bytes, atom-one-dark.min.css: ${DARK_CSS_SIZE} bytes, atom-one-light.min.css: ${LIGHT_CSS_SIZE} bytes"
