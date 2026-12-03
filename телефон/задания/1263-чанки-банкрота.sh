#!/data/data/com.termux/files/usr/bin/bash
# 1263: СКАЧАТЬ ВСЕ ЧАНКИ БАНКРОТ-САЙТА И НАЙТИ КАРТОЧКУ ДОЛЖНИКА.
# 1262: в main только path:"**" — маршруты в ленивых чанках.
# Runtime-карта (1254) дала 23 пары id:hash. Скачиваем все,
# ищем карточку должника и её API-вызовы.
# В эхо — коды/размеры/фрагменты кода; личных данных нет.
# ~/ефрсб-разведка/
echo "== 1263: чанки банкрот-сайта =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
B="https://bankrot.fedresurs.ru"

echo "-- как runtime строит URL чанков --"
grep -oE '.{60}\.js.{30}' банкрот-runtime.js | head -3

grep -oE '[0-9]+:"[a-f0-9]{8,20}"' банкрот-runtime.js | sed 's/:"/./;s/"$//' | sort -u > чанки.txt
echo "пар найдено: $(wc -l < чанки.txt)"

while read P; do
  C=$(curl -sL -m 40 -A "$UA" -H "Accept: */*" -H "Referer: $B/" \
    -o "бчанк-$P.js" -w "%{http_code}" "$B/$P.js")
  echo "$P: HTTP $C, $(wc -c < "бчанк-$P.js") байт"
  sleep 1
done < чанки.txt

echo "-- какие чанки упоминают bankrupts --"
grep -l 'bankrupts' бчанк-*.js 2>/dev/null

echo "-- prsnbankrupts-контексты в скачанных --"
grep -oE '.{40}prsnbankrupts.{80}' бчанк-*.js 2>/dev/null | head -8

echo "-- get-вызовы с маршрутами --"
grep -ohE 'get\((\`|[a-z])[^)]{0,100}' бчанк-*.js 2>/dev/null | grep -iE 'prsn|bankrupt|sfact|message|legalcase' | head -15
echo "== 1263: конец =="
