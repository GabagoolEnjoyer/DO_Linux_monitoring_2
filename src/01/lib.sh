# VALIDATION FUNCS #####################
function is_unique_chars {
    local str="$1"
    if [[ $(echo "$str" | fold -w1 | sort | uniq -d | wc -l) -eq 0 ]]; then
        echo 0  # все символы уникальны
    else
        echo 1  # есть повторения
    fi
}

function is_english_chars {
    if [[ "$1" =~ ^[a-zA-Z]+$ ]]; then
        echo 0
    else
        echo 1
    fi
}

function is_num {
    if [[ "$1" =~ ^-?[0-9]+$ ]]; then
        echo 0
    else
        echo 1
    fi
}

function get_length_string {
    string="$1"
    length=${#string}
    echo $length
}

function check_for_dot {
    if [[ "$1" =~ \. ]]; then
        echo 0
    else
        echo 1
    fi
}

function is_empty_string {
    if [[ -n "$1" ]]; then
        echo 0
    else
        echo 1
    fi
}

function get_date {
    echo "$(date +"%d%m%y")"
}

function is_kb {
    string="$1"
    if [[ "${string: -2}" =~ "kb" ]]; then
        echo 0
    else
        echo 1
    fi
}

function validate_path {
    if [[ "${FOLDER_PATH: 0: 1}" != "/" ]]; then 
        echo "ERROR: $FOLDER_PATH is not an absolute path. Try again"
        exit 1
    fi

    if [ ! -d "$FOLDER_PATH" ]; then
        echo "ERROR: $FOLDER_PATH is not a correct path. Try again"
        exit 1
    fi
}

function validate_folder_depth {
    if [ $(is_num "$FOLDER_DEPTH") -ne 0 ]; then
        echo "ERROR: folder depth must be a number. Try again"
        exit 1
    fi

    if [ "$FOLDER_DEPTH" -le 0 ]; then
        echo "ERROR: folder depth must be greater than 0. Try again"
        exit 1
    fi
}

function validate_folder_chars {
    if [ "$(is_english_chars "$FOLDER_CHARS")" -ne 0 ]; then
        echo "ERROR: chars in the folder chars string must be english characters only. Try again"
        exit 1
    fi

    if [ "$(is_unique_chars "$FOLDER_CHARS")" -ne 0 ]; then
        echo "ERROR: chars in the folder chars string must be unique. Try again"
        exit 1
    fi

    if [ "$(get_length_string "$FOLDER_CHARS")" -gt 7 ]; then
        echo "ERROR: there must be no more than 7 chars in char string. Try again"
        exit 1
    fi
}

function validate_file_count {
    if [ $(is_num "$FILE_COUNT") -ne 0 ]; then
        echo "ERROR: file count must be a number. Try again"
        exit 1
    fi

    if [ "$FILE_COUNT" -le 0 ]; then
        echo "ERROR: there must be at least 1 file in a folder"
        exit 1
    fi
}

function validate_file_chars_format {
    if [ "$(check_for_dot "$FILE_CHARS")" -ne 0 ]; then
        echo "ERROR: incorrect format of a list of chars for filename. Try again"
        exit 1
    fi

    FILE_CHARS_NAME=$(echo "$FILE_CHARS" | cut -d'.' -f1)
    FILE_CHARS_EXT=$(echo "$FILE_CHARS" | cut -d'.' -f2)

    if [ "$(is_empty_string "$FILE_CHARS_NAME")" -ne 0 ]; then
        echo "ERROR: incorrect file name char list. Try again"
        exit 1
    fi

    if [ "$(is_empty_string "$FILE_CHARS_EXT")" -ne 0 ]; then
        echo "ERROR: incorrect file ext char list. Try again"
        exit 1
    fi
}

function validate_file_name_chars {
    if [ "$(is_english_chars "$FILE_CHARS_NAME")" -ne 0 ]; then
        echo "ERROR: chars in the file name chars string must be english characters only. Try again"
        exit 1
    fi

    if [ "$(is_unique_chars "$FILE_CHARS_NAME")" -ne 0 ]; then
        echo "ERROR: chars in the file name chars string must be unique. Try again"
        exit 1
    fi

    if [ "$(get_length_string "$FILE_CHARS_NAME")" -gt 7 ]; then
        echo "ERROR: there must be no more than 7 chars in file name char string. Try again"
        exit 1
    fi
}

function validate_file_ext_chars {
    if [ "$(is_english_chars "$FILE_CHARS_EXT")" -ne 0 ]; then
        echo "ERROR: chars in the file extension chars string must be english characters only. Try again"
        exit 1
    fi

    if [ "$(is_unique_chars "$FILE_CHARS_EXT")" -ne 0 ]; then
        echo "ERROR: chars in the file extension chars string must be unique. Try again"
        exit 1
    fi

    if [ "$(get_length_string "$FILE_CHARS_EXT")" -gt 3 ]; then
        echo "ERROR: there must be no more than 3 chars in file extension char string. Try again"
        exit 1
    fi
}

function validate_file_size {
    if [ "$(is_kb "$FILE_SIZE")" -ne 0 ]; then
        echo "ERROR: filesize is not in kb. Try again"
        exit 1
    fi

    FILE_SIZE_NUM="${FILE_SIZE: 0: -2}"

    if [[ "$FILE_SIZE_NUM" -le 0 || "$FILE_SIZE_NUM" -gt 100 ]]; then
        echo "ERROR: filesize must be between 1 and 100kb. Try again"
        exit 1
    fi
}

function validate_all_parameters {
    validate_path
    validate_folder_depth
    validate_folder_chars
    validate_file_count
    validate_file_chars_format
    validate_file_name_chars
    validate_file_ext_chars
    validate_file_size
}
# ################################################################

function validate_name_length {
    local name="$1"
    local type="$2"  # "file" or "directory"
    
    if [ ${#name} -gt 255 ]; then
        echo "ERROR: $type name '$name' exceeds 255 characters (${#name} > 255)"
        exit 1
    fi
}

# Check if / has >1gb memory
function check_memory() {
    # Get available space in kilobytes
    avail_kb=$(df -k / | tail -1 | awk '{print $4}')
    error="0"
    
    # Check if less than 1GB (1048576 KB)
    if [ "$avail_kb" -lt 1048576 ]; then
        error="1"
    fi
    
    echo "$error"
}

# helper function to check for memory
function check_memory_and_exit_if_full {
    if [ $(check_memory) -eq 1 ]; then
        echo "Memory is full"
        exit 1
    fi
}

# post results to report.log
function log_to_report {
    local entry="$1"
    echo "$entry" >> report.log
}

# Helper function for file creation
function create_single_file {
    local filename="${1}_$(date +"%d%m%y").${file_ext}"
    validate_name_length "$filename" "File"
    fallocate -l "$file_size" "$dir_path"/"$filename"

    local log_entry="PATH: $dir_path/$filename, DATE: $(date +"%d:%m:%y"), NAME: $filename, SIZE: $file_size"
    log_to_report "$log_entry"
}

# Helper function for directory creation
function create_single_directory {
    local dirname="${1}_$(date +"%d%m%y")"
    validate_name_length "$dirname" "Directory"
    mkdir -p "$base_path"/"$dirname"

    local log_entry="PATH: $base_path/$dirname, DATE: $(date +"%d:%m:%y"), NAME: $dirname, SIZE: -"
    log_to_report "$log_entry"

    echo "$base_path"/"$dirname"
}

function generate_files {
    local dir_path="$1"
    local string="$(echo "$2" | fold -w1 | sort | tr -d '\n')"
    local file_ext="$3"
    local file_count="$4"
    local file_size="$5"
    local counter=0
    local chars=()
    
    # Convert to character array
    for ((i=0; i<${#string}; i++)); do
        chars+=("${string:$i:1}")
    done

    # Check memory once at the start
    check_memory_and_exit_if_full

    # If initial string is already ≥4, create file
    if [ ${#string} -ge 4 ]; then
        create_single_file "$string"
        ((counter++))
    fi

    # Generate remaining names
    local char_index=0
    while [ $counter -lt $file_count ]; do
        check_memory_and_exit_if_full
        
        # Append next character
        string="${string}${chars[char_index]}"
        string="$(echo "$string" | fold -w1 | sort | tr -d '\n')"
        
        # Move to next character (cycle with modulo)
        char_index=$(( (char_index + 1) % ${#chars[@]} ))
        
        # Only create if length ≥4
        if [ ${#string} -ge 4 ]; then
            create_single_file "$string"
            ((counter++))
        fi
    done
}

function generate_directories {
    local base_path="$1"
    local folder_depth="$2"
    local folder_chars="$3"
    local counter=0
    local chars=()

    # Sort the folder_chars initially
    local sorted_chars="$(echo "$folder_chars" | fold -w1 | sort | tr -d '\n')"
    
    # Convert to character array
    for ((i=0; i<${#sorted_chars}; i++)); do
        chars+=("${sorted_chars:$i:1}")
    done

    # If initial string is already ≥4, create first folder
    if [ ${#sorted_chars} -ge 4 ]; then
        local dir_path=$(create_single_directory "$sorted_chars")
        generate_files "$dir_path" "$FILE_CHARS_NAME" "$FILE_CHARS_EXT" "$FILE_COUNT" "$FILE_SIZE"
        ((counter++))
    fi

    local char_index=0
    local current_string="$sorted_chars"  # Use separate variable for building
    
    # Generate remaining folders (all at the same base level)
    while [ $counter -lt $folder_depth ]; do
        # Append next character
        current_string="${current_string}${chars[char_index]}"
        current_string="$(echo "$current_string" | fold -w1 | sort | tr -d '\n')"
        
        # Move to next character (cycle with modulo)
        char_index=$(( (char_index + 1) % ${#chars[@]} ))
        
        # Only create if length ≥4
        if [ ${#current_string} -ge 4 ]; then
            local dir_path=$(create_single_directory "$current_string")
            generate_files "$dir_path" "$FILE_CHARS_NAME" "$FILE_CHARS_EXT" "$FILE_COUNT" "$FILE_SIZE"
            ((counter++))
        fi
    done
}