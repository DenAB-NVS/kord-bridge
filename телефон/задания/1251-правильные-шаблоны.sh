#!/data/data/com.termux/files/usr/bin/bash
# 1251: ПРАВИЛЬНЫЕ ШАБЛОНЫ — BACKTICK-ВЫЗОВЫ И ПОДСТАНОВКИ.
# 1250: все grep пусты — там были двойные кавычки, а код чанков использует
# шаблонные строки в обратных кавычках (как в 1249), и значения apiUrl
# подставляются из конфига. Перебираем правильно: контексты apiUrl/
# smCardBackendUrl, полные backtick-GET, маршрут persons-карточки в layout.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1251: правильные шаблоны =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- маршрут persons-карточки в layout --"
grep -oE 'persons".{250}' портал-layout.js | head -4

echo "-- контексты apiUrl в 8841 --"
grep -oE '.{50}apiUrl.{90}' чанк-8841.js | head -6

echo "-- контексты smCardBackendUrl в 7447 --"
grep -oE '.{50}smCardBackendUrl.{90}' чанк-7447.js | head -6

echo "-- полные backtick-GET в чанках лент --"
grep -ohE 'get\(`[^`]{3,140}`' чанк-8841.js чанк-7447.js 2>/dev/null | sort -u | head -25

echo "-- параметры поиска в чанках --"
grep -ohE '"(searchString|bankruptGuid|participantGuid|legalCaseGuid|messageType|dateStart|dateEnd|limit|offset)"' чанк-8841.js чанк-7447.js 2>/dev/null | sort | uniq -c | sort -rn | head -12
echo "== 1251: конец =="
