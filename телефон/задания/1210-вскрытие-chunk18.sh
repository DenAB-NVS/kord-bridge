#!/data/data/com.termux/files/usr/bin/bash
# 1210: ВСКРЫТИЕ CHUNK18 — модуль должников: карточные метки, API-коллекции, полный список маршрутов.
# Всё локально, без сети. В эхо — код, имена и счётчики. Персональных данных нет. ~/ефрсб-разведка/
echo "== 1210: вскрытие chunk18 =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: карточные метки в chunk18 --"
for s in "ата рождения" "СНИЛС" "муществ" "birthDate" "snils" "address"; do
  N=$(grep -o "$s" chunk18.js | wc -l)
  echo "$s: $N"
done

echo "-- 2: API-коллекции chunk18 --"
grep -oE 'url:"[a-zA-Z]+"' chunk18.js | sort -u | head -20

echo "-- 3: контексты searchString в chunk18 --"
grep -oE '.{40}searchString.{80}' chunk18.js | cut -c1-140 | sort -u | head -6

echo "-- 4: все маршруты main.js (полный список) --"
grep -oE '.{20}loadChildren.{85}' main.js | cut -c1-110 | sort -u | head -15
echo "== 1210: конец =="
