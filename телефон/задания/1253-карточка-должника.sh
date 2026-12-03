#!/data/data/com.termux/files/usr/bin/bash
# 1253: КАРТОЧКА ДОЛЖНИКА НА ЕФРСБ (HTML) — ЛЕНТА В РАЗМЕТКЕ.
# 1252: поиск в чанке 8841 не сидит; карточный API найден в 1251:
# GET /backend/bankruptcy-messages/<guid-сообщения>. Но для этого нужны
# guid-ы сообщений таргета. Серверная карточка должника на ЕФРСБ
# (bankrot.fedresurs.ru/bankrupts/<guid>) содержит ленту в HTML — если
# портал открылся за 200 (1239), должна открыться и она.
# В эхо — коды/размеры/счётчики; guid-ы маскируются. ~/ефрсб-разведка/
echo "== 1253: карточка должника ЕФРСБ =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- встроенные данные в карточке портала --"
echo "guid-вхождений: $(grep -c 'guid' карточка.html 2>/dev/null)"
echo "ссылок sfactmessages: $(grep -oE 'sfactmessages/[a-f0-9-]{36}' карточка.html 2>/dev/null | wc -l)"
echo "ссылок bankruptmessages: $(grep -oE 'bankruptmessages/[a-f0-9-]{36}' карточка.html 2>/dev/null | wc -l)"

GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
C=$(curl -sL -m 45 -A "$UA" \
  -H "Accept: text/html,application/xhtml+xml" \
  -H "Accept-Language: ru-RU,ru;q=0.9" \
  -H "Referer: https://bankrot.fedresurs.ru/bankrupts" \
  -o карточка-банкрот.html -w "%{http_code}" \
  "https://bankrot.fedresurs.ru/bankrupts/$GUID")
echo "карточка банкрота: HTTP $C, $(wc -c < карточка-банкрот.html) байт"

echo "-- сообщения в карточке банкрота --"
N=$(grep -oE '(bankruptmessages|sfactmessages)/[a-f0-9-]{36}' карточка-банкрот.html 2>/dev/null | wc -l)
echo "ссылок на сообщения: $N"
grep -oE '(bankruptmessages|sfactmessages)/[a-f0-9-]{36}' карточка-банкрот.html 2>/dev/null | head -3 | sed 's/[a-f0-9-]\{36\}/<guid>/'

echo "-- js на странице банкрота --"
grep -oE '(src|href)="[^"]*\.js"' карточка-банкрот.html 2>/dev/null | head -8
echo "== 1253: конец =="
