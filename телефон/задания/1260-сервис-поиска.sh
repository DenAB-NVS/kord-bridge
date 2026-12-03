#!/data/data/com.termux/files/usr/bin/bash
# 1260: ПОИСКОВЫЙ СЕРВИС ЛЕНТ В ПОРТАЛЬНОМ БАНДЛЕ.
# 1259: банкрот-сайт ведёт сообщения на fedresurs.ru
# (sfactMessagePath = fedrUrl + /sfactmessages/ + guid). Портал
# у нас скачан с 1240 — ищем в его файлах сервис поиска лент:
# все вхождения маршрутов, параметр searchString, POST-вызовы.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1260: поисковый сервис портала =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все вхождения sfact-messages (по файлам) --"
grep -oE '.{60}sfact-messages.{120}' *main*.js *портал*.js *бандл*.js 2>/dev/null | head -12

echo "-- все вхождения bankruptcy-messages --"
grep -oE '.{60}bankruptcy-messages.{120}' *main*.js *портал*.js *бандл*.js 2>/dev/null | head -12

echo "-- searchString в портальных файлах --"
grep -c 'searchString' *main*.js *портал*.js *бандл*.js 2>/dev/null | grep -v ':0'

echo "-- POST-вызовы с шаблонами --"
grep -ohE 'post\(`[^`]{3,100}`' *main*.js *портал*.js *бандл*.js 2>/dev/null | sort -u | head -12

echo "-- POST-вызовы в кавычках --"
grep -ohE 'post\("[^"]{3,100}"' *main*.js *портал*.js *бандл*.js 2>/dev/null | sort -u | head -12
echo "== 1260: конец =="
