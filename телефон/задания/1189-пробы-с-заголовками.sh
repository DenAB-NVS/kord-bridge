#!/data/data/com.termux/files/usr/bin/bash
# 1189: пробы sfactmessages с браузерными заголовками (Referer обязателен для WAF fedresurs).
# В эхо — только HTTP-коды, размеры и первые символы ответа (метаданные реестра, не персональные данные).
echo "== 1189: пробы с заголовками =="
UA="Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
for HOST in fedresurs.ru bankrot.fedresurs.ru; do
  for EP in sfactmessages messages; do
    URL="https://$HOST/backend/$EP?limit=20&offset=0&searchString="
    BODY=$(mktemp)
    CODE=$(curl -s -o "$BODY" -w '%{http_code}' -m 20 \
      -H "User-Agent: $UA" \
      -H "Accept: application/json, text/plain, */*" \
      -H "Accept-Language: ru-RU,ru;q=0.9" \
      -H "Referer: https://$HOST/sfactmessages" \
      "$URL")
    SIZE=$(wc -c < "$BODY")
    echo "GET https://$HOST/backend/$EP -> HTTP $CODE, $SIZE байт"
    if [ "$CODE" = "200" ] && [ "$SIZE" -gt 100 ]; then
      echo "-- первые 400 символов:"
      head -c 400 "$BODY"
      echo
      echo "-- ключи верхнего уровня:"
      python -c "import json,sys; d=json.load(open('$BODY')); print(sorted(d)[:20] if isinstance(d,dict) else ('LIST',len(d)))" 2>&1 | head -3
    fi
    rm -f "$BODY"
    sleep 2
  done
done
echo "== 1189: конец =="
