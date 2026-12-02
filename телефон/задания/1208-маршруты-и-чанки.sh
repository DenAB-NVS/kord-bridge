#!/data/data/com.termux/files/usr/bin/bash
# 1208: МАРШРУТЫ И ЧАНКИ СПА + стабильность канала.
# 1: все пути роутера из main.js (path:"...") — где живёт страница карточки.
# 2: контексты роутера вокруг bankrupt-путей — какой чанк грузит карточка.
# 3: карта чанков из runtime.js — имена файлов для загрузки.
# 4: канал regionId=45 дважды — стабилен ли 451 (угроза ежедневному сборщику).
# В эхо — маршруты, контексты кода, HTTP-коды и размеры. Персональных данных нет. ~/ефрсб-разведка/
echo "== 1208: маршруты и чанки =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"
RF="-H Referer:https://bankrot.fedresurs.ru/bankrupts -H X-Requested-With:XMLHttpRequest"

echo "-- 1: пути роутера --"
grep -oE 'path:"[^"]{1,40}"' main.js | sort -u | head -25

echo "-- 2: контексты роутера около bankrupt --"
grep -oE '.{30}path:"[a-z-]*bankrupt[a-z-]*".{90}' main.js | cut -c1-130 | sort -u | head -8

echo "-- 3: карта чанков (runtime.js) --"
grep -oE '"[a-zA-Z0-9._-]+":"[a-zA-Z0-9._-]+"' runtime.js | head -20

echo "-- 4: канал regionId — повтор --"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o proba-kanal2.json -w '%{http_code}' "$B/prsnbankrupts?limit=1&offset=0&regionId=45")
echo "повтор 1 (limit=1): HTTP $C, $(wc -c < proba-kanal2.json) байт"
sleep 10
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH $RF -o proba-kanal3.json -w '%{http_code}' "$B/prsnbankrupts?limit=100&offset=0&regionId=45")
echo "повтор 2 (как сборщик): HTTP $C, $(wc -c < proba-kanal3.json) байт"
echo "== 1208: конец =="
