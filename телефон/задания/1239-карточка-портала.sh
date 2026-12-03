#!/data/data/com.termux/files/usr/bin/bash
# 1239: КАРТОЧКА ПОРТАЛА + МЕСТНЫЕ ТЕЛА PERSONS.
# 1238: на портале нет списковых message-эндпоинтов (404 по всем).
# Значит лента приходит иначе: либо внутри ответа persons (проверяем сырые
# тела от 1223), либо ленивыми чанками страницы карточки (пробуем открыть
# HTML карточки с полными заголовками браузера — index в 1228 брал 401 без
# Referer, карточка с правильной схемой не пробовалась).
# В эхо — имена полей, коды, размеры, имена файлов; тела локально. ~/ефрсб-разведка/
echo "== 1239: карточка портала =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- все местные json (хвост списка) --"
ls -laS *.json 2>/dev/null | tail -25

echo "-- ищем сырые тела persons от 1223 (по ИНН топ-1, только имена файлов) --"
INN=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f7)
PERS=$(grep -l "$INN" *.json 2>/dev/null | head -1)
if [ -n "$PERS" ]; then
  echo "найден: $PERS, $(wc -c < "$PERS") байт"
  echo "-- имена полей в нём --"
  grep -oE '"[a-zA-Z]+":' "$PERS" | sort -u | head -40
else
  echo "(сырых тел persons не найдено)"
fi

echo "-- проба HTML карточки топ-1 с браузерными заголовками --"
GUID=$(tail -n +2 таргет-профили.csv | head -1 | cut -d';' -f5)
UA="Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Safari/537.36"
C=$(curl -sL -m 45 -A "$UA" \
  -H "Accept: text/html,application/xhtml+xml" \
  -H "Accept-Language: ru-RU,ru;q=0.9" \
  -H "Referer: https://fedresurs.ru/" \
  -c jar2.txt -b jar2.txt \
  -o карточка.html -w "%{http_code}" \
  "https://fedresurs.ru/entity/person/$GUID?code=$GUID")
echo "карточка: HTTP $C, $(wc -c < карточка.html) байт"
echo "-- чанки в карточке --"
grep -oE '(src|href)="[^"]*\.js"' карточка.html 2>/dev/null | head -10
echo "== 1239: конец =="
