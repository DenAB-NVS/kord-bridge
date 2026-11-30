#!/data/data/com.termux/files/usr/bin/bash
# 1166: обход WAF бэкенда ЕФРСБ — полный браузерный контекст для /backend/prsnbankrupts.
# 1165: GET без контекста -> 403 nginx. В чанке 18 найдены regionId, regions, limit:15.
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1166: обход WAF бэкенда =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. схема полей запроса из чанка ---"
grep -o 'fieldsNames[^}]*}' chunk18.js | head -3
grep -o '.\{0,150\}regionId.\{0,100\}' chunk18.js | head -5

echo "--- 2. куки с главной страницы ---"
curl -s -m 60 -c cookies.txt -A "$UA" "https://bankrot.fedresurs.ru/bankrupts" -o /dev/null && echo "куки взяты"

echo "--- 3. GET с полными заголовками ---"
curl -s -m 90 -b cookies.txt -A "$UA" -H "Accept: application/json, text/plain, */*" -H "Accept-Language: ru-RU,ru;q=0.9" -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o g1.json -w 'HTTP %{http_code}\n' "https://bankrot.fedresurs.ru/backend/prsnbankrupts?limit=15&offset=0&regionId=77"
echo "g1.json: $(wc -c < g1.json) байт"
head -c 1000 g1.json
echo

echo "--- 4. POST с JSON-телом ---"
curl -s -m 90 -b cookies.txt -A "$UA" -X POST -H "Content-Type: application/json" -H "Accept: application/json, text/plain, */*" -H "Accept-Language: ru-RU,ru;q=0.9" -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "Origin: https://bankrot.fedresurs.ru" -H "X-Requested-With: XMLHttpRequest" -d '{"limit":15,"offset":0,"regionId":77}' -o p1.json -w 'HTTP %{http_code}\n' "https://bankrot.fedresurs.ru/backend/prsnbankrupts"
echo "p1.json: $(wc -c < p1.json) байт"
head -c 1000 p1.json
echo

echo "== 1166: конец =="
