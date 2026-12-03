#!/data/data/com.termux/files/usr/bin/bash
# 1265: ЧАНК СЕКЦИИ PERSONS ПОРТАЛА + ИНВЕНТАРЬ МАРШРУТОВ.
# 1264: карточка должника — на портале (/persons/<guid>, API
# /backend/persons/<guid> вскрыт в 1240). Лента — подсущность карточки
# (как у biddings: /<guid>/messages). Ищем чанк persons в layout
# и снимаем полный инвентарь API-строк по чанкам банкрота.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1265: чанк persons и инвентарь =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- контексты persons в портал-layout --"
grep -oE '.{40}persons.{160}' портал-layout.js 2>/dev/null | head -6

echo "-- ключевые слова API по чанкам банкрота --"
for KW in sfact legalcase message publication debtor; do
  echo "$KW: $(grep -l "$KW" бчанк-*.js 2>/dev/null | tr '\n' ' ')"
done

echo "-- инвентарь слэш-маршрутов в чанках --"
grep -ohE '"[a-z]+(/[a-z-{}$.]+){1,4}"' бчанк-*.js 2>/dev/null | sort | uniq -c | sort -rn | head -30
echo "== 1265: конец =="
