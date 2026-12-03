#!/data/data/com.termux/files/usr/bin/bash
# 1292: САМЫЕ ГОРЯЧИЕ v5 — ИЗ ТАРЕГТ-ПОЛНЫЙ (последний скоринг, 1224).
# Ранжирование по баллу зрелости (1200): возраст процедуры
# 540+ дн = +30 / 270+ дн = +20 / новее = +10; ИНН = +10; Москва +20 / МО +10.
# таргет-полный.csv: балл;регион;дата;возраст;guid;inn;snils;birthdate;birthplace;address.
# ФИО — из реструктуризации.csv по guid. Ссылка — таргет-ссылки.txt по guid,
# запас — рассмотрение по инн. Файл в проводник + копия в разведке.
# В эхо — только счётчики и баллы. Без ФИО, ИНН, СНИЛС, адресов, ссылок.
echo "== 1292: самые горячие v5 =="

W="$HOME/ефрсб-разведка"
M="$HOME/storage/shared/kord-работа"
FULL="$W/таргет-полный.csv"
RESTR="$W/реструктуризации.csv"
LNK1="$W/таргет-ссылки.txt"
RASSM="$W/горячие-рассмотрение.csv"
OUT="$M/самые-горячие.txt"

[ -f "$FULL" ] || { echo "нет таргет-полный"; exit 1; }

{
  echo "САМЫЕ ГОРЯЧИЕ — профиль срочного выкупа, 52 таргета — $(date '+%d.%m.%Y %H:%M')"
  echo "балл: зрелость 540+дн=30 / 270+дн=20 / новее=10 + ИНН 10 + Москва 20 / МО 10"
  echo
  N=0
  while IFS=';' read -r BAL REG DT AGE G INN SN BD BP AD; do
    [ -z "$BAL" ] && continue
    N=$((N+1))
    FIO=$(awk -F';' -v K="$G" '$1==K {print $2; exit}' "$RESTR" 2>/dev/null)
    LNK=""
    if [ -f "$LNK1" ]; then
      LNK=$(grep -F "$G" "$LNK1" | head -1 | grep -oE 'https?://[^[:space:];"]+' | head -1)
    fi
    if [ -z "$LNK" ] && [ -n "$INN" ] && [ -f "$RASSM" ]; then
      LNK=$(awk -F';' -v K="$INN" '$7==K {print $9; exit}' "$RASSM")
    fi
    echo "$N. балл $BAL | $REG | процедура с $DT | зрелость $AGE дн"
    echo "   ${FIO:-ФИО-нет}"
    echo "   ИНН: ${INN:-нет}; СНИЛС: ${SN:-нет}; д.р.: ${BD:-нет}"
    [ -n "$AD" ] && echo "   адрес: $AD"
    echo "   Ссылка: ${LNK:-не найдена}"
  done < <(sort -t';' -k1,1rn "$FULL")
} > "$OUT"

cp "$OUT" "$W/самые-горячие.txt" 2>/dev/null

SZ=$(wc -c < "$OUT")
SHA=$(sha256sum "$OUT" | cut -c1-16)
echo "файл: самые-горячие.txt (v5, из таргет-полный) перезаписан"
echo "позиций: $(grep -cE '^[0-9]+\. балл' "$OUT"); со ссылкой: $(grep -c '   Ссылка: http' "$OUT"); с адресом: $(grep -c '   адрес:' "$OUT"); байт: $SZ; sha256:$SHA"
echo "баллы топ-15: $(grep -oE '^[0-9]+\. балл [0-9]+' "$OUT" | head -15 | awk '{printf "%s ", $3}')"
echo "== 1292: конец =="
