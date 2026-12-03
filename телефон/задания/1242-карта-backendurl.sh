#!/data/data/com.termux/files/usr/bin/bash
# 1242: КАРТА backendUrl ИЗ MAIN2.
# 1241: у секций конфига фронтенда есть свойство backendUrl (легальный случай:
# backendUrl:{common:"legal-cases"}), базовый префикс API — "/backend", и в коде
# мелькнул s.searchUrl. Теперь вытягиваем ВСЕ фрагменты backendUrl из main2 —
# полная карта «секция сайта -> маршрут API», включая message-секции и поиск.
# Всё локально; в эхо — только фрагменты кода (без личных данных).
echo "== 1242: карта backendUrl =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все backendUrl-фрагменты --"
grep -oE '.{50}backendUrl.{110}' портал-main2.js | head -25

echo "-- контексты searchUrl --"
grep -oE '.{60}searchUrl.{80}' портал-main2.js | head -10

echo "-- окрестность константы /backend --"
grep -oE '.{90}"/backend".{100}' портал-main2.js | head -6
echo "== 1242: конец =="
