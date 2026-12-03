#!/data/data/com.termux/files/usr/bin/bash
# 1250: ЗНАЧЕНИЯ APIURL И ПОИСКОВЫЕ ВЫЗОВЫ.
# 1249: чанки лент скачаны; в 8841 видны карточные вызовы
# (${apiUrl}/${i}, bankruptcy-message-docs/${i}); biddings: /lots,/main,/messages.
# Нужно: (1) значения apiUrl/smCardBackendUrl; (2) поисковые вызовы
# (searchString, params-объекты, limit/offset) — как ищется лента.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1250: apiUrl и поиск =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- значения apiUrl/smCardBackendUrl в чанках --"
grep -ohE '(apiUrl|smCardBackendUrl|cardBackendUrl)="[a-zA-Z0-9/_-]+"' чанк-8841.js чанк-7447.js 2>/dev/null | sort | uniq -c | sort -rn | head -12

echo "-- вхождения bankruptcy-messages в 8841 --"
grep -oE '.{70}bankruptcy-messages.{90}' чанк-8841.js 2>/dev/null | head -8

echo "-- searchString/params в 8841 --"
grep -oE '.{40}searchString.{80}' чанк-8841.js 2>/dev/null | head -6

echo "-- GET-вызовы с params в 8841 --"
grep -oE 'get\("[a-zA-Z0-9/_-]+"[^)]{0,90}' чанк-8841.js 2>/dev/null | sort -u | head -15

echo "-- GET-вызовы с params в 7447 --"
grep -oE 'get\("[a-zA-Z0-9/_-]+"[^)]{0,90}' чанк-7447.js 2>/dev/null | sort -u | head -15
echo "== 1250: конец =="
