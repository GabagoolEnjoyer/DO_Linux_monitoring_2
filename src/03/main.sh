#!/bin/bash

. lib.sh

if [ "$#" -ne 1 ]; then
    echo "Usage $0 [number from 1 to 3]"
    exit 1
fi

if [[ "$1" -le 0 ]] || [[ "$1" -gt 3 ]]; then
    echo "ERROR: First parameter should be a number between 1 and 3"
    exit 1
fi

case "$1" in
    1)
        read -p "Enter the log file path: " log_file_path
        case_log_file "$log_file_path"
        ;;
    2)
        read -p "Enter directory path of your files: " log_directory
        echo "Enter start time and end time using following example: 2026-01-03 04:50"
        read -p "Enter start time: " start_time
        read -p "Enter end time: " end_time
        case_timestamp "$log_directory" "$start_time" "$end_time"
        ;;
    3)
        read -p "Enter directory path of your files: " log_directory
        case_mask "$log_directory"
        ;;
    *)
        echo "Error: Unknown argument"
        ;;
esac