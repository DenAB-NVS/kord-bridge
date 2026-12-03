#!/data/data/com.termux/files/usr/bin/bash
# 1241: РАЗБОР MAIN2 — КОНТЕКСТЫ ВЫЗОВОВ.
# 1240: main-чанк портала скачан (1,28 МБ); в нём есть слова sfactmessages,
# bankruptmessages, messages-wrapper, legal-cases; маршрутов с префиксом
# backend/ нет (базовый URL задаётся отдельно). persons — всего 363 байта,
# лента сидит не в нём. Теперь: вытащить из main2 контексты вокруг этих слов
# (шаблоны URL, параметры) и базовый URL API, плюс имена ленивых чанков.
# Всё локально; в эхо — только фрагменты кода (без личных данных).
echo "== 1241: контексты main2 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- контексты sfactmessages --"
grep -oE '.{70}sfactmessages.{90}' портал-main2.js | head -6
echo "-- контексты bankruptmessages --"
grep -oE '.{70}bankruptmessages.{90}' портал-main2.js | head -6
echo "-- контексты legal-cases --"
grep -oE '.{70}legal-cases.{90}' портал-main2.js | head -4
echo "-- базовый URL API --"
grep -oE '"[a-zA-Z0-9:/.?=-]*(backend|api)[a-zA-Z0-9:/.?=-]*"' портал-main2.js | sort | uniq -c | sort -rn | head -12
echo "-- имена js-чанков в main2 --"
grep -oE '"[a-zA-Z0-9._-]+\.js"' портал-main2.js | sort -u | head -30
echo "== 1241: конец =="
