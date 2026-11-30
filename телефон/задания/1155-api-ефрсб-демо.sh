#!/data/data/com.termux/files/usr/bin/bash
# 1155: ОФИЦИАЛЬНЫЙ REST API ЕФРСБ — проба демо-контура (bank-publications-demo.fedresurs.ru).
# Сайт отдаёт данные только через JS, но у Федресурса есть документированный REST API
# (fedresurs.ru/helps/bankrupt/Service_rest_1.0.pdf). Демо-логин — из официальной публичной спецификации.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1155: официальный API ЕФРСБ (демо-контур) =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

echo "--- 1. связь ---"
C=$(curl -s -o /dev/null -w '%{http_code}' -m 45 "$API/swagger/index.html")
echo "$API -> HTTP $C"

echo "--- 2. авторизация ---"
R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -n "$T" ]; then
  echo "токен получен: да (длина ${#T})"
else
  echo "токен не получен, ответ: $(printf '%s' "$R" | head -c 300)"
  echo "== 1155: конец =="
  exit 0
fi

echo "--- 3. справочник типов сообщений ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o tipy.json "$API/v1/reference-books/message-types"
echo "tipy.json: $(wc -c < tipy.json) байт"
head -c 3000 tipy.json
echo

echo "--- 4. сообщения за период (лимит 10) ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o msgs.json "$API/v1/messages?datePublishBegin=gte:2024-01-01&datePublishEnd=lte:2024-01-31&limit=10&offset=0"
echo "msgs.json: $(wc -c < msgs.json) байт"
head -c 2000 msgs.json
echo

echo "--- 5. поиск должников (проба) ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o bankr.json "$API/v1/bankrupts?searchString=Иванов&limit=5"
echo "bankr.json: $(wc -c < bankr.json) байт"
head -c 1500 bankr.json
echo

echo "== 1155: конец =="
