#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title OCR Clipboard
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 📝
# @raycast.packageName Clipboard Tools
# @raycast.authorURL https://github.com/0juano
# @raycast.description Extract text from clipboard image via OCR

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PNGPASTE=$(command -v pngpaste) || { echo "pngpaste not installed (brew install pngpaste)"; exit 1; }
TESSERACT=$(command -v tesseract) || { echo "tesseract not installed (brew install tesseract)"; exit 1; }

WORKDIR=$(mktemp -d "${TMPDIR:-/private/tmp}/clipboard-ocr-XXXXXX")
TMPFILE="$WORKDIR/image.png"
trap 'rm -rf "$WORKDIR"' EXIT

# Get image from clipboard
if ! "$PNGPASTE" "$TMPFILE" 2>/dev/null; then
    echo "No image on clipboard"
    exit 1
fi

# Run OCR
TEXT=$("$TESSERACT" "$TMPFILE" stdout 2>/dev/null)

if [ -z "$TEXT" ]; then
    echo "No text found in image"
    exit 1
fi

# Put text on clipboard
echo -n "$TEXT" | pbcopy

CHARS=${#TEXT}
echo "Extracted $CHARS chars to clipboard"
