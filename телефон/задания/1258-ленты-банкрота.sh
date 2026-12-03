#!/data/data/com.termux/files/usr/bin/bash
# 1258: ЛЕНТЫ БАНКРОТ-ДОМЕНА ПО КОНФИГУ ИЗ MAIN.
# 1257: prsnbankrupts/<guid> — 404 (это списковый поиск); зато конфиг
# дал имена лент: sfactmessages, news?limit=15&offset=0&newsSelectedType
# =bankrupt, monitoring. Пробуем их напрямую с параметрами из конфига.
# Ответы — локально; в эхо коды/размеры/имена полей/счётчики.
# ~/ефрсб-разведка/
echo "== 1258: ленты банкрот-домена =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
B="https://bankrot.fedresurs.ru"
GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)

C1=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
  -H "Referer: $B/" -o лента-проба.json -w "%{http_code}" \
  "$B/backend/sfactmessages?limit=15&offset=0")
echo "sfactmessages: HTTP $C1, $(wc -c < лента-проба.json) байт"

if [ "$C1" = "200" ]; then
  echo "-- имена полей ленты (без значений) --"
  grep -oE '"[a-zA-Z]+":' лента-проба.json | sort -u | head -20
  echo "-- элементов (guid-вхождений): $(grep -oE '"guid"' лента-проба.json | wc -l) --"

  C2=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
    -H "Referer: $B/" -o лента-таргет.json -w "%{http_code}" \
    "$B/backend/sfactmessages?limit=15&offset=0&bankruptGuid=$GUID")
  echo "sfactmessages+bankruptGuid: HTTP $C2, $(wc -c < лента-таргет.json) байт, элементов: $(grep -oE '"guid"' лента-таргет.json | wc -l)"
fi

C3=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
  -H "Referer: $B/" -o новостная-лента.json -w "%{http_code}" \
  "$B/backend/news?limit=15&offset=0&newsSelectedType=bankrupt")
echo "news: HTTP $C3, $(wc -c < новостная-лента.json) байт"

C4=$(curl -sL -m 45 -A "$UA" -H "Accept: application/json" \
  -H "Referer: $B/bankrupts" -o карточка-проба.json -w "%{http_code}" \
  "$B/backend/bankrupts/$GUID")
echo "bankrupts/<guid>: HTTP $C4, $(wc -c < карточка-проба.json) байт"
if [ "$C4" = "200" ]; then
  grep -oE '"[a-zA-Z]+":' карточка-проба.json | sort -u | head -20
fi
echo "== 1258: конец =="
