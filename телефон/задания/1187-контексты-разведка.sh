#!/data/data/com.termux/files/usr/bin/bash
# 1187: ГЛУБОКАЯ РАЗВЕДКА: контексты вокруг sfact/dateTo/prsnbankrupts — как фронтенд строит URL API сообщений.
# В stdout — только код фронтенда (без персональных данных).
echo "== 1187: контексты =="
W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
TS=$(date +%F_%H-%M-%S)
OUT="$HOME/kord-echo/локально/ефрсб-контексты-$TS.md"

{
  echo "# Контексты sfact/дат/api ($TS)"
  echo
  echo "## 1. Как строится URL API (вокруг prsnbankrupts — рабочий эндпоинт)"
  grep -ohE '.{0,150}prsnbankrupts.{0,150}' main.js all.js chunk18.js 2>/dev/null | head -10
  echo
  echo "## 2. Контексты getLegalCases и referencebook"
  grep -ohE '.{0,120}getLegalCases.{0,120}' main.js all.js chunk18.js 2>/dev/null | head -6
  grep -ohE '.{0,120}referencebook.{0,120}' main.js all.js chunk18.js 2>/dev/null | head -6
  echo
  echo "## 3. Контексты sfact (регистронезависимо)"
  grep -ohiE '.{0,120}sfact.{0,120}' main.js all.js chunk18.js 2>/dev/null | head -15
  echo
  echo "## 4. Контексты dateTo (все вхождения)"
  grep -ohE '.{0,130}dateTo.{0,130}' main.js all.js chunk18.js 2>/dev/null | head -12
  echo
  echo "## 5. Контексты searchString"
  grep -ohE '.{0,120}searchString.{0,120}' main.js all.js chunk18.js 2>/dev/null | head -10
} > "$OUT"

echo "файл: $OUT"
sed -n '1,150p' "$OUT"
echo "== 1187: конец =="
