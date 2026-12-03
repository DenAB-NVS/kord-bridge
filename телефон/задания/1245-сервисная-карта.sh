#!/data/data/com.termux/files/usr/bin/bash
# 1245: СЕРВИСНАЯ КАРТА MAIN2.
# 1244: банкрот-контур 404 и на дефисные; портал живой (biddings 200).
# Конфиг секций давал фронтовые имена — настоящие маршруты сидят в коде
# сервисов (классы с this.backendUrl="..."). Вытягиваем ВСЕ присвоения
# backendUrl, код сервиса biddings (формат параметров) и тело его ответа.
# Всё локально; в эхо — фрагменты кода и 25-байтное пустое тело (без личного).
echo "== 1245: сервисная карта main2 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- тело ответа biddings (25 байт, пустое) --"
cat лент-4.json; echo

echo "-- все backendUrl-присвоения в main2 --"
grep -oE 'backendUrl="[a-zA-Z0-9/_-]+"' портал-main2.js | sort | uniq -c | sort -rn | head -30

echo "-- код сервиса biddings (параметры запроса) --"
grep -oE '.{50}"biddings".{110}' портал-main2.js | head -6

echo "-- как ищутся персоны (search/entity) --"
grep -oE '.{60}search/entity.{100}' портал-main2.js | head -6
echo "== 1245: конец =="
