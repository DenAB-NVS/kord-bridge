#!/data/data/com.termux/files/usr/bin/bash
# 1259: ШИРОКИЙ КОНТЕКСТ КОНФИГА ЛЕНТ В БАНКРОТ-MAIN.JS.
# 1258: sfactmessages/news/bankrupts под /backend/ — все 404, хотя
# prsnbankrupts работает. Значит у лент другой родитель или префикс —
# срезали контекст узко. Расширяем в 4 раза и сравниваем с рабочим.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1259: широкий контекст конфига =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- широкий контекст NewsBankrot/SfactMessage --"
grep -oE '.{250}NewsBankrot.{300}' банкрот-main.js | head -2

echo "-- широкий контекст prsnbankrupts (рабочий маршрут) --"
grep -oE '.{150}prsnbankrupts.{200}' банкрот-main.js | head -4

echo "-- все домены fedresurs в бандле --"
grep -oE '"https?://[a-z.-]*fedresurs[a-z.-]*[^"]*"' банкрот-main.js | sort -u | head -15

echo "-- объекты вида *Path --"
grep -oE '"[A-Za-z]+Path":\{' банкрот-main.js | sort -u | head -15
echo "== 1259: конец =="
