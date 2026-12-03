#!/data/data/com.termux/files/usr/bin/bash
# 1273: ДИАГНОСТИКА ЩИТА 451.
# 1272: /main даёт 200 (поля name, roles), а publications —
# стабильно 451 с 0 байт даже с cookies и браузерным профилем.
# Снимаем заголовки ответов 451 и 200 для сравнения, проверяем
# /bankruptcy и запрос без параметров. Может, 451 — это
# редирект на капчу или точечная защита подсущности.
# В эхо — только серверные заголовки и коды; guid скрыт.
# ~/ефрсб-разведка/
echo "== 1273: диагностика 451 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"
GPAT='[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'

G=$(grep -ohE "$GPAT" таргет-досье.txt таргет-профили.csv 2>/dev/null | sort | uniq -c | sort -rn | awk '{print $2}' | head -1)

if [ -z "$G" ]; then
  echo "guid-кандидат не найден"
else
  echo "-- заголовки ответа 451 (publications) --"
  curl -s -m 45 -A "$UA" --compressed \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Referer: $P_HOST/entity/person" \
    -D - -o /dev/null \
    "$P_HOST/backend/persons/$G/publications?offset=0&limit=10" | head -20

  sleep 1

  echo "-- заголовки ответа 200 (main) для сравнения --"
  curl -s -m 45 -A "$UA" --compressed \
    -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Referer: $P_HOST/entity/person" \
    -D - -o /dev/null \
    "$P_HOST/backend/persons/$G/main" | head -15

  sleep 1

  for EP in bankruptcy publications; do
    C=$(curl -s -m 45 -A "$UA" --compressed \
      -H "Accept: application/json, text/plain, */*" \
      -H "Referer: $P_HOST/entity/person" \
      -o диаг-проба.json -w "%{http_code}" \
      "$P_HOST/backend/persons/$G/$EP")
    echo "$EP без параметров: HTTP $C, $(wc -c < диаг-проба.json) байт"
    sleep 1
  done
fi
echo "== 1273: конец =="
