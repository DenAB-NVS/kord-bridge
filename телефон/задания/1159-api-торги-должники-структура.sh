#!/data/data/com.termux/files/usr/bin/bash
# 1159: API ЕФРСБ — полные параметры: торги за период и должники по дате изменения (демо).
# Открыто: /v1/trade-messages работает по datePublishBegin+datePublishEnd,
# /v1/bankrupts — по dateLastModifBegin+dateLastModifEnd. Проверяем структуру ответов.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1159: торги и должники с полными параметрами =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен"
  echo "== 1159: конец =="
  exit 0
fi
echo "токен: да"

echo "--- 1. торги за январь 2024 (демо) ---"
curl -s -m 90 -H "Authorization: Bearer $T" -o t3.json -w 'HTTP %{http_code}\n' "$API/v1/trade-messages?datePublishBegin=gte:2024-01-01&datePublishEnd=lte:2024-01-31&limit=3&offset=0"
echo "t3.json: $(wc -c < t3.json) байт"
head -c 2000 t3.json
echo

echo "--- 2. должники по дате изменения за январь 2024 (демо) ---"
curl -s -m 90 -H "Authorization: Bearer $T" -o b5.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts?dateLastModifBegin=gte:2024-01-01&dateLastModifEnd=lte:2024-01-31&limit=5&offset=0"
echo "b5.json: $(wc -c < b5.json) байт"
head -c 2500 b5.json
echo

echo "== 1159: конец =="
