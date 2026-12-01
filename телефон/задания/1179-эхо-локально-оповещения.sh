#!/data/data/com.termux/files/usr/bin/bash
# 1179: НОВЫЙ МЕХАНИЗМ эхо: содержимое ТОЛЬКО ЛОКАЛЬНО (локально/, вне git), в git — только оповещение.
# Переносит 4 битых симлинк-эхо (1172-1176) в локальную папку, в git оставляет оповещения.
echo "== 1179: эхо локально + оповещения =="
D="$HOME/kord-echo"
cd "$D" || exit 1
git pull --rebase origin main -q 2>/dev/null && echo "синхронизировано" || echo "pull: пропущен"

# 1) локальная папка, исключённая из git
mkdir -p "$D/локально"
grep -qx 'локально/' "$D/.gitignore" 2>/dev/null || echo 'локально/' >> "$D/.gitignore"

# 2) перенос 4 битых эхо: содержимое -> локально, в git -> оповещение
for f in 2026-12-01_01-49-05 2026-12-01_01-52-54 2026-12-01_01-55-59 2026-12-01_02-07-12; do
  p="эхо/$f.md"
  dst="локально/$f.md"
  if [ -e "$p" ]; then
    cp -L "$p" "$dst" && echo "содержимое сохранено локально: $dst"
  else
    found=$(find "$HOME" -maxdepth 6 -name "$f.md" -not -path "*/kord-echo/*" 2>/dev/null | head -1)
    if [ -n "$found" ]; then
      cp "$found" "$dst" && echo "восстановлено из: $found"
    else
      echo "ЦЕЛЬ НЕ НАЙДЕНА: $f"
    fi
  fi
  if [ -f "$dst" ]; then
    rm -f "$p"
    printf '# Эхо %s\nОПОВЕЩЕНИЕ: полное содержимое сохранено ТОЛЬКО ЛОКАЛЬНО — локально/%s.md (маска не нужна, в git не уходит).\n' "$f" "$f" > "$p"
    git add "$p"
  fi
done

git add .gitignore
git commit -m "1179: битые эхо -> локально + оповещения" -q && echo "коммит создан" || echo "коммитить нечего"
git push origin main -q && echo "отправлено" || { echo "push не прошёл"; git log --oneline -3; }

# 3) тест нового механизма на живом примере
ts=$(date +%F_%H-%M-%S)
printf '# Эхо-тест %s\nПроверка механизма: локально = содержимое, git = оповещение.\n' "$ts" > "локально/$ts.md"
printf '# Эхо %s\nОПОВЕЩЕНИЕ: полное содержимое сохранено ТОЛЬКО ЛОКАЛЬНО — локально/%s.md\n' "$ts" "$ts" > "эхо/$ts.md"
git add "эхо/$ts.md" && git commit -m "эхо $ts: только оповещение, содержимое локально" -q && git push origin main -q && echo "тест-оповещение отправлено"

# 4) проверки
echo "--- режим файлов в git (100644 = ок, 120000 = симлинк) ---"
git ls-files -s | grep -E "01-49-05|01-52-54|01-55-59|02-07-12" || echo "файлы не в индексе"
echo "--- git status (для локально/ должно быть пусто) ---"
git status --short | head -5
echo "--- диагностика writer'а: кто создаёт симлинки ---"
grep -rn "ln -s" "$HOME/kord-bridge" "$HOME/kordinaps-machine" 2>/dev/null | head -10
echo "--- клоны kord-echo на телефоне ---"
find "$HOME" -maxdepth 5 -type d -name "kord-echo" 2>/dev/null
echo "== 1179: конец =="
