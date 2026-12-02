#!/data/data/com.termux/files/usr/bin/bash
# 1226: ДОСЬЕ В TXT — читаемый профиль для проводника.
# Читает таргет-профили.csv (13 колонок, с заголовком) и пишет таргет-досье.txt —
# блоками по таргету с подписями полей. Копия в ~/storage/shared/kord-работа/.
# Файл личный — в эхо только счётчики. ~/ефрсб-разведка/
echo "== 1226: досье в txt =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

OUT=таргет-досье.txt
N=0
while IFS=";" read -r ball region dt vozr guid fio inn snils bd bp ad tip dte; do
  N=$((N+1))
  BD=$(echo "$bd" | cut -c1-10)
  {
    echo "=== $N. $fio ($ball баллов) ==="
    echo "регион: $region | процедура с $dt ($vozr дн.)"
    echo "дата рождения: $BD"
    echo "место рождения: $bp"
    echo "адрес: $ad"
    echo "ИНН: $inn | СНИЛС: $snils"
    echo "последнее сообщение: $tip ($dte)"
    echo "guid: $guid"
    echo ""
  } >> "$OUT"
done < <(tail -n +2 таргет-профили.csv)
cp "$OUT" ~/storage/shared/kord-работа/"$OUT"
echo "таргетов в досье: $N"
echo "зеркало: $(wc -c < ~/storage/shared/kord-работа/"$OUT") байт"
echo "== 1226: конец =="
