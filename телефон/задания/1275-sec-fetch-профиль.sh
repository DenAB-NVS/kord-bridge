#!/data/data/com.termux/files/usr/bin/bash
# 1275: SEC-FETCH-ПРОФИЛЬ + ОДНО СОЕДИНЕНИЕ ДЛЯ ЛЕНТЫ.
# 1274: с query-параметрами QRATOR стабильно даёт 451 даже с
# кукой; без параметров бэкенд отвечает (400, нужен limit).
# Новые козыри: (A) один процесс curl, два URL по одному
# keep-alive-соединению с общей кукой; (B) полный Chrome-набор
# sec-ch-ua/sec-fetch; (C) запрос только с ?limit=10.
# В эхо — коды/размеры/имена полей; кука и guid скрыты.
# ~/ефрсб-разведка/
echo "== 1275: sec-fetch + одно соединение =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36"
P_HOST="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

if [ -z "$G" ]; then
  echo "guid-кандидат не найден"
else
  echo "-- вариант A: один процесс, main + publications по одному соединению --"
  curl -s -m 90 --http2 --compressed -A "$UA" \
    -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Origin: $P_HOST" \
    -H "Referer: $P_HOST/entity/person/$G" \
    -H 'sec-ch-ua: "Not_A Brand";v="8", "Chromium";v="120", "Google Chrome";v="120"' \
    -H "sec-ch-ua-mobile: ?1" \
    -H "sec-fetch-dest: empty" \
    -H "sec-fetch-mode: cors" \
    -H "sec-fetch-site: same-origin" \
    -o /dev/null -o лента-A.json \
    -w "код: %{http_code} для %{url_effective}\n" \
    "$P_HOST/backend/persons/$G/main" \
    "$P_HOST/backend/persons/$G/publications?offset=0&limit=10"
  echo "лента-A: $(wc -c < лента-A.json) байт"
  if head -c 1 лента-A.json 2>/dev/null | grep -q '{'; then
    echo "-- имена полей ответа ленты-A (без значений) --"
    grep -ohE '"[a-zA-Z]+":' лента-A.json | sort -u | head -25
  fi

  sleep 2

  echo "-- вариант B: тот же профиль, отдельный запрос только с limit=10 --"
  C=$(curl -s -m 60 --http2 --compressed -A "$UA" \
    -b qrator-jar.txt -c qrator-jar.txt \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Origin: $P_HOST" \
    -H "Referer: $P_HOST/entity/person/$G" \
    -H 'sec-ch-ua: "Not_A Brand";v="8", "Chromium";v="120", "Google Chrome";v="120"' \
    -H "sec-ch-ua-mobile: ?1" \
    -H "sec-fetch-dest: empty" \
    -H "sec-fetch-mode: cors" \
    -H "sec-fetch-site: same-origin" \
    -o лента-B.json -w "%{http_code}" \
    "$P_HOST/backend/persons/$G/publications?limit=10")
  echo "publications?limit=10: HTTP $C, $(wc -c < лента-B.json) байт"
  if [ "$C" = "200" ] && head -c 1 лента-B.json | grep -q '{'; then
    echo "-- имена полей ответа ленты-B (без значений) --"
    grep -ohE '"[a-zA-Z]+":' лента-B.json | sort -u | head -25
  fi
fi
echo "== 1275: конец =="
