#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Image Shrinker Clipboard
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🗜️
# @raycast.packageName Clipboard Tools
# @raycast.authorURL https://github.com/0juano
# @raycast.description Resize clipboard image to max 1568px and compress as JPEG

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PNGPASTE=$(command -v pngpaste) || { echo "pngpaste not installed (brew install pngpaste)"; exit 1; }

WORKDIR=$(mktemp -d "${TMPDIR:-/private/tmp}/clipboard-shrink-XXXXXX")
TMPFILE="$WORKDIR/image.png"
trap 'rm -rf "$WORKDIR"' EXIT

# Get image from clipboard
if ! "$PNGPASTE" "$TMPFILE" 2>/dev/null; then
    echo "No image on clipboard"
    exit 1
fi

# Get current dimensions
ORIG_W=$(sips -g pixelWidth "$TMPFILE" | tail -1 | awk '{print $2}')
ORIG_H=$(sips -g pixelHeight "$TMPFILE" | tail -1 | awk '{print $2}')
MAX_DIM=1568

# Validate dimensions
if ! [[ "$ORIG_W" =~ ^[0-9]+$ && "$ORIG_H" =~ ^[0-9]+$ && "$ORIG_W" -gt 0 && "$ORIG_H" -gt 0 ]]; then
    echo "Failed to read image dimensions"
    exit 1
fi

# Calculate new dimensions
if [ "$ORIG_W" -gt "$MAX_DIM" ] || [ "$ORIG_H" -gt "$MAX_DIM" ]; then
    if [ "$ORIG_W" -gt "$ORIG_H" ]; then
        NEW_W=$MAX_DIM
        NEW_H=$(( ORIG_H * MAX_DIM / ORIG_W ))
    else
        NEW_H=$MAX_DIM
        NEW_W=$(( ORIG_W * MAX_DIM / ORIG_H ))
    fi
    sips -z "$NEW_H" "$NEW_W" "$TMPFILE" >/dev/null 2>&1
else
    NEW_W=$ORIG_W
    NEW_H=$ORIG_H
fi

# Convert to JPEG for compression
JPGFILE="$WORKDIR/image.jpg"
sips -s format jpeg -s formatOptions 85 "$TMPFILE" --out "$JPGFILE" >/dev/null 2>&1

if [ ! -f "$JPGFILE" ]; then
    echo "Failed to compress image"
    exit 1
fi

# Copy back to clipboard via AppleScript
osascript -e "set the clipboard to (read (POSIX file \"$JPGFILE\") as JPEG picture)"

NEW_SIZE=$(stat -f%z "$JPGFILE" 2>/dev/null || echo "?")
echo "${ORIG_W}x${ORIG_H} → ${NEW_W}x${NEW_H} (${NEW_SIZE}B)"
