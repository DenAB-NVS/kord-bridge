#!/data/data/com.termux/files/usr/bin/bash
# 1231: ПОЛНЫЙ КОНФИГ ПУТЕЙ — fedresursPaths и шаблоны URL.
# 1230 показал: K в /sfactmessages/${K} — guid сообщения, не участника
# (toSfactMessageCardRef строит ссылку на карточку, рядом router.navigate).
# Ищем: полный объект fedresursPaths (все разделы, включая поиск),
# все URL-шаблоны в бандлах, местные json от обогащения.
# Публичный код сайта — в эхо безопасно. ~/ефрсб-разведка/
echo "== 1231: полный конфиг путей =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- конфиг fedresursPaths (до 2500 знаков) --"
grep -oE 'fedresursPaths[=:][^;]{100,2500}' портал-main.js | head -c 2500
echo ""
echo "-- все URL-шаблоны с \${...} в бандлах --"
grep -ohE '`[a-zA-Z0-9/${}._?=&-]+`' *.js | sort -u | head -40
echo "-- местные .json (по размеру) --"
ls -laS *.json 2>/dev/null | head -15
echo "== 1231: конец =="
