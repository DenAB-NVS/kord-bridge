#!/data/data/com.termux/files/usr/bin/bash
# 1262: ЛЕНИВЫЕ МАРШРУТЫ БАНКРОТ-MAIN.JS — НОМЕРА ЧАНКОВ.
# 1261: в чанках секций портала поиска нет — только карточные
# вызовы; зато biddings показал форму: GET /<бэкенд>/<guid>/messages
# ?limit=15&offset=0. Лента должника — в ленивом чанке карточки
# банкрота. Ищем маршруты с номерами чанков в банкрот-main.js.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1262: ленивые маршруты банкрота =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все path: в банкрот-main --"
grep -oE 'path:"[^"]{1,40}"' банкрот-main.js | sort | uniq -c | sort -rn | head -25

echo "-- контексты path:bankrupts --"
grep -oE 'path:"bankrupts[^"]*".{200}' банкрот-main.js | head -6

echo "-- контексты path:messages --"
grep -oE 'path:"messages[^"]*".{200}' банкрот-main.js | head -6

echo "-- контексты path:sfactmessages --"
grep -oE 'path:"sfactmessages[^"]*".{200}' банкрот-main.js | head -6
echo "== 1262: конец =="
