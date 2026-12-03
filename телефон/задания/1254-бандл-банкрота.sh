#!/data/data/com.termux/files/usr/bin/bash
# 1254: БАНКРОТ-САЙТ — СВОЙ БАНДЛ, СВОИ МАРШРУТЫ.
# 1253: карточка банкрота HTTP 200, но это Angular-оболочка 2078 байт
# с jquery/bootstrap и СВОИМ main.9862903b072b93a30fa7.js (не порталовым).
# Лента должника грузится этим бандлом — качаем main+runtime,
# вытаскиваем /backend/-маршруты банкрот-сайта и chunk-карту.
# В эхо — маршруты и счётчики; личных данных нет. ~/ефрсб-разведка/
echo "== 1254: банкрот main и runtime =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
B="https://bankrot.fedresurs.ru"

CM=$(curl -sL -m 90 -A "$UA" -H "Accept: */*" \
  -H "Referer: $B/bankrupts" \
  -o банкрот-main.js -w "%{http_code}" \
  "$B/main.9862903b072b93a30fa7.js")
echo "банкрот main: HTTP $CM, $(wc -c < банкрот-main.js) байт"

CR=$(curl -sL -m 45 -A "$UA" -H "Accept: */*" \
  -H "Referer: $B/bankrupts" \
  -o банкрот-runtime.js -w "%{http_code}" \
  "$B/runtime.089b5fedfbe78dbd6c6a.js")
echo "банкрот runtime: HTTP $CR, $(wc -c < банкрот-runtime.js) байт"

echo "-- backend-маршруты в main (кавычные) --"
grep -oE '"/backend/[a-zA-Z0-9/_-]+"' банкрот-main.js | sort -u | head -30

echo "-- backend-маршруты в main (без кавычек) --"
grep -oE '/backend/[a-zA-Z0-9/_-]+' банкрот-main.js | sort -u | head -30

echo "-- chunk-пары в runtime (первые 40) --"
grep -oE '[0-9]+:"[a-f0-9]{8,20}"' банкрот-runtime.js | head -40
echo "== 1254: конец =="
