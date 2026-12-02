#!/data/data/com.termux/files/usr/bin/bash
# 1229: КАРТА ПО МЕСТНЫМ ОСТАТКАМ + РАЗБОР БЛОКА 401.
# 1228 упёрся: index портала отдал 401 (1599 байт) — бандл не найден.
# Шаг 1: ищем ранее скачанный бандл в ефрсб-разведка (выгрузка 1216–1222 была).
# Шаг 2: если нет — повтор index с cookie-jar, редиректами и полными заголовками
# браузера; тело 401 сохраняем и показываем первые 400 знаков (страница сервера,
# без личного). В эхо — только пути/коды. ~/ефрсб-разведка/
echo "== 1229: карта по остаткам =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- местные .js в папке --"
ls -la *.js 2>/dev/null || echo "(нет)"

BIGJS=$(ls -S *.js 2>/dev/null | head -1)
if [ -n "$BIGJS" ] && [ "$(wc -c < "$BIGJS")" -gt 500000 ]; then
  echo "-- бандл-кандидат: $BIGJS, $(wc -c < "$BIGJS") байт --"
  echo "-- пути /backend --"
  grep -oE '/backend/[A-Za-z0-9/_.${}-]+' "$BIGJS" | sort -u | head -30
  echo "-- контекст sfactmessages --"
  grep -oE '[A-Za-z0-9/_${}.?=&-]*sfactmessages[A-Za-z0-9/_${}.?=&-]*' "$BIGJS" | sort -u | head -10
  echo "-- контекст persons --"
  grep -oE '[A-Za-z0-9/_${}.?=&-]*persons[A-Za-z0-9/_${}.?=&-]*' "$BIGJS" | sort -u | head -10
else
  echo "-- бандла на месте нет, пробуем index заново --"
  UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
  CODE=$(curl -sL -m 30 -A "$UA" \
    -H "Accept: text/html,application/xhtml+xml" \
    -H "Accept-Language: ru-RU,ru;q=0.9" \
    -H "Sec-Fetch-Mode: navigate" -H "Sec-Fetch-Dest: document" -H "Sec-Fetch-Site: none" \
    -c jar.txt -b jar.txt \
    -o index-body.txt -w "%{http_code}" https://fedresurs.ru/)
  echo "index: HTTP $CODE, $(wc -c < index-body.txt) байт"
  echo "-- начало тела ответа (400 знаков) --"
  head -c 400 index-body.txt
  echo ""
  JS=$(grep -oE '[a-zA-Z0-9/_.-]*main[a-zA-Z0-9_.-]*\.js' index-body.txt | head -1)
  echo "бандл в index: $JS"
  if [ -n "$JS" ]; then
    case "$JS" in http*) URL="$JS" ;; /*) URL="https://fedresurs.ru$JS" ;; *) URL="https://fedresurs.ru/$JS" ;; esac
    curl -sL -m 90 -A "$UA" -b jar.txt -o main.js -w "бандл: HTTP %{http_code}, %{size_download} байт\n" "$URL"
    echo "-- пути /backend --"
    grep -oE '/backend/[A-Za-z0-9/_.${}-]+' main.js | sort -u | head -30
    echo "-- контекст sfactmessages --"
    grep -oE '[A-Za-z0-9/_${}.?=&-]*sfactmessages[A-Za-z0-9/_${}.?=&-]*' main.js | sort -u | head -10
    echo "-- контекст persons --"
    grep -oE '[A-Za-z0-9/_${}.?=&-]*persons[A-Za-z0-9/_${}.?=&-]*' main.js | sort -u | head -10
  fi
fi
echo "== 1229: конец =="
