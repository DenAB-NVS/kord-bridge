#!/data/data/com.termux/files/usr/bin/bash
# 1188: КОНФИГ СТРАНИЦА->API для сообщений + пробы GET/POST.
# В эхо — только HTTP-коды и размеры; тела ответов не выводятся и не сохраняются в git.
echo "== 1188: конфиг sfactmessages =="
W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
TS=$(date +%F_%H-%M-%S)
OUT="$HOME/kord-echo/локально/ефрсб-конфиг-$TS.md"
B="https://bankrot.fedresurs.ru/backend"

{
  echo "# Конфиг sfactmessages ($TS)"
  echo
  echo "## 1. Все вхождения sfactmessages (широкий контекст)"
  grep -ohE '.{0,200}sfactmessages.{0,200}' *.js 2>/dev/null | head -30
  echo
  echo "## 2. Все маппинги backendUrl"
  grep -ohE '.{0,80}backendUrl.{0,200}' *.js 2>/dev/null | head -20
  echo
  echo "## 3. Контексты sfactMessage (кроме sfactMessagePath)"
  grep -ohE '.{0,150}sfactMessage.{0,150}' *.js 2>/dev/null | grep -v 'sfactMessagePath' | head -15
} > "$OUT"

echo "файл: $OUT"
sed -n '1,120p' "$OUT"

echo
echo "## пробы (HTTP-коды и размеры)"
for ep in sfactmessages sfactmessage messages; do
  body=$(mktemp)
  code=$(curl -s -o "$body" -w '%{http_code}' -m 15 "$B/$ep?limit=5&offset=0&searchString=")
  size=$(wc -c < "$body")
  echo "GET $ep -> HTTP $code, $size байт"
  rm -f "$body"
  pcode=$(curl -s -o /dev/null -w '%{http_code}' -m 15 -X POST -H 'Content-Type: application/json' -d '{"limit":5,"offset":0,"searchString":""}' "$B/$ep")
  echo "POST $ep -> HTTP $pcode"
  sleep 2
done
echo "== 1188: конец =="
