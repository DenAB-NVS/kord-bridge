#!/data/data/com.termux/files/usr/bin/bash
# 1204: итоги темы выкуп — опись результатов и обезличенный скоринг в kord-vykup
# Латинские переменные (урок 1203). Личные данные (ФИО, ИНН) в git не идут.
W="$HOME/ефрсб-разведка"
SH="$HOME/storage/shared/kord-работа"
V="$HOME/kord-vykup"
TS=$(date +%Y-%m-%d_%H-%M-%S)
mkdir -p "$V/итоги"
{
  echo "# Опись результатов — $TS"
  echo ""
  echo "## ~/ефрсб-разведка"
  ls -la "$W" 2>/dev/null | grep -v '^total'
  echo ""
  echo "## Зеркало ~/storage/shared/kord-работа"
  ls -la "$SH" 2>/dev/null | grep -v '^total'
  echo ""
  echo "## Строки в листах"
  for f in база-должников.csv кандидаты-свежие.csv горячие.csv реструктуризации.csv таргет-скоринг.csv; do
    [ -f "$W/$f" ] && echo "- $f: $(wc -l < "$W/$f") строк"
  done
} > "$V/итоги/опись-результатов.md"
[ -s "$W/таргет-скоринг.csv" ] && cp -u "$W/таргет-скоринг.csv" "$V/итоги/таргет-скоринг.csv"
cd "$V" || exit 1
git add -A >/dev/null 2>&1
git commit -m "итоги темы: опись и скоринг ($TS)" >/dev/null 2>&1
git push "https://x-access-token:$(cat ~/kord-token-denab)@github.com/DenAB-NVS/kord-vykup.git" main >/dev/null 2>&1
PUSH=$?
{
  echo "# Задание 1204 — итоги темы в kord-vykup"
  echo ""
  echo "- пуш: exit $PUSH (0 = успешно)"
  echo "- последний коммит vykup: $(git log --oneline -1)"
  echo ""
  echo "## Листы на телефоне"
  for f in "$W"/*.csv; do [ -f "$f" ] && echo "- $(basename "$f"): $(wc -l < "$f") строк"; done
  echo ""
  echo "## Топ-5 скоринга (балл;регион;дата;возраст)"
  head -5 "$V/итоги/таргет-скоринг.csv" 2>/dev/null | cut -d';' -f1,2,3,4
} > "$HOME/kord-echo/эхо/${TS}-задание-1204.md"
