#!/data/data/com.termux/files/usr/bin/bash
# 1157: API ЕФРСБ — карточка должника, контент сообщений, торги (демо).
# Уточнено: «намерение» публикуют только юрлица/ИП (ЕФРСФДЮЛ), для физлиц триггеры:
# StartOfExtrajudicialBankruptcy (МФЦ), CourtAssertAcceptance (суд принял заявление), торги.
# Только чтение. Токен в эхо не печатаем (правило 1). Артефакты: ~/ефрсб-разведка/.
echo "== 1157: карточка должника, контент, торги =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
API="https://bank-publications-demo.fedresurs.ru"

R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен: $(printf '%s' "$R" | head -c 200)"
  echo "== 1157: конец =="
  exit 0
fi
echo "токен: да"

echo "--- 1. /v1/bankrupts?limit=5 (узнать следующий параметр) ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o b1.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts?limit=5"
echo "b1.json: $(wc -c < b1.json) байт"
head -c 600 b1.json
echo

echo "--- 1а. с searchString=Иван ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o b2.json -w 'HTTP %{http_code}\n' "$API/v1/bankrupts?limit=5&searchString=Иван"
echo "b2.json: $(wc -c < b2.json) байт"
head -c 1500 b2.json
echo

echo "--- 2. сообщения CourtAssertAcceptance с контентом ---"
curl -s -m 90 -H "Authorization: Bearer $T" -o sud.json "$API/v1/messages?type=CourtAssertAcceptance&datePublishBegin=gte:2024-01-01&datePublishEnd=lte:2024-01-31&limit=3&offset=0&includeContent=true"
echo "sud.json: $(wc -c < sud.json) байт"
head -c 3500 sud.json
echo

echo "--- 3. сообщения StartOfExtrajudicialBankruptcy с контентом ---"
curl -s -m 90 -H "Authorization: Bearer $T" -o mfc.json "$API/v1/messages?type=StartOfExtrajudicialBankruptcy&datePublishBegin=gte:2024-01-01&datePublishEnd=lte:2024-01-31&limit=3&offset=0&includeContent=true"
echo "mfc.json: $(wc -c < mfc.json) байт"
head -c 2500 mfc.json
echo

echo "--- 4. торги (/v1/trade-messages) ---"
curl -s -m 60 -H "Authorization: Bearer $T" -o torgi.json -w 'HTTP %{http_code}\n' "$API/v1/trade-messages?limit=3"
echo "torgi.json: $(wc -c < torgi.json) байт"
head -c 800 torgi.json
echo

echo "== 1157: конец =="
