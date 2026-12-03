#!/data/data/com.termux/files/usr/bin/bash
# 1268: ЗНАЧЕНИЯ BACKENDURL ИЗ КОНФИГА + ПАРАМЕТРЫ ЛЕНТЫ ПУБЛИКАЦИЙ.
# 1267: карточка человека зовёт persons.backendUrl.common
# c подсущностями /main, /bankruptcy, /publications (HttpParams
# fromObject), /publications-from-bankrupt-publisher и др.
# Ищем литералы конфига по всем js на диске (пчанки + чанки
# 8847/8841/7447/2985/5856) и разбираем параметры ленты.
# В эхо — только URL/код; личных данных нет.
# ~/ефрсб-разведка/
echo "== 1268: конфиг backendUrl + параметры ленты =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- секция persons в пчанках --"
grep -ohE 'persons:\{[^}]{0,150}' пчанк-*.js 2>/dev/null | head -5

echo "-- все backendUrl-литералы по всем js --"
grep -ohE 'backendUrl:\{common:"[^"]+"' *.js 2>/dev/null | sort -u | head -15

echo "-- секции sfactmessages/bankruptmessages --"
grep -ohE '(sfactmessages|bankruptmessages):\{[^}]{0,120}' *.js 2>/dev/null | sort -u | head -6

echo "-- контекст присвоения persons.backendUrl --"
grep -ohE 'persons[.:][^;,]{0,100}backendUrl[^;]{0,60}' *.js 2>/dev/null | sort -u | head -8

echo "-- параметры fromObject ленты публикаций --"
grep -ohE '"(offset|limit|[a-zA-Z]*[Dd]ate[a-zA-Z]*|searchString|guid)"' пчанк-*.js 2>/dev/null | sort -u | head -15

echo "-- контекст вызова publications (первые 150 симв.) --"
grep -oE '.{60}publications",\{params' пчанк-*.js 2>/dev/null | head -3
grep -oE 'fromObject[=:][^;]{0,120}' пчанк-*.js 2>/dev/null | head -6
echo "== 1268: конец =="
