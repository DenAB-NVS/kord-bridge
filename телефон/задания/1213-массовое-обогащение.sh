#!/data/data/com.termux/files/usr/bin/bash
# 1213: МАССОВОЕ ОБОГАЩЕНИЕ КАРТОЧКАМИ из уже собранных полных JSON (Москва+МО).
# Извлекаем: guid, ФИО, ИНН, СНИЛС, адрес, управляющего. Всё локально, без сети.
# Результат: карточки-сырье.csv на телефоне. В эхо — только счётчики. ~/ефрсб-разведка/
echo "== 1213: массовое обогащение =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

: > карточки-сырье.csv
for SRC in сб-москва-full.json сб-мо-full.json; do
  [ -s "$SRC" ] || continue
  sed 's/"guid":"/\n"guid":"/g' "$SRC"
done | grep '^"guid"' | while IFS= read -r L; do
  G=$(printf '%s' "$L" | sed -n 's/^"guid":"\([^"]*\)".*/\1/p')
  F=$(printf '%s' "$L" | sed -n 's/.*"fio":"\([^"]*\)".*/\1/p')
  I=$(printf '%s' "$L" | sed -n 's/.*"inn":"\([^"]*\)".*/\1/p')
  S=$(printf '%s' "$L" | sed -n 's/.*"snils":"\([^"]*\)".*/\1/p')
  A=$(printf '%s' "$L" | sed -n 's/.*"address":"\([^"]*\)".*/\1/p')
  M=$(printf '%s' "$L" | sed -n 's/.*"arbitrManagerFio":"\([^"]*\)".*/\1/p')
  [ -n "$G" ] && echo "$G;$F;$I;$S;$A;$M"
done >> карточки-сырье.csv

echo "записей извлечено: $(wc -l < карточки-сырье.csv)"
echo "с СНИЛС: $(awk -F';' '$4!=""' карточки-сырье.csv | wc -l)"
echo "с адресом: $(awk -F';' '$5!=""' карточки-сырье.csv | wc -l)"
echo "с управляющим: $(awk -F';' '$6!=""' карточки-сырье.csv | wc -l)"
echo "таргетов из 52 с СНИЛС: $(awk -F';' 'NR==FNR{tg[$5]=1;next} ($1 in tg)&&($4!=""){n++} END{print n+0}' таргет-скоринг.csv карточки-сырье.csv)"
echo "таргетов из 52 с адресом: $(awk -F';' 'NR==FNR{tg[$5]=1;next} ($1 in tg)&&($5!=""){n++} END{print n+0}' таргет-скоринг.csv карточки-сырье.csv)"
echo "== 1213: конец =="
