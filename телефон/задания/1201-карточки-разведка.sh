#!/data/data/com.termux/files/usr/bin/bash
# 1201: РАЗВЕДКА КАРТОЧЕК топ-3 таргетов — что видно в странице поиска по ИНН (стадия, даты, год рождения).
# Цель: уточнить семантику date в реестре (введение процедуры или последнее сообщение) и добыть данные для пакета знакомому.
# В эхо — размеры, счётчики ключевых слов и уникальные даты. ФИО и ИНН в эхо не попадают. ~/ефрсб-разведка/.
echo "== 1201: разведка карточек =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"

head -3 таргет-скоринг.csv | cut -d';' -f5 > топ-guid.txt
N=0
while IFS=';' read -r G F I K D; do
  grep -q "$G" топ-guid.txt || continue
  [ -z "$I" ] && continue
  N=$((N+1))
  C=$(curl -s -m 60 -b cookies.txt -A "$UA" -H "Accept: text/html,application/xhtml+xml" -H "Accept-Language: ru-RU,ru;q=0.9" -H "Referer: https://bankrot.fedresurs.ru/bankrupts" -o карта-$N.html -w '%{http_code}' "https://bankrot.fedresurs.ru/bankrupts?searchString=$I")
  echo "карта $N (дата записи ${D:0:10}): HTTP $C, $(wc -c < карта-$N.html) байт"
  sleep 3
done < реструктуризации.csv

for n in 1 2 3; do
  [ -s карта-$n.html ] || continue
  echo "-- карта $n --"
  echo "Реструктуризация: $(grep -c 'еструктуризаци' карта-$n.html); Реализация имущества: $(grep -c 'еализация имуществ' карта-$n.html)"
  echo "birthDate: $(grep -c 'birthDate' карта-$n.html); дата рождения: $(grep -c 'ата рождения' карта-$n.html)"
  echo "bankruptGuid в HTML: $(grep -c 'bankruptGuid' карта-$n.html)"
  echo "уникальные даты: $(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' карта-$n.html | sort -u | tr '\n' ' ' | cut -c1-200)"
done
echo "== 1201: конец =="
