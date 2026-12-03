#!/data/data/com.termux/files/usr/bin/bash
# 1252: ПОСТРОИТЕЛЬ ЗАПРОСА ПОИСКА В 8841.
# 1251: карточный сервис = GET /backend/bankruptcy-messages/<guid>
# (путь с подстановкой — потому списковый ?bankruptGuid= и был 404);
# messageType в чанке 37 раз — форма поиска рядом. Ищем построитель
# запроса (params:) и маршрут persons-карточки в layout.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1252: построитель поиска =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- messageType-контексты в 8841 (форма поиска) --"
grep -oE '.{60}messageType.{100}' чанк-8841.js | head -8

echo "-- построители params в 8841 --"
grep -oE '.{80}params:.{100}' чанк-8841.js | head -8

echo "-- маршрут entity/person в layout --"
grep -oE '.{40}entity/person.{200}' портал-layout.js | head -4
echo "== 1252: конец =="
