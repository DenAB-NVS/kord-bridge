#!/data/data/com.termux/files/usr/bin/bash
# 1191: СВЕЖЕСТЬ ДЕМО-КОНТУРА bank-publications-demo — единственный вопрос: отдаёт ли он сообщения за ТЕКУЩИЕ даты (ноябрь 2026).
# 1155/1156 проверяли только январь 2024. Если свежие даты есть — сборщик строим на демо (1192). Если нет — План Б на prsnbankrupts.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1191: свежесть демо-контура =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

echo "--- 1. авторизация ---"
R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен: $(printf '%s' "$R" | head -c 300)"
  echo "== 1191: конец =="
  exit 0
fi
echo "токен получен: да (длина ${#T})"

echo "--- 2. последние сообщения без дат (limit=5) ---"
C=$(curl -s -m 60 -H "Authorization: Bearer $T" -o sv-tail.json -w '%{http_code}' "$API/v1/messages?limit=5&offset=0")
echo "без фильтров -> HTTP $C, $(wc -c < sv-tail.json) байт"
echo "даты публикации в ответе:"
grep -o '"datePublish[^,}]*' sv-tail.json | head -10
head -c 500 sv-tail.json; echo

echo "--- 3. сообщения за последние 14 дней ---"
D2=$(date +%F)
D1=$(date -d "14 days ago" +%F 2>/dev/null || date -v-14d +%F)
C=$(curl -s -m 60 -H "Authorization: Bearer $T" -o sv-14.json -w '%{http_code}' "$API/v1/messages?datePublishBegin=gte:$D1&datePublishEnd=lte:$D2&limit=5&offset=0")
echo "$D1..$D2 -> HTTP $C, $(wc -c < sv-14.json) байт"
head -c 500 sv-14.json; echo

echo "--- 4. тип «о намерении» за 14 дней ---"
if [ -f tipy.json ]; then
  TY=$(tr '{' '\n' < tipy.json | grep 'амерен' | grep 'анкрот' | sed -n 's/.*"code"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
  echo "код типа: ${TY:-не найден}"
  if [ -n "$TY" ]; then
    sleep 3
    C=$(curl -s -m 90 -H "Authorization: Bearer $T" -o sv-namerenie.json -w '%{http_code}' "$API/v1/messages?type=$TY&datePublishBegin=gte:$D1&datePublishEnd=lte:$D2&limit=5&offset=0&includeContent=true")
    echo "намерение -> HTTP $C, $(wc -c < sv-namerenie.json) байт"
    head -c 500 sv-namerenie.json; echo
  fi
else
  echo "tipy.json нет — справочник можно взять заново: /v1/reference-books/message-types"
fi

echo "--- 5. swagger: параметры /v1/messages ---"
curl -s -m 60 -o swagger.json "$API/swagger/v1/swagger.json"
echo "swagger.json: $(wc -c < swagger.json) байт"
tr ',' '\n' < swagger.json | grep -iE '"name":"(datePublish|type|region|searchString|limit|offset|includeContent)' | sort -u | head -20

echo "== 1191: конец =="
