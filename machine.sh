#!/bin/bash

# Load Configuration
CONFIG_FILE="./config.cfg"
if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
else
    echo "Error: config.cfg not found!"
    exit 1
fi

MODULES_DIR="./modules"

# Ensure workspace directories exist
mkdir -p "$INPUT_DIR" "$OUTPUT_DIR" "$WORKING_DIR"

# Helper function to list and pick a file from a directory
pick_file() {
    local target_dir="$1"
    echo "" >&2
    echo "--- File Selection ($target_dir) ---" >&2
    
    if [[ ! -d "$target_dir" ]]; then
        echo "Directory $target_dir does not exist." >&2
        return 1
    fi

    local files=()
    local i=1

    for f in "$target_dir"/*; do
        [[ -f "$f" ]] || continue
        files+=("$f")
        echo "$i) $(basename "$f")" >&2
        ((i++))
    done

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "No files found in $target_dir" >&2
        read -rp "Enter full path to file manually: " selected_file < /dev/tty
        echo "$selected_file"
        return 0
    fi

    echo "C) Enter custom file path" >&2
    read -rp "Select a file number: " choice < /dev/tty

    if [[ "$choice" =~ ^[cC]$ ]]; then
        read -rp "Enter full path to file: " selected_file < /dev/tty
        echo "$selected_file"
    elif [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#files[@]}" ]; then
        echo "${files[$((choice-1))]}"
    else
        return 1
    fi
}

# Main Application Loop
while true; do
    echo ""
    echo "=========================================="
    echo "             FFMPEG MACHINE               "
    echo "=========================================="

    scripts=()
    titles=()
    idx=1

    for script in "$MODULES_DIR"/*.sh; do
        [[ -e "$script" ]] || continue
        
        title=$(grep -m 1 "^# TITLE:" "$script" | cut -d':' -f2- | xargs)
        if [[ -z "$title" ]]; then
            title=$(basename "$script")
        fi

        scripts+=("$script")
        titles+=("$title")
        echo "$idx) $title"
        ((idx++))
    done

    if [[ ${#scripts[@]} -eq 0 ]]; then
        echo "(No modules found in $MODULES_DIR)"
    fi

    echo "Q) Quit"
    echo "------------------------------------------"
    read -rp "Select an option: " choice

    if [[ "$choice" =~ ^[qQ]$ ]]; then
        echo "Exiting FFMPEG Machine..."
        exit 0
    fi

    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#scripts[@]}" ]; then
        selected_module="${scripts[$((choice-1))]}"
        module_title="${titles[$((choice-1))]}"

        echo ""
        echo "Selected Task: $module_title"

        input_file=$(pick_file "$INPUT_DIR")
        if [[ -z "$input_file" || ! -f "$input_file" ]]; then
            echo "Error: Invalid input file selected."
            continue
        fi

        filename=$(basename -- "$input_file")
        ext="${filename##*.}"
        base_name="${filename%.*}"

        echo ""
        echo "--- Output Naming ---"
        case $NAMING_MODE in
            1)
                read -rp "Enter output filename (without extension): " out_name
                output_file="${OUTPUT_DIR}/${out_name}.${ext}"
                ;;
            2)
                output_file="${OUTPUT_DIR}/${base_name}_processed.${ext}"
                ;;
            3)
                timestamp=$(date +%Y%m%d_%H%M%S)
                output_file="${OUTPUT_DIR}/${base_name}_${timestamp}.${ext}"
                ;;
        esac

        echo "Input File : $input_file"
        echo "Output File: $output_file"
        echo "------------------------------------------"

        bash "$selected_module" "$input_file" "$output_file" "$WORKING_DIR"
    else
        echo "Invalid choice. Please try again."
    fi
done
