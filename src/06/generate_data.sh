generate_data() {
    local directory="../04"
    local log_files=("$directory"/*.log)

    # Проверка наличия файлов
    if [ ! -e "${log_files[0]}" ]; then
        echo "Файлы .log не найдены в $directory"
        exit 1
    fi

    cat ../04/*.log > ../06/access_log/access.log 2>/dev/null
    local log_file_path="../06/access_log/access.log"

    if [ ! -r "$log_file_path" ]; then
        echo "ERROR: $1 does not exist or is not readable. Try again"
        exit 1
    fi

    awk '{ print }' "$log_file_path" | sort -k 9 > ./4_1/access.log
    awk '{ print }' "$log_file_path" | uniq > ./4_2/access.log
    awk '$9 ~ /^(400|401|403|404|500|501|502|503)$/ { print }' "$log_file_path" > ./4_3/access.log
    awk '$9 ~ /^(400|401|403|404|500|501|502|503)$/ { print }' "$log_file_path" | sort | uniq > ./4_4/access.log
}
