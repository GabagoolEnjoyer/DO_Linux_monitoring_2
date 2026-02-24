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

function get_length_string {
    string="$1"
    length=${#string}
    echo $length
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
    if [ "$(is_mb "$FILE_SIZE")" -ne 0 ]; then
        echo "ERROR: filesize is not in Mb. Try again"
        exit 1
    fi

    FILE_SIZE_NUM="${FILE_SIZE: 0: -2}"

    if [[ "$FILE_SIZE_NUM" -le 0 || "$FILE_SIZE_NUM" -gt 100 ]]; then
        echo "ERROR: filesize must be between 1 and 100Mb. Try again"
        exit 1
    fi
}

function is_mb {
    string="$1"
    if [[ "${string: -2}" =~ "Mb" ]]; then
        echo 0
    else
        echo 1
    fi
}

function validate_all_parameters {
    validate_folder_chars
    validate_file_chars_format
    validate_file_name_chars
    validate_file_ext_chars
    validate_file_size
}

check_path_for_bin() {
    local path="$1"
    
    # Проверяем на наличие bin или sbin в пути
    if [[ "$path" =~ /bin/|/sbin/|^/bin$|^/sbin$ ]]; then
        echo "Обнаружен запрещенный путь: $path"
        echo "Путь содержит bin или sbin"
        exit 1
    fi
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
    local avail_kb
    
    # Самый надежный способ - используем --output
    avail_kb=$(df -k --output=avail / 2>/dev/null | tail -1 | tr -d '[:space:]')
    
    # Проверяем, что получили число
    if [[ -z "$avail_kb" ]] || ! [[ "$avail_kb" =~ ^[0-9]+$ ]]; then
        # Альтернативный метод
        avail_kb=$(df -k / 2>/dev/null | awk 'NR==2 {for(i=1;i<=NF;i++) if($i ~ /^[0-9]+$/) {print $i; exit}}')
    fi
    
    # Если всё еще не число, возвращаем 0 (предполагаем, что памяти достаточно)
    if [[ -z "$avail_kb" ]] || ! [[ "$avail_kb" =~ ^[0-9]+$ ]]; then
        echo "0"
        return 1
    fi
    
    # Check if less than 1GB (1048576 KB)
    if [ "$avail_kb" -lt 1048576 ]; then
        echo "1"
    else
        echo "0"
    fi
}

function check_memory_and_exit_if_full {
    local memory_result
    
    memory_result=$(check_memory 2>/dev/null || echo "0")
    
    # Сравниваем строку, а не число
    if [[ "$memory_result" == "1" ]]; then
        echo "Less than 1 Gb of memory has left. Success!"

        DATE_END=$(date '+%Y-%m-%d %H:%M:%S')
        TIME_BETWEEN=$(get_time_interval "$DATE_START" "$DATE_END")

        echo "DATE_START: $DATE_START DATE_END: $DATE_END SCRIPT_DURATION: $TIME_BETWEEN"
        echo "DATE_START: $DATE_START DATE_END: $DATE_END SCRIPT_DURATION: $TIME_BETWEEN" >> report.log
        exit 0
    fi
}

# Для отладки добавьте эту функцию
function debug_check_memory {
    echo "Testing check_memory function:"
    echo "Output: '$(check_memory)'"
    
    # Проверяем вывод df
    echo -e "\ndf -k / output:"
    df -k /
    echo -e "\ndf -k --output=avail / output:"
    df -k --output=avail /
    echo -e "\nFourth field from df -k /:"
    df -k / | tail -1 | awk '{print "Field 4:", $4}'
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

    local log_entry="PATH: $dir_path/$filename DATE: $(date '+%Y-%m-%d %H:%M:%S') NAME: $filename, SIZE: $file_size"
    log_to_report "$log_entry"
}

# Helper function for directory creation
function create_single_directory {
    local dirname="${1}_$(date +"%d%m%y")"
    validate_name_length "$dirname" "Directory"
    mkdir -p "$base_path"/"$dirname"

    local log_entry="PATH: $base_path/$dirname DATE: $(date +"%d:%m:%y") NAME: $dirname, SIZE: -"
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

    # If initial string is already ≥5, create file
    if [ ${#string} -ge 5 ]; then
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
        if [ ${#string} -ge 5 ]; then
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
    if [ ${#sorted_chars} -ge 5 ]; then
        local dir_path=$(create_single_directory "$sorted_chars")
        random_num=$(( RANDOM % 240 + 1 ))
        generate_files "$dir_path" "$FILE_CHARS_NAME" "$FILE_CHARS_EXT" "$random_num" "$FILE_SIZE"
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
        if [ ${#current_string} -ge 5 ]; then
            local dir_path=$(create_single_directory "$current_string")
            random_num=$(( RANDOM % 240 + 1 ))
            generate_files "$dir_path" "$FILE_CHARS_NAME" "$FILE_CHARS_EXT" "$random_num" "$FILE_SIZE"
            ((counter++))
        fi
    done

    echo "Generated 100 directories without overflowing the system!"
}

get_time_interval() {
    local date1="$1"
    local date2="$2"
    
    # Проверяем количество аргументов
    if [[ $# -ne 2 ]]; then
        echo "Использование: get_time_interval 'дата1' 'дата2'"
        echo "Форматы даты: 'YYYY-MM-DD HH:MM:SS', 'YYYY-MM-DD', 'now', 'yesterday' и др."
        return 1
    fi
    
    # Преобразуем даты в секунды
    local sec1 sec2
    sec1=$(date -d "$date1" +%s 2>/dev/null)
    sec2=$(date -d "$date2" +%s 2>/dev/null)
    
    # Проверяем валидность дат
    if [[ -z "$sec1" ]]; then
        echo "Ошибка: некорректный формат первой даты: '$date1'" >&2
        return 1
    fi
    
    if [[ -z "$sec2" ]]; then
        echo "Ошибка: некорректный формат второй даты: '$date2'" >&2
        return 1
    fi
    
    # Вычисляем разницу в секундах
    local diff_seconds=$((sec2 - sec1))
    
    # Берем абсолютное значение
    if (( diff_seconds < 0 )); then
        diff_seconds=$(( -diff_seconds ))
    fi
    
    # Вычисляем часы, минуты, секунды
    local hours=$(( diff_seconds / 3600 ))
    local minutes=$(( (diff_seconds % 3600) / 60 ))
    local seconds=$(( diff_seconds % 60 ))
    
    # Форматируем вывод как HH:MM:SS
    printf "%02d:%02d:%02d\n" "$hours" "$minutes" "$seconds"
}