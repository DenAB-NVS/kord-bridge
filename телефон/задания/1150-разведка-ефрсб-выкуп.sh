#!/data/data/com.termux/files/usr/bin/bash
# 1150: РАЗВЕДКА ОБРАТНОГО МАРШРУТА (ЕФРСБ) для срочного выкупа.
# Вопрос: что рука видит в реестре должников без браузера, только curl.
# Только чтение. В дом ничего не пишет. Артефакты разведки: ~/ефрсб-разведка/.
# Откат: rm -rf ~/ефрсб-разведка — и следа нет.
echo "== 1150: разведка ЕФРСБ (выкуп, обратный маршрут) =="

W="$HOME/ефрсб-разведка"
mkdir -p "$W"; cd "$W" || exit 1
UA="Mozilla/5.0 (Android 11; Termux)"

echo "--- 1. связь ---"
for U in "https://bankrot.fedresurs.ru/bankrupts" "https://bankrot.fedresurs.ru/messages" "https://bankrot.fedresurs.ru"; do
  C=$(curl -s -o /dev/null -w '%{http_code}' -m 45 -A "$UA" "$U" 2>/dev/null)
  echo "$U -> HTTP ${C:-нет ответа}"
done

echo "--- 2. страница должников ---"
curl -s -m 90 -A "$UA" -o reestr.html "https://bankrot.fedresurs.ru/bankrupts"
if [ -s reestr.html ]; then
  echo "reestr.html: $(wc -c < reestr.html) байт"
else
  echo "reestr.html пуст — реестр не отдал страницу"
fi

sed 's/<[^>]*>/\n/g' reestr.html | sed 's/&nbsp;/ /g' | grep -v '^[[:space:]]*$' > tekst.txt
echo "tekst.txt: $(wc -l < tekst.txt) строк"

echo "--- 3. вскрытие ---"
echo "строк СНИЛС: $(grep -c 'СНИЛС' tekst.txt)"
echo "ИНН физлиц (12 цифр): $(awk '/^ИНН [0-9]+$/ && length($2)==12' tekst.txt | wc -l)"
for S in "Реализация имущества" "Реструктуризация долгов" "Производство по делу завершено" "Внесудебное банкротство"; do
  echo "«$S»: $(grep -c "$S" tekst.txt)"
done

echo "--- 4. физлица: выборка ФИО + ИНН (до 25) ---"
awk '{b4=b3; b3=b2; b2=b1; b1=$0}
/^ИНН [0-9]+$/ && length($2)==12 {n++; print n ") " b4 " — ИНН " $2; if (n>=25) exit}' tekst.txt

echo "--- 5. сырье для отладки: 13 строк вокруг первого СНИЛС ---"
L=$(grep -n 'СНИЛС' tekst.txt | head -1 | cut -d: -f1)
if [ -n "$L" ]; then
  sed -n "$((L-6)),$((L+6))p" tekst.txt
else
  echo "СНИЛС не найден в тексте"
fi

echo "--- 6. сообщения (намерения о банкротстве) ---"
curl -s -m 90 -A "$UA" -o soobscheniya.html "https://bankrot.fedresurs.ru/messages"
echo "soobscheniya.html: $(wc -c < soobscheniya.html) байт"
sed 's/<[^>]*>/\n/g' soobscheniya.html | grep -v '^[[:space:]]*$' | head -40

echo "== 1150: конец =="
