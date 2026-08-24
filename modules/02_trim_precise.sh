#!/bin/bash
# TITLE: Trim Video Clip (Frame-Exact Re-encode)

INPUT_FILE="$1"
OUTPUT_RAW="$2"
WORKING_DIR="$3"

# Force output extension to .mp4 for editing compatibility
OUTPUT_FILE="${OUTPUT_RAW%.*}.mp4"

echo ""
echo "=== FRAME-EXACT TRIMMING VIDEO ==="
echo "Target: $INPUT_FILE"
echo "Output: $OUTPUT_FILE"

read -rp "Enter START time (HH:MM:SS or SS, e.g. 00:01:23.500): " start_time
read -rp "Enter END time   (HH:MM:SS or SS, e.g. 00:01:30.250): " end_time

if [[ -z "$start_time" || -z "$end_time" ]]; then
    echo "Error: Both start and end times are required."
    exit 1
fi

echo ""
echo "Executing FFmpeg precise re-encode..."

# Fast-seek to start, trim to end, and re-encode to MP4 (H.264/AAC)
ffmpeg -ss "$start_time" -to "$end_time" -i "$INPUT_FILE" \
    -c:v libx264 -crf 18 -preset fast \
    -c:a aac -b:a 192k \
    "$OUTPUT_FILE" -y

if [[ $? -eq 0 ]]; then
    echo ""
    echo "SUCCESS: Saved frame-exact clip to $OUTPUT_FILE"
else
    echo ""
    echo "ERROR: Precise trimming failed."
    exit 1
fi
