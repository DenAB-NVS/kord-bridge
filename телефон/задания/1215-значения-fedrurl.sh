#!/data/data/com.termux/files/usr/bin/bash
# 1215: ЗНАЧЕНИЯ fedrUrl И МАРШРУТОВ ПОРТАЛА.
# 1: значение fedrUrl — домен портала.
# 2: константы маршрутов (PersonCard, CompanyCard, SfactMessage, News).
# 3: все домены Федресурса в конфиге бандла.
# Всё локально, без сети. В эхо — только код и адреса. ~/ефрсб-разведка/
echo "== 1215: значения fedrUrl =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: значение fedrUrl --"
grep -ohE 'fedrUrl[=:].{1,60}' main.js all.js common.js chunk18.js 2>/dev/null | sort -u | head -3

echo "-- 2: маршруты fedrPath --"
grep -ohE '(PersonCard|CompanyCard|SfactMessage|News)[=:].{1,40}' main.js all.js common.js chunk18.js 2>/dev/null | sort -u | head -12

echo "-- 3: домены Федресурса в конфиге --"
grep -ohE 'https:[/][/][a-z.]*fedresurs[a-z.]*' main.js all.js common.js 2>/dev/null | sort -u | head -5
echo "== 1215: конец =="
