#!/data/data/com.termux/files/usr/bin/bash
# 1211: КОНТЕКСТЫ КАРТОЧКИ — модель данных, сервисные вызовы и дочерние маршруты chunk18.
# Всё локально, без сети. В эхо — только код. Персональных данных нет. ~/ефрсб-разведка/
echo "== 1211: контексты карточки =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: контексты snils --"
grep -oE '.{60}snils.{60}' chunk18.js | cut -c1-130 | head -4

echo "-- 2: контексты address --"
grep -oE '.{40}address.{60}' chunk18.js | cut -c1-110 | head -4

echo "-- 3: контексты имущества --"
grep -oE '.{60}муществ.{80}' chunk18.js | cut -c1-140 | head -3

echo "-- 4: дочерние маршруты chunk18 --"
grep -oE 'path:"[^"]{1,40}"' chunk18.js | sort -u | head -10

echo "-- 5: контексты guid в chunk18 --"
grep -oE '.{50}guid.{70}' chunk18.js | cut -c1-130 | sort -u | head -8

echo "-- 6: строки-маршруты из common.js --"
grep -oE '"/[a-z/-]{2,30}"' common.js | head -15
echo "== 1211: конец =="
