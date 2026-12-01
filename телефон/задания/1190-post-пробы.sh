#!/data/data/com.termux/files/usr/bin/bash
# 1190: POST-пробы sfactmessages с браузерными заголовками (GET уже дал 404, POST без заголовков дал 403).
# В эхо — HTTP-коды, размеры и первые 300 символов ответа.
echo "== 1190: POST-пробы =="
UA="Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
probe() {
  H=$1; EP=$2; BODY=$3
  F=$(mktemp)
  CODE=$(curl -s -o "$F" -w '%{http_code}' -m 25 \
    -H "User-Agent: $UA" -H "Accept: application/json, text/plain, */*" \
    -H "Accept-Language: ru-RU,ru;q=0.9" -H "Content-Type: application/json" \
    -H "Referer: https://$H/sfactmessages" -H "Origin: https://$H" \
    -X POST --data "$BODY" "https://$H/backend/$EP")
  SZ=$(wc -c <"$F")
  echo "POST https://$H/backend/$EP ($BODY) -> HTTP $CODE, $SZ байт"
  if [ "$CODE" = "200" ] && [ "$SZ" -gt 50 ]; then
    echo "-- первые 300 символов:"
    head -c 300 "$F"; echo
  fi
  rm -f "$F"; sleep 2
}
for H in bankrot.fedresurs.ru fedresurs.ru; do
  probe $H sfactmessages '{"limit":20,"offset":0,"searchString":""}'
  probe $H sfactmessages '{"searchFilter":{"limit":20,"offset":0}}'
  probe $H bankruptmessages '{"limit":20,"offset":0}'
done
echo "== 1190: конец =="
