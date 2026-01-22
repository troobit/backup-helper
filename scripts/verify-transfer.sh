#!/bin/bash
# Verify file transfer integrity between Windows share and local backup
# Usage: ./verify-transfer.sh [SOURCE] [DESTINATION]

SOURCE_DIR="${1:-$HOME/WindowsShare}"
DEST_DIR="${2:-$HOME/Documents/WindowsBackup}"

echo "=== File Transfer Verification ==="
echo ""
echo "Source: $SOURCE_DIR"
echo "Destination: $DEST_DIR"
echo ""

# Check directories exist
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory not found: $SOURCE_DIR"
    echo "Mount the Windows share first."
    exit 1
fi

if [ ! -d "$DEST_DIR" ]; then
    echo "Error: Destination directory not found: $DEST_DIR"
    exit 1
fi

# File count comparison
echo "Counting files..."
SOURCE_COUNT=$(find "$SOURCE_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')
DEST_COUNT=$(find "$DEST_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo "File Count:"
echo "  Source:      $SOURCE_COUNT files"
echo "  Destination: $DEST_COUNT files"

if [ "$SOURCE_COUNT" -eq "$DEST_COUNT" ]; then
    echo "  Status:      MATCH"
    FILE_STATUS="PASS"
else
    DIFF_COUNT=$((SOURCE_COUNT - DEST_COUNT))
    echo "  Status:      MISMATCH ($DIFF_COUNT files difference)"
    FILE_STATUS="FAIL"
fi

echo ""

# Size comparison
echo "Comparing sizes..."
SOURCE_SIZE=$(du -sk "$SOURCE_DIR" 2>/dev/null | cut -f1)
DEST_SIZE=$(du -sk "$DEST_DIR" 2>/dev/null | cut -f1)

# Convert to human readable
SOURCE_HR=$(du -sh "$SOURCE_DIR" 2>/dev/null | cut -f1)
DEST_HR=$(du -sh "$DEST_DIR" 2>/dev/null | cut -f1)

echo ""
echo "Total Size:"
echo "  Source:      $SOURCE_HR ($SOURCE_SIZE KB)"
echo "  Destination: $DEST_HR ($DEST_SIZE KB)"

# Allow 0.5% tolerance for filesystem differences
TOLERANCE=$((SOURCE_SIZE / 200))
SIZE_DIFF=$((SOURCE_SIZE - DEST_SIZE))
SIZE_DIFF_ABS=${SIZE_DIFF#-}

if [ "$SIZE_DIFF_ABS" -le "$TOLERANCE" ]; then
    echo "  Status:      MATCH (within 0.5% tolerance)"
    SIZE_STATUS="PASS"
else
    SIZE_DIFF_HR=$((SIZE_DIFF_ABS / 1024))
    echo "  Status:      MISMATCH (${SIZE_DIFF_HR} MB difference)"
    SIZE_STATUS="FAIL"
fi

echo ""

# Check for missing files (sample check for performance)
echo "Checking for missing files..."
MISSING_FILES=()
SAMPLE_COUNT=0
MAX_SAMPLES=100

while IFS= read -r file; do
    relative_path="${file#$SOURCE_DIR/}"
    dest_file="$DEST_DIR/$relative_path"
    if [ ! -f "$dest_file" ]; then
        MISSING_FILES+=("$relative_path")
    fi
    SAMPLE_COUNT=$((SAMPLE_COUNT + 1))
    if [ $SAMPLE_COUNT -ge $MAX_SAMPLES ] && [ ${#MISSING_FILES[@]} -eq 0 ]; then
        break
    fi
done < <(find "$SOURCE_DIR" -type f 2>/dev/null | head -1000)

echo ""
if [ ${#MISSING_FILES[@]} -eq 0 ]; then
    echo "Missing Files: None detected (checked $SAMPLE_COUNT files)"
    MISSING_STATUS="PASS"
else
    echo "Missing Files: ${#MISSING_FILES[@]} found"
    MISSING_STATUS="FAIL"
    for f in "${MISSING_FILES[@]:0:10}"; do
        echo "  - $f"
    done
    if [ ${#MISSING_FILES[@]} -gt 10 ]; then
        echo "  ... and $((${#MISSING_FILES[@]} - 10)) more"
    fi
fi

echo ""
echo "================================"
echo "         SUMMARY"
echo "================================"
echo "File Count:    $FILE_STATUS"
echo "Total Size:    $SIZE_STATUS"
echo "Missing Files: $MISSING_STATUS"
echo ""

if [ "$FILE_STATUS" = "PASS" ] && [ "$SIZE_STATUS" = "PASS" ] && [ "$MISSING_STATUS" = "PASS" ]; then
    echo "RESULT: Transfer verified successfully!"
    exit 0
else
    echo "RESULT: Transfer may be incomplete - review details above"
    exit 1
fi
