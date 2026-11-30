#!/data/data/com.termux/files/usr/bin/bash
# 1163: реверс-API ЕФРСБ — часть 2: главный бандл main.js (в 1162 не вошёл в пятёрку скачанных).
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1163: главный бандл =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. качаем main.js ---"
curl -s -m 300 -A "$UA" -o main.js "https://bankrot.fedresurs.ru/main.9862903b072b93a30fa7.js"
echo "main.js: $(wc -c < main.js) байт"

echo "--- 2. ищем адреса API ---"
echo "-- фрагменты с api --"
grep -io '[a-zA-Z0-9:./_-]*api[a-zA-Z0-9:./_-]*' main.js | sort -u | head -50
echo "-- пути с bankrupt --"
grep -o '"[^"]*[Bb]ankrupt[^"]*"' main.js | sort -u | head -40
echo "-- пути с messages --"
grep -o '"[^"]*essages[^"]*"' main.js | sort -u | head -20
echo "-- настройки apiUrl/baseUrl/environment --"
grep -o 'apiUrl[^,;}]*' main.js | head -10
grep -o 'baseUrl[^,;}]*' main.js | head -10
grep -o 'production[^;}]*' main.js | head -5

echo "== 1163: конец =="
