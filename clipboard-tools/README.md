# Clipboard Tools

Raycast script commands to optimize clipboard images before pasting into LLMs like Claude Code. Save 64-96% on tokens.

## Scripts

### OCR Clipboard (📝)

Extracts text from a screenshot on your clipboard using OCR. Replaces the image with plain text.

Use for: code screenshots, terminal output, docs.

```bash
# What it does
pngpaste image.png          # grab clipboard image
tesseract image.png stdout   # OCR it
echo -n "$TEXT" | pbcopy     # replace clipboard with text
```

### Image Shrinker Clipboard (🗜️)

Resizes clipboard images to max 1568px (Claude's sweet spot) and compresses to JPEG 85%.

Use for: UI mockups, diagrams, photos.

```bash
# What it does
sips -z "$H" "$W" image.png                          # resize to max 1568px
sips -s format jpeg -s formatOptions 85 image.png     # compress to JPEG
osascript -e 'set the clipboard to (read ... as JPEG picture)'  # back to clipboard
```

## Token Savings

| Scenario | Raw tokens | Optimized | Savings |
|---|---|---|---|
| Code screenshot | 6,912 | ~300 (OCR) | 96% |
| UI mockup | 6,912 | ~2,045 (resize) | 70% |
| Photo | 6,912 | ~2,456 (resize) | 64% |

## Install

```bash
brew install pngpaste tesseract
```

Copy the scripts to your Raycast scripts directory, or add this folder in Raycast > Extensions > Script Commands.

## Dependencies

| Tool | Install | Used by |
|---|---|---|
| pngpaste | `brew install pngpaste` | Both |
| tesseract | `brew install tesseract` | OCR Clipboard |
| sips | Built-in (macOS) | Image Shrinker |
