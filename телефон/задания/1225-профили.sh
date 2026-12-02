#!/data/data/com.termux/files/usr/bin/bash
# 1225: ПРОФИЛИ ГОРЯЧИХ — ФИО И ПОСЛЕДНЕЕ СООБЩЕНИЕ.
# Джойн таргет-полный.csv (52 строки, без заголовка) с база-должников.csv (2000 строк)
# по guid: ФИО — поле 2, тип и дата самого свежего сообщения — поля 4-5.
# Результат — таргет-профили.csv, копия в ~/storage/shared/kord-работа/ для проводника.
# Файл личный — в эхо только счётчики. ~/ефрсб-разведка/
echo "== 1225: профили горячих =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

OUT=таргет-профили.csv
echo "балл;регион;дата;возраст;guid;фио;inn;snils;birthdate;birthplace;address;сообщение;дата-сообщения" > "$OUT"
N=0
F=0
while IFS=";" read -r ball region dt vozr guid inn snils bd bp ad; do
  N=$((N+1))
  MSG=$(grep -h "^$guid;" база-должников.csv | sort -t";" -k5,5r | head -1)
  FIO=$(echo "$MSG" | cut -d";" -f2)
  TIP=$(echo "$MSG" | cut -d";" -f4)
  DTE=$(echo "$MSG" | cut -d";" -f5)
  if [ -n "$FIO" ]; then F=$((F+1)); fi
  echo "$ball;$region;$dt;$vozr;$guid;$FIO;$inn;$snils;$bd;$bp;$ad;$TIP;$DTE" >> "$OUT"
done < таргет-полный.csv
cp "$OUT" ~/storage/shared/kord-работа/"$OUT"
echo "таргетов: $N, с ФИО: $F, без ФИО: $((N-F))"
echo "зеркало: $(wc -c < ~/storage/shared/kord-работа/"$OUT") байт"
echo "== 1225: конец =="
