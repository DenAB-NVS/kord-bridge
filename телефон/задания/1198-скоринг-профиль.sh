#!/data/data/com.termux/files/usr/bin/bash
# 1198: СКОРИНГ ПО ПРОФИЛЮ ВЫКУПА (матрица из СРОЧНЫЙ-ВЫКУП-ПРОФИЛЬ-v1).
# Вывод профиля: AssetsDisposal — для таргета на владельца поздно (торги управляющего) — это лист покупки на торгах;
# правильный таргет — реструктуризации (должник ещё владеет имуществом).
# Скоринг-минимум: свежесть (30/20/10) + ИНН (+10) + регион (Москва +20 / МО +10). Полный — после карточек и ФССП.
# Всё локально, ноль запросов к серверу. В эхо — баллы, регионы, даты; ФИО только в локальных файлах.
echo "== 1198: скоринг =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
D2=$(date +%F)
D7=$(date -d "7 days ago" +%F 2>/dev/null || date -v-7d +%F)
D11=$(date -d "11 days ago" +%F 2>/dev/null || date -v-11d +%F)

region() {
  if grep -q "$1" сб-москва-full.json 2>/dev/null; then echo "Москва"
  elif grep -q "$1" сб-мо-full.json 2>/dev/null; then echo "МО"
  else echo "?"
  fi
}

score() {
  S=0
  if [ "$1" \> "$D7" ] 2>/dev/null; then S=$((S+30))
  elif [ "$1" \> "$D11" ] 2>/dev/null; then S=$((S+20))
  else S=$((S+10))
  fi
  [ -n "$2" ] && S=$((S+10))
  case "$3" in Москва) S=$((S+20));; МО) S=$((S+10));; esac
  echo $S
}

echo "--- 1. таргет-лист: реструктуризации (владелец ещё у руля) ---"
awk -F';' '$4=="CitizenDebtRestructuring"' база-должников.csv > реструктуризации.csv
echo "реструктуризаций в базе: $(wc -l < реструктуризации.csv)"
echo "из них свежих за 14 дней: $(awk -F';' -v d1="$(date -d '14 days ago' +%F 2>/dev/null || date -v-14d +%F)" 'substr($5,1,10)>=d1' реструктуризации.csv | wc -l)"
: > таргет-скоринг.csv
while IFS=';' read -r G F I K D; do
  D10=${D:0:10}
  R=$(region "$G")
  S=$(score "$D10" "$I" "$R")
  echo "$S;$R;$D10;$G" >> таргет-скоринг.csv
done < реструктуризации.csv
sort -t';' -k1,1rn -o таргет-скоринг.csv таргет-скоринг.csv
echo "топ таргета (балл;регион;дата):"
head -5 таргет-скоринг.csv | cut -d';' -f1-3
echo "средний балл таргета: $(cut -d';' -f1 таргет-скоринг.csv | awk '{s+=$1}END{if(NR)print int(s/NR)}')"

echo "--- 2. лист торгов: реализация имущества (одиннадцатка) ---"
: > торги-скоринг.csv
while IFS=';' read -r G F I K D; do
  D10=${D:0:10}
  R=$(region "$G")
  S=$(score "$D10" "$I" "$R")
  echo "$S;$R;$D10;$G" >> торги-скоринг.csv
done < горячие.csv
sort -t';' -k1,1rn -o торги-скоринг.csv торги-скоринг.csv
echo "топ торгов (балл;регион;дата):"
head -5 торги-скоринг.csv | cut -d';' -f1-3

echo "--- 3. копия в проводник (kord-работа) ---"
SH="$HOME/storage/shared/kord-работа"
for f in таргет-скоринг.csv торги-скоринг.csv реструктуризации.csv; do
  [ -s "$f" ] && cp -u "$f" "$SH/$f"
done
ls -l "$SH" | tail -4
echo "== 1198: конец =="
