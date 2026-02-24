#!/bin/bash

if [ "$#" -ne 1 ]; 
then
    echo "Usage: $0 [number from 1 to 4]"
    exit 1
fi

read -p "Enter the log file path: " log_file_path

if [ ! -r "$log_file_path" ]; then
    echo "ERROR: $1 does not exist or is not readable. Try again"
    exit 1
fi

case "$1" in
    1)
        awk '{ print }' "$log_file_path" | sort -k 9
        ;;
    2)
        awk '{ print $1 }' "$log_file_path" | uniq
        ;;
    3)
        awk '$9 ~ /^(400|401|403|404|500|501|502|503)$/ {
            print $6 " " $7 " " $8 " " $9
        }' "$log_file_path"
        ;;
    4)
        awk '$9 ~ /^(400|401|403|404|500|501|502|503)$/ {
            print $1
        }' "$log_file_path" | sort | uniq
        ;;
    *)
        echo "ERROR: Unknown argument"
        ;;
esac