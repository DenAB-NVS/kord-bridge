#!/data/data/com.termux/files/usr/bin/bash
# 1240: ГЛАВНЫЙ ЧАНК ПОРТАЛА + СЫРОЕ ТЕЛО PERSONS.
# 1239: HTML карточки портала открылся (200, 22 КБ) — чанки известны:
# runtime.cb44e853a59c30c1.js, main.42665f04ec161c36.js. 1239 также показал,
# что сырых тел persons от 1223 на диске нет (по ИНН нашёлся только старый
# сб-регион moskva-2.json). Теперь: (1) качаем main и runtime портала,
# вытаскиваем все backend-маршруты и имена ленивых чанков; (2) берём сырое
# тело /backend/persons/<топ-1> с рабочей схемой 1223 — если в нём есть
# массив публикаций, лента уже в руках.
# В эхо — только имена маршрутов/полей/чанков, без значений. ~/ефрсб-разведка/
echo "== 1240: чанк и тело =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"

C1=$(curl -s -m 60 -A "$UA" -H "Referer: https://fedresurs.ru/" -o портал-main2.js -w "%{http_code}" "https://fedresurs.ru/main.42665f04ec161c36.js")
C2=$(curl -s -m 30 -A "$UA" -H "Referer: https://fedresurs.ru/" -o портал-runtime.js -w "%{http_code}" "https://fedresurs.ru/runtime.cb44e853a59c30c1.js")
echo "main2: HTTP $C1, $(wc -c < портал-main2.js) байт"
echo "runtime: HTTP $C2, $(wc -c < портал-runtime.js) байт"

echo "-- backend-маршруты в main2 --"
grep -oE 'backend/[a-zA-Z0-9/_-]+' портал-main2.js | sort | uniq -c | sort -rn | head -30
echo "-- message-слова в main2 --"
grep -oiE '(sfactmessages|bankruptmessages|publications|legal-cases|messages)[a-zA-Z-]*' портал-main2.js | sort | uniq -c | head -20
echo "-- ленивые чанки в runtime --"
grep -oE '[a-zA-Z0-9._-]+\.js' портал-runtime.js | sort -u | head -25

GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
C3=$(curl -s -m 30 -o persons-1.json -w "%{http_code}" \
  -H "Origin: https://fedresurs.ru" \
  -H "Referer: https://fedresurs.ru/entity/person/$GUID?code=$GUID" \
  -H "Accept: application/json, text/plain, */*" \
  -A "$UA" \
  "https://fedresurs.ru/backend/persons/$GUID")
echo "persons-1: HTTP $C3, $(wc -c < persons-1.json) байт"
echo "-- имена полей persons-1 --"
grep -oE '"[a-zA-Z]+":' persons-1.json | sort -u | head -50
echo "== 1240: конец =="
