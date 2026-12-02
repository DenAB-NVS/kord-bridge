#!/data/data/com.termux/files/usr/bin/bash
# 1236: ХРОНОЛОГИЯ ТОП-3 — /v1/messages?bankruptGuid=<guid> по демо-API ЕФРСБ.
# Схема от 1155: POST /v1/auth (демо-логин из публичной спецификации),
# токен, Bearer-запросы. Параметры от 1234: bankruptGuid, includeContent, limit.
# Проба торгового контура: /v1/trade-messages?bankruptGuid=<guid>.
# Тела ответов локально: хрон-N.json, торги-N.json. В эхо — коды, размеры,
# счётчики guid-вхождений. Токен в эхо не печатаем (правило 1). ~/ефрсб-разведка/
echo "== 1236: хронология топ-3 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

API="https://bank-publications-demo.fedresurs.ru"

R=$(curl -s -m 45 -X POST "$API/v1/auth" -H "Content-Type: application/json" -d '{"login":"demowebuser","password":"Ax!761BN"}')
T=$(printf '%s' "$R" | sed -n 's/.*"jwt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$T" ]; then
  echo "токен не получен, ответ: $(printf '%s' "$R" | head -c 200)"
  echo "== 1236: конец =="
  exit 0
fi
echo "токен получен: да (длина ${#T})"

N=0
while IFS=";" read -r ball region dt vozr guid rest; do
  N=$((N+1))
  [ "$N" -gt 3 ] && break
  CODE=$(curl -s -m 60 -H "Authorization: Bearer $T" -o "хрон-$N.json" -w "%{http_code}" \
    "$API/v1/messages?bankruptGuid=$guid&includeContent=true&limit=50&offset=0")
  SZ=$(wc -c < "хрон-$N.json")
  MSG=$(grep -o '"guid"' "хрон-$N.json" | wc -l)
  echo "таргет $N, сообщения: HTTP $CODE, $SZ байт, guid-вхождений: $MSG"
  CODE2=$(curl -s -m 60 -H "Authorization: Bearer $T" -o "торги-$N.json" -w "%{http_code}" \
    "$API/v1/trade-messages?bankruptGuid=$guid&limit=50&offset=0")
  SZ2=$(wc -c < "торги-$N.json")
  MSG2=$(grep -o '"guid"' "торги-$N.json" | wc -l)
  echo "таргет $N, торги: HTTP $CODE2, $SZ2 байт, guid-вхождений: $MSG2"
done < <(tail -n +2 таргет-профили.csv)
echo "== 1236: конец =="
