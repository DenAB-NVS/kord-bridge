#!/data/data/com.termux/files/usr/bin/bash
# 1256: КОНФИГ РАЗДЕЛОВ БАНКРОТ-MAIN.JS.
# 1255: имена найдены (bankrupts, prsnbankrupts, sfactmessages),
# но это конфиг — сами вызовы в ленивых чанках. Вытаскиваем
# контексты имён (URL-шаблоны) и карту lazy-модулей.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1256: конфиг разделов банкрота =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- контексты prsnbankrupts --"
grep -oE '.{60}prsnbankrupts.{120}' банкрот-main.js | head -6

echo "-- контексты sfactmessages --"
grep -oE '.{60}"sfactmessages".{140}' банкрот-main.js | head -6

echo "-- контексты bankrupts --"
grep -oE '.{60}"bankrupts".{140}' банкрот-main.js | head -6

echo "-- маршрутные шаблоны с параметрами --"
grep -oE '"[a-z/-]+:[a-zA-Z]+[^"]*"' банкрот-main.js | sort -u | head -15

echo "-- ленивые модули --"
grep -oE 'loadChildren[^,]{0,80}' банкрот-main.js | head -12
echo "== 1256: конец =="
