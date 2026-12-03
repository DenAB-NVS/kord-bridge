#!/data/data/com.termux/files/usr/bin/bash
# 1261: GET-ВЫЗОВЫ С PARAMS-ОБЪЕКТАМИ В ЧАНКАХ СЕКЦИЙ.
# 1260: sfact/bankruptcy в портале только в конфиге; поиск — не
# backtick-шаблон, а обычный get(url,{params}) — прошлый grep его
# не цеплял. Эталон: biddings-поиск работает (200 за bankruptGuid).
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1261: get-вызовы с params =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все http.get в 7447 (sfactmessages) --"
grep -oE '\.get\([^)]{0,140}' чанк-7447.js 2>/dev/null | head -20

echo "-- контексты params в 7447 --"
grep -oE '.{60}params:.{100}' чанк-7447.js 2>/dev/null | head -8

echo "-- все http.get в 8841 (bankruptcy-messages) --"
grep -oE '\.get\([^)]{0,140}' чанк-8841.js 2>/dev/null | head -20

echo "-- контексты params в 8841 --"
grep -oE '.{60}params:.{100}' чанк-8841.js 2>/dev/null | head -8

echo "-- biddings-чанк (эталон рабочего поиска) --"
ls *2985* *bidd* 2>/dev/null | head -4
for F in $(ls *2985*.js *bidd*.js 2>/dev/null | head -2); do
  echo "== файл: $F"
  grep -oE '\.get\([^)]{0,140}' "$F" 2>/dev/null | head -20
  grep -oE '.{60}params:.{100}' "$F" 2>/dev/null | head -8
done

echo "-- bankruptGuid во всех чанках --"
grep -c 'bankruptGuid' чанк-*.js *2985*.js *bidd*.js 2>/dev/null | grep -v ':0'
echo "== 1261: конец =="
