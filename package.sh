#!/bin/bash

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="$(basename "$PROJECT_DIR")"
PARENT_DIR="$(dirname "$PROJECT_DIR")"

ZIP_NAME="${PROJECT_NAME}_complete.zip"

echo "[+] Creating complete project ZIP..."

cd "$PARENT_DIR" || exit 1

zip -r "$ZIP_NAME" "$PROJECT_NAME" \
    -x "$PROJECT_NAME/$ZIP_NAME"

if [ $? -eq 0 ]; then
    echo "[+] ZIP created successfully!"
    echo "[+] Location: $PARENT_DIR/$ZIP_NAME"
else
    echo "[!] ZIP creation failed."
    exit 1
fi