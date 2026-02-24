#!/bin/bash
. ./generate_data.sh

sudo rm -rf html

sudo docker-compose down 2>/dev/null
generate_data

# Меню выбора
echo "Выберите вариант анализа логов:"
echo "1. All entries sorted by response code"
echo "2. All unique IPs found in the entries"
echo "3. All requests with errors (response code — 4xx or 5xx)"
echo "4. All unique IPs found among the erroneous requests"
echo ""

read -p "Введите номер варианта (1-4): " choice

# Проверка валидности выбора
if ! [[ "$choice" =~ ^[1-4]$ ]]; then
    echo "Ошибка: необходимо ввести число от 1 до 4"
    exit 1
fi

# Создание директории с логами для каждого варианта
LOG_VAR="./4_$choice/access.log"

if [ ! -e "$LOG_VAR" ]; then
    echo "Файлы .log не найдены"
    exit 1
fi

mkdir -p html
# Мб промптить ввод пути к конкретному логу?
cat "$LOG_VAR" > ../06/access_log/access.log 2>/dev/null

sudo docker-compose up -d

sleep 3

if sudo docker ps | grep -q "webserver"; then
    echo "Сервер запущен"
    echo ""
    echo "На хосте открыть: http://localhost:8080/report.html"
else
    echo "Ошибка"
    sudo docker-compose logs
fi