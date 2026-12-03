#!/data/data/com.termux/files/usr/bin/bash
# 1266: ШЕСТЬ ЧАНКОВ КАРТОЧКИ ЧЕЛОВЕКА (PersonCardModule) С ПОРТАЛА.
# 1265: layout показал загрузку persons: n.e(9778,4880,2865,910,
# 8592,3226). Берём их хеши из портал-runtime, качаем и разбираем
# все API-вызовы карточки — там и лента публикаций таргета.
# В эхо — коды/размеры/фрагменты кода; личных данных нет.
# ~/ефрсб-разведка/
echo "== 1266: чанки PersonCardModule =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
P_HOST="https://fedresurs.ru"

RT=$(ls *runtime*.js 2>/dev/null | grep -v банкрот | head -1)
echo "портал runtime: $RT"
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
echo "== 1266: конец =="
