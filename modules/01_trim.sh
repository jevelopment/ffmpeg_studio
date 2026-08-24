#!/bin/bash
# TITLE: Trim Video Clip

INPUT_FILE="$1"
OUTPUT_FILE="$2"
WORKING_DIR="$3"

echo ""
echo "=== TRIMMING VIDEO ==="
echo "Target: $INPUT_FILE"

read -rp "Enter START time (HH:MM:SS or SS, e.g. 00:01:23): " start_time
read -rp "Enter END time   (HH:MM:SS or SS, e.g. 00:01:30): " end_time

if [[ -z "$start_time" || -z "$end_time" ]]; then
    echo "Error: Both start and end times are required."
    exit 1
fi

echo ""
echo "Executing FFmpeg stream copy..."

# Stream copy (-c copy) avoids re-encoding for fast, lossless cuts
ffmpeg -ss "$start_time" -to "$end_time" -i "$INPUT_FILE" -c copy "$OUTPUT_FILE" -y

if [[ $? -eq 0 ]]; then
    echo ""
    echo "SUCCESS: Saved clip to $OUTPUT_FILE"
else
    echo ""
    echo "ERROR: FFmpeg trimming failed."
    exit 1
fi
