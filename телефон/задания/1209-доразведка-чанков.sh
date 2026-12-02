#!/data/data/com.termux/files/usr/bin/bash
# 1209: ДОРАЗВЕДКА БЕЗ СЕТИ — где прячутся маршруты и чанк карточки.
# 1: все скрипты/стили из shell.html (свежая оболочка сайта).
# 2: карта чанков из runtime.js с числовыми ключами.
# 3: маршруты в одинарных кавычках из main.js.
# 4: контексты loadChildren из main.js — привязка маршрутов к номерам чанков.
# В эхо — только код и имена файлов. Персональных данных нет. ~/ефрсб-разведка/
echo "== 1209: доразведка без сети =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: скрипты и стили из shell.html --"
grep -oE 'src="[^"]+"|href="[^"]+"' shell.html | head -15

echo "-- 2: карта чанков (числовые ключи) --"
grep -oE '[0-9]+:"[a-zA-Z0-9._-]+"' runtime.js | head -25

echo "-- 3: маршруты в одинарных кавычках --"
grep -oE "path:'[^']{1,40}'" main.js | sort -u | head -25

echo "-- 4: контексты loadChildren --"
grep -oE '.{25}loadChildren.{110}' main.js | cut -c1-140 | sort -u | head -10

echo "-- 5: путь к чанкам в runtime.js --"
grep -oE '(static|js)/[a-zA-Z0-9._-]+' runtime.js | head -5
echo "== 1209: конец =="
