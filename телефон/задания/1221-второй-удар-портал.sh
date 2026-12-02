#!/data/data/com.termux/files/usr/bin/bash
# 1221: ВТОРОЙ УДАР ПО /backend ПОРТАЛА — С РОДНЫМ REFERER.
# 1: прогрев страницы карточки — обновить куки.
# 2: API persons с Referer и Origin от портала, не от банкрот-поддомена.
# 3: скачивание main-бандла и греп backend-паттернов.
# В эхо — HTTP-коды, размеры, паттерны. ФИО, СНИЛС, ИНН, guid в эхо не попадают. ~/ефрсб-разведка/
echo "== 1221: второй удар по порталу =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
UA="Mozilla/5.0 (Linux; Android 11; Pixel 4) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36"
HH="-H Accept:application/json,text/plain,*/* -H Accept-Language:ru-RU,ru;q=0.9"

GUID=$(sort -t';' -k1,1nr таргет-скоринг.csv | head -1 | cut -d';' -f5)

echo "-- 1: прогрев страницы --"
C=$(curl -s -m 60 -c cookies.txt -b cookies.txt -A "$UA" -H "Accept: text/html" -o /dev/null -w '%{http_code}' "https://fedresurs.ru/persons/$GUID")
echo "прогрев: HTTP $C"

echo "-- 2: API с родным Referer --"
C=$(curl -s -m 60 -b cookies.txt -A "$UA" $HH -H "Referer: https://fedresurs.ru/persons/$GUID" -H "Origin: https://fedresurs.ru" -H "X-Requested-With: XMLHttpRequest" -o портал-проба-3.json -w '%{http_code}' "https://fedresurs.ru/backend/persons/$GUID")
echo "проба 3: HTTP $C, $(wc -c < портал-проба-3.json) байт"

echo "-- 3: main-бандл --"
B=$(grep -oE 'src="main\.[a-z0-9]+\.js"' портал-карта-1.html | grep -oE 'main\.[a-z0-9]+\.js')
C=$(curl -s -m 90 -A "$UA" -H "Referer: https://fedresurs.ru/" -o портал-main.js -w '%{http_code}' "https://fedresurs.ru/$B")
echo "бандл: HTTP $C, $(wc -c < портал-main.js) байт"
grep -ohE '"[a-z/]*backend[a-zA-Z/_-]*"|backend/persons[a-zA-Z/_-]*|sfactmessages[a-zA-Z/_-]*' портал-main.js 2>/dev/null | sort -u | head -12
echo "== 1221: конец =="
