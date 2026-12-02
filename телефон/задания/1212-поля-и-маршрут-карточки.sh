#!/data/data/com.termux/files/usr/bin/bash
# 1212: ВСЕ ПОЛЯ ОТКЛИКА ПОИСКА + маршрут карточки.
# 1: контексты personCardPath из main.js/all.js — как строится адрес карточки.
# 2: все имена полей из проба-1207-2.json (отклик searchString по ФИО топ-1).
# 3: все имена полей из proba-kanal3.json (отклик limit=100) — включая вложенные объекты.
# 4: счётчики snils/address/birthDate в проба-1207-2.json.
# Всё локально, без сети. В эхо — только имена полей и код. Персональных данных нет. ~/ефрсб-разведка/
echo "== 1212: поля отклика и маршрут карточки =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: контексты personCardPath --"
grep -oE '.{30}personCardPath.{110}' main.js all.js 2>/dev/null | cut -c1-140 | head -6

echo "-- 2: все поля проба-1207-2 --"
grep -oE '"[a-zA-Z]+":' проба-1207-2.json | sort -u | tr '\n' ' '
echo ""
echo "-- 3: все поля proba-kanal3 --"
grep -oE '"[a-zA-Z]+":' proba-kanal3.json | sort -u | tr '\n' ' '
echo ""
echo "-- 4: счётчики в проба-1207-2 --"
for k in snils address birthDate; do
  N=$(grep -o "$k" проба-1207-2.json | wc -l)
  echo "$k: $N"
done
echo "== 1212: конец =="
