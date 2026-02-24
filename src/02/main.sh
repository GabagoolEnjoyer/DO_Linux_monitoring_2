#!/bin/bash
# bash ../02/main.sh abcde abcde.az 3Mb
. ./lib.sh

cat /dev/null > report.log

if [ $# -ne 3 ]; then
    echo "Usage $0 [english chars in dir names] [english chars in file name and ext] [filesize in Mb]"
    exit 1
fi

FOLDER_CHARS="$1"
FILE_CHARS="$2"
FILE_SIZE="$3"
CUR_DIR=`realpath .`
DATE_START="$(date '+%Y-%m-%d %H:%M:%S')"

validate_all_parameters
check_path_for_bin "$CUR_DIR"

generate_directories "$CUR_DIR" 100 "$FOLDER_CHARS"