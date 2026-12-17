#!/bin/bash

SOURCE_ROM="rom/ff3us-1.0-nh.smc"
SOURCE_ASM="src/main.asm"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT="output/rom-${TIMESTAMP}.smc"

if [ ! -f "$SOURCE_ROM" ]; then
    echo "Error: Source ROM '$SOURCE_ROM' not found."
    exit 1
fi

if [ ! -f "$SOURCE_ASM" ]; then
    echo "Error: Source ASM file '$SOURCE_ASM' not found."
    exit 1
fi

cp "$SOURCE_ROM" "$OUTPUT"

if tools/bass/bass -m "$OUTPUT" "$SOURCE_ASM"; then
    echo "Assembly successful."

    if python3 tools/checksum.py "$OUTPUT"; then
        echo "Build successful: $OUTPUT"
    else
        echo "Checksum calculation failed."
        exit 1
    fi
else
    echo "Build failed."
    exit 1
fi