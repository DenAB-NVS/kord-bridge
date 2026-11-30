#!/data/data/com.termux/files/usr/bin/bash
# 1165: ПОСЛЕДНИЙ УДАР — прямой доступ к /backend/prsnbankrupts (внутренний API сайта ЕФРСБ).
# Открыто из 1164: ApiUrl=/backend, физлица: prsnbankrupts, чанк должников: 18.b6dc89e50e62bd418e32.js
# Только чтение. Артефакты: ~/ефрсб-разведка/.
echo "== 1165: прямой доступ к /backend/prsnbankrupts =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

echo "--- 1. чанк модуля Должники ---"
curl -s -m 120 -A "$UA" -o chunk18.js "https://bankrot.fedresurs.ru/18.b6dc89e50e62bd418e32.js"
echo "chunk18.js: $(wc -c < chunk18.js) байт"

echo "--- 2. как модуль зовёт prsnbankrupts (контекст с параметрами) ---"
grep -o '.\{0,200\}prsnbankrupts.\{0,200\}' chunk18.js | head -4
echo

echo "--- 3. параметры поиска в чанке ---"
grep -o '"[a-zA-Z]*[Ss]earch[a-zA-Z]*"' chunk18.js | sort -u | head -10
grep -o '"[a-zA-Z]*[Rr]egion[a-zA-Z]*"' chunk18.js | sort -u | head -10
grep -o 'limit[^,;)]\{0,40\}' chunk18.js | sort -u | head -10

echo "--- 4. проба эндпоинта напрямую ---"
curl -s -m 90 -A "$UA" -H "Accept: application/json" -o backend-proba.json -w 'HTTP %{http_code}\n' "https://bankrot.fedresurs.ru/backend/prsnbankrupts?limit=5&offset=0"
echo "backend-proba.json: $(wc -c < backend-proba.json) байт"
head -c 1500 backend-proba.json
echo

echo "== 1165: конец =="
