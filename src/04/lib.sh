#!/bin/bash

function get_random_ip {
    ip_oct_1="$(shuf -i 1-255 -n 1)"
    ip_oct_2="$(shuf -i 0-255 -n 1)"
    ip_oct_3="$(shuf -i 0-255 -n 1)"
    ip_oct_4="$(shuf -i 0-254 -n 1)"
    ip_full="$ip_oct_1.$ip_oct_2.$ip_oct_3.$ip_oct_4"

    echo "$ip_full"
}

# Массивы с User-Agent для каждой категории

# Mozilla/Firefox
mozilla_agents=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:109.0) Gecko/20100101 Firefox/112.0"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:109.0) Gecko/20100101 Firefox/112.0"
    "Mozilla/5.0 (X11; Linux x86_64; rv:109.0) Gecko/20100101 Firefox/112.0"
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:102.0) Gecko/20100101 Firefox/102.0"
)

# Google Chrome/Chromium
chrome_agents=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36"
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36"
    "Mozilla/5.0 (iPhone; CPU iPhone OS 16_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/112.0.5615.46 Mobile/15E148 Safari/604.1"
)

# Opera
opera_agents=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36 OPR/97.0.4719.17"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36 OPR/97.0.4719.17"
    "Opera/9.80 (Windows NT 6.1; WOW64) Presto/2.12.388 Version/12.18"
)

# Safari
safari_agents=(
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.4 Safari/605.1.15"
    "Mozilla/5.0 (iPhone; CPU iPhone OS 16_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.4 Mobile/15E148 Safari/604.1"
    "Mozilla/5.0 (iPad; CPU OS 16_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.4 Mobile/15E148 Safari/604.1"
)

# Internet Explorer
ie_agents=(
    "Mozilla/5.0 (Windows NT 10.0; WOW64; Trident/7.0; rv:11.0) like Gecko"
    "Mozilla/5.0 (Windows NT 6.1; WOW64; Trident/7.0; AS; rv:11.0) like Gecko"
    "Mozilla/5.0 (compatible; MSIE 10.0; Windows NT 6.1; Trident/6.0)"
)

# Microsoft Edge
edge_agents=(
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36 Edg/112.0.1722.34"
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/112.0.0.0 Safari/537.36 Edg/112.0.1722.34"
)

# Crawlers and bots
crawler_agents=(
    "Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)"
    "Mozilla/5.0 (compatible; Bingbot/2.0; +http://www.bing.com/bingbot.htm)"
    "Mozilla/5.0 (compatible; YandexBot/3.0; +http://yandex.com/bots)"
    "facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)"
)

# Library and net tools
tool_agents=(
    "curl/7.88.1"
    "Wget/1.21.3"
    "python-requests/2.28.2"
    "Go-http-client/1.1"
    "Java/11.0.2"
)

all_agents=(
    "${mozilla_agents[@]}"
    "${chrome_agents[@]}"
    "${opera_agents[@]}"
    "${safari_agents[@]}"
    "${ie_agents[@]}"
    "${edge_agents[@]}"
    "${crawler_agents[@]}"
    "${tool_agents[@]}"
)

methods_arr=(
    "GET"
    "POST"
    "PUT"
    "PATCH"
    "DELETE"
)

urls_arr=(
    "/"
    "/index.html"
    "/home"
    "/about"
    "/contact"
    "/products"
    "/services"
    "/api/data"
    "/users/profile"
    "/admin/dashboard"
    "/login"
    "/register"
    "/cart"
    "/checkout"
    "/blog"
    "/news"
    "/images/logo.png"
    "/static/css/style.css"
    "/static/js/app.js"
    "/favicon.ico"
)

code_arr=(
    200   # OK - успешный запрос
    201   # Created - ресурс создан (после POST/PUT)
    400   # Bad Request - неправильный запрос (синтаксическая ошибка)
    401   # Unauthorized - требуется аутентификация
    403   # Forbidden - доступ запрещен (нет прав)
    404   # Not Found - ресурс не найден
    500   # Internal Server Error - внутренняя ошибка сервера
    501   # Not Implemented - метод не реализован
    502   # Bad Gateway - ошибка шлюза (прокси-сервер получил неверный ответ)
    503   # Service Unavailable - сервис временно недоступен
)
referrers_arr=(
    "-"
    "http://google.com"
    "http://yandex.ru"
    "http://example.com"
    "https://facebook.com"
    "https://twitter.com"
    "https://vk.com"
    "https://linkedin.com"
    "http://localhost"
    "https://github.com"
)

get_random_ua() {
    echo "${all_agents[$RANDOM % ${#all_agents[@]}]}"
}

get_log_timestamp() {
    local base_time="$1"
    local day_num="$2"
    local added_minutes="$3"
    local log_timestamp
    
    log_timestamp="$(date -d "$base_time + $day_num day + $added_minutes minute" +"%d/%b/%Y:%T %z")"
    
    echo "$log_timestamp"
}

get_random_method() {
    echo "${methods_arr[$RANDOM % ${#methods_arr[@]}]}"
}

get_random_url() {
    echo "${urls_arr[$RANDOM % ${#urls_arr[@]}]}"
}

get_random_code() {
    echo "${code_arr[$RANDOM % ${#code_arr[@]}]}"
}

get_random_response_size() {
    echo "$(shuf -i 100-900 -n 1)"
}

get_random_referrer() {
    echo "${referrers_arr[$RANDOM % ${#referrers_arr[@]}]}"
}