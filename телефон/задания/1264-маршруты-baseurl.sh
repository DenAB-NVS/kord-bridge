#!/data/data/com.termux/files/usr/bin/bash
# 1264: ВСЕ МАРШРУТЫ ПОСЛЕ baseUrl В ЧАНКАХ БАНКРОТ-САЙТА.
# 1263: 20 чанков скачаны; пять упоминают bankrupts (7,8,17,18,22);
# вызовы строятся как this.baseUrl+"/маршрут". Собираем полную
# карту маршрутов и присвоения baseUrl.
# Всё локально; в эхо — фрагменты кода. ~/ефрсб-разведка/
echo "== 1264: маршруты после baseUrl =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- маршруты после baseUrl (все чанки) --"
grep -ohE 'baseUrl\+"[^"]{2,60}"' бчанк-*.js 2>/dev/null | sort -u | head -30

echo "-- присвоения baseUrl --"
grep -ohE 'this\.baseUrl=[^,;]{5,80}' бчанк-*.js банкрот-main.js 2>/dev/null | sort -u | head -10

echo "-- все get-вызовы в чанках с bankrupts --"
grep -ohE '\.get\([^)]{0,120}' бчанк-7*.js бчанк-8*.js бчанк-17*.js бчанк-18*.js бчанк-22*.js 2>/dev/null | head -30

echo "-- контексты bankrupts/ в этих чанках --"
grep -ohE '"[^"]{0,30}bankrupts[^"]{0,40}"' бчанк-7*.js бчанк-8*.js бчанк-17*.js бчанк-18*.js бчанк-22*.js 2>/dev/null | sort -u | head -15
echo "== 1264: конец =="
