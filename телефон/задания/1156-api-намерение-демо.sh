#!/data/data/com.termux/files/usr/bin/bash
# 1156: API ЕФРСБ — код типа «о намерении» + проба сообщений этого типа.
# tipy.json (справочник типов, 24 КБ) уже лежит в ~/ефрсб-разведка/ от задания 1155.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1156: тип «намерение» и сообщения =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

echo "--- 1. типы со словом «амерен» ---"
tr '{' '\n' < tipy.json | grep 'амерен'
echo

echo "--- 2. авторизация ---"
R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -n "$T" ]; then
  echo "токен получен: да"
else
  echo "токен не получен: $(printf '%s' "$R" | head -c 200)"
  echo "== 1156: конец =="
  exit 0
fi

TY=$(tr '{' '\n' < tipy.json | grep 'амерен' | grep 'анкрот' | sed -n 's/.*"code"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
echo "код типа «о намерении»: ${TY:-не найден}"

if [ -n "$TY" ]; then
  echo "--- 3. сообщения типа $TY за январь 2024 (демо) ---"
  curl -s -m 90 -H "Authorization: Bearer $T" -o namerenie.json "$API/v1/messages?type=$TY&datePublishBegin=gte:2024-01-01&datePublishEnd=lte:2024-01-31&limit=5&offset=0&includeContent=true"
  echo "namerenie.json: $(wc -c < namerenie.json) байт"
  head -c 4000 namerenie.json
  echo
fi

echo "--- 4. /v1/bankrupts без параметров (узнать обязательные) ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o bankr2.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts"
echo "bankr2.json: $(wc -c < bankr2.json) байт"
head -c 800 bankr2.json
echo

echo "== 1156: конец =="
