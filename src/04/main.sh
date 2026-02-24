#!/bin/bash
. ./lib.sh

cat /dev/null > day_1.log
cat /dev/null > day_2.log
cat /dev/null > day_3.log
cat /dev/null > day_4.log
cat /dev/null > day_5.log


base_time="01/01/2026"

for day_num in {1..5}; do
    iter_count=$(shuf -i 100-1000 -n 1)

    for ((i=1; i <= $iter_count; i++)); do
        ip_full="$(get_random_ip)"

        user_agent="$(get_random_ua)"
        user_agent_escaped="${user_agent//\"/\\\"}"

        log_timestamp="$(get_log_timestamp "$base_time" "$day_num" "$i")"

        method="$(get_random_method)"
        url="$(get_random_url)"

        status="$(get_random_code)"
        response_size="$(get_random_response_size)"
        referrer="$(get_random_referrer)"

        echo "$ip_full - - [$log_timestamp] \"$method $url HTTP/1.1\" $status $response_size \"$referrer\" \"$user_agent_escaped\"" >> day_"$day_num".log
    done

done
