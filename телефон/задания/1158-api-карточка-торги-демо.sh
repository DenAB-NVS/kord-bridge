#!/data/data/com.termux/files/usr/bin/bash
# 1158: API ЕФРСБ — финальная проба: карточка должника и торги с правильными параметрами.
# /v1/bankrupts и /v1/trade-messages требуют limit + offset.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1158: карточка должника и торги =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен"
  echo "== 1158: конец =="
  exit 0
fi
echo "токен: да"

echo "--- 1. /v1/bankrupts?limit=5&offset=0 ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o b3.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts?limit=5&offset=0"
echo "b3.json: $(wc -c < b3.json) байт"
head -c 2000 b3.json
echo

echo "--- 2. /v1/trade-messages?limit=3&offset=0 ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o t2.json -w 'HTTP %{http_code}\n' "$API/v1/trade-messages?limit=3&offset=0"
echo "t2.json: $(wc -c < t2.json) байт"
head -c 1500 t2.json
echo

echo "--- 3. поиск должников searchString=Иван + limit + offset ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o b4.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts?searchString=Иван&limit=5&offset=0"
echo "b4.json: $(wc -c < b4.json) байт"
head -c 2000 b4.json
echo

echo "== 1158: конец =="
