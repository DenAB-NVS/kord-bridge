#!/data/data/com.termux/files/usr/bin/bash
# 1167: КОНВЕЙЕР — справочник регионов и сообщения. WAF пал (1166: GET+куки+заголовки = HTTP 200).
# Открыто: /backend/prsnbankrupts?limit=15&offset=0 — JSON: ФИО, регион, адрес, дело, статус.
# regionId=77 не сработал — нужен внутренний ID из справочника регионов сайта.
# Только чтение, пауза 3 сек между запросами. Артефакты: ~/ефрсб-разведка/.
echo "== 1167: регионы и сообщения =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
B="https://bankrot.fedresurs.ru/backend"

echo "--- 1. контекст справочника регионов в чанке ---"
grep -o '.\{0,200\}getRegionsAndBankruptcategs.\{0,200\}' chunk18.js | head -2
grep -o '"regions[^"]*"' chunk18.js | sort -u | head -5

echo "--- 2. проба кандидатов справочника регионов ---"
for EP in regions regionsdictionary sprregions; do
  sleep 3
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" -H "Accept: application/json, text/plain, */*" -H "Accept-Language: ru-RU,ru;q=0.9" -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -H "X-Requested-With: XMLHttpRequest" -o "reg-$EP.json" -w '%{http_code}' "$B/$EP?limit=100&offset=0")
  echo "$EP -> HTTP $C, $(wc -c < reg-$EP.json) байт"
done
head -c 1200 reg-regions.json
echo

echo "--- 3. проба эндпоинта сообщений ---"
sleep 3
C=$(curl -s -m 60 -b cookies.txt -A "$UA" -H "Accept: application/json, text/plain, */*" -H "Accept-Language: ru-RU,ru;q=0.9" -H "Referer: https://bankrot.fedresurs.ru/messages" -H "X-Requested-With: XMLHttpRequest" -o msg-test.json -w '%{http_code}' "$B/messages?limit=5&offset=0")
echo "messages -> HTTP $C, $(wc -c < msg-test.json) байт"
head -c 800 msg-test.json
echo

echo "== 1167: конец =="
