#!/data/data/com.termux/files/usr/bin/bash
# 1267: ПОВТОР С ПРАВИЛЬНЫМ RUNTIME — ВЫБОР ПО РАЗМЕРУ КАРТЫ.
# 1266: скрипт взял js-runtime (банкротский, 20 пар) вместо
# портал-runtime (66 пар, имена с кириллицей отсортировались позже).
# Выбираем runtime по максимуму пар в карте; если портального
# нет — докачиваем по известному хешу cb44e853a59c30c1.
# В эхо — коды/размеры/фрагменты кода; личных данных нет.
# ~/ефрсб-разведка/
echo "== 1267: правильный runtime, чанки PersonCard =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"

echo "-- все runtime-файлы и размер их карт --"
for F in *runtime*.js; do
  echo "$F: $(grep -oE '[0-9]+:"[a-f0-9]{8,20}"' "$F" 2>/dev/null | wc -l) пар"
done

RT=$(for F in *runtime*.js; do N=$(grep -oE '[0-9]+:"[a-f0-9]{8,20}"' "$F" 2>/dev/null | wc -l); echo "$N $F"; done | sort -rn | head -1 | cut -d' ' -f2-)
echo "выбран runtime: $RT"

if [ "$(grep -oE '[0-9]+:"[a-f0-9]{8,20}"' "$RT" | wc -l)" -lt 30 ]; then
  curl -sL -m 45 -A "$UA" -o js-runtime-портал.js "$P_HOST/runtime.cb44e853a59c30c1.js"
  RT=js-runtime-портал.js
  echo "докачан портал runtime: $(wc -c < "$RT") байт"
fi

grep -oE '[0-9]+:"[a-f0-9]{8,20}"' "$RT" | sed 's/:"/./;s/"$//' > все-пары.txt
echo "пар в карте: $(wc -l < все-пары.txt)"

for ID in 9778 4880 2865 910 8592 3226; do
  P=$(grep "^$ID\." все-пары.txt | head -1)
  if [ -z "$P" ]; then echo "$ID: пара не найдена"; continue; fi
  C=$(curl -sL -m 60 -A "$UA" -H "Accept: */*" -H "Referer: $P_HOST/entity/person" \
    -o "пчанк-$P.js" -w "%{http_code}" "$P_HOST/$P.js")
  echo "$P: HTTP $C, $(wc -c < "пчанк-$P.js") байт"
  sleep 1
done

echo "-- все get-вызовы в чанках persons --"
grep -ohE '\.get\([^)]{0,120}' пчанк-*.js 2>/dev/null | head -30

echo "-- присвоения backendUrl/baseUrl/apiUrl --"
grep -ohE '(backendUrl|baseUrl|apiUrl)[^,;)]{0,60}' пчанк-*.js 2>/dev/null | sort -u | head -25

echo "-- строки с messages/sfact/bankrupt/publication --"
grep -ohE '"[^"]{0,50}(messages|sfact|bankrupt|publication)[^"]{0,30}"' пчанк-*.js 2>/dev/null | sort -u | head -20
echo "== 1267: конец =="
