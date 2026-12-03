#!/data/data/com.termux/files/usr/bin/bash
# 1257: КАРТОЧКА ДОЛЖНИКА ЧЕРЕЗ prsnbankrupts + ЛЕНТА РЯДОМ.
# 1256: конфиг раскрыл backendUrl должников: person=prsnbankrupts,
# company=cmpbankrupts. Значит карточка = GET /backend/prsnbankrupts/<guid>
# на банкрот-домене. Пробуем её и ленту sfactmessages рядом с ней.
# Ответы — локально; в эхо только коды/размеры/имена полей/счётчики.
# ~/ефрсб-разведка/
echo "== 1257: prsnbankrupts карточка и лента =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
B="https://bankrot.fedresurs.ru"

echo "-- конфиг ленты в main (newsSelectedType) --"
grep -oE '.{80}newsSelectedType.{120}' банкрот-main.js | head -4

GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
C=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
  -H "Referer: $B/bankrupts" \
  -o карточка-должника.json -w "%{http_code}" \
  "$B/backend/prsnbankrupts/$GUID")
echo "prsnbankrupts/<guid>: HTTP $C, $(wc -c < карточка-должника.json) байт"

if [ "$C" = "200" ]; then
  echo "-- имена полей карточки (без значений) --"
  grep -oE '"[a-zA-Z]+":' карточка-должника.json | sort -u | head -25

  C2=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
    -H "Referer: $B/bankrupts/$GUID" \
    -o лента-должника.json -w "%{http_code}" \
    "$B/backend/prsnbankrupts/$GUID/sfactmessages?limit=15&offset=0")
  echo "prsnbankrupts/<guid>/sfactmessages: HTTP $C2, $(wc -c < лента-должника.json) байт"
  if [ "$C2" = "200" ]; then
    echo "-- имена полей ленты (без значений) --"
    grep -oE '"[a-zA-Z]+":' лента-должника.json | sort -u | head -25
    echo "-- сообщений в ленте: $(grep -oE '"guid"' лента-должника.json | wc -l) --"
  fi
fi
echo "== 1257: конец =="
