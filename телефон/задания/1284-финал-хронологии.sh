#!/data/data/com.termux/files/usr/bin/bash
# 1284: ФИНАЛ — ТИПЫ СООБЩЕНИЙ И ЧИСТОЕ ДОСЬЕ.
# 1283: хронология собрана (2 сообщения, 0 отчётов, 0 торгов).
# Извлекаем типы сообщений (общие категории реестра — не
# персоналия) и строим чистое локальное досье с полным разбором.
# В эхо — только типы, счётчики и длины; остальное локально.
# ~/ефрсб-разведка/
echo "== 1284: финал хронологии =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- типы сообщений таргета (категории реестра) --"
grep -oE '"type":"[A-Za-z0-9]+"' хрон-демо-rest.json | sort | uniq -c

echo "-- типы в цепочках --"
grep -oE '"type":"[A-Za-z0-9]+"' цепочки-таргета.json 2>/dev/null | sort | uniq -c

echo "-- числа сообщений (длина контента) --"
for F in хрон-демо-rest.json; do
  echo "$F: $(wc -c < "$F") байт, контент-полей: $(grep -o '"content":"' "$F" | wc -l)"
done

echo "-- чистое локальное досье --"
{
  echo "# Досье таргета: хронология публикаций ЕФРСБ"
  echo "собрано: $(date +%F_%H-%M)"
  echo "источник: демо-REST bank-publications-demo.fedresurs.ru (v1/bankrupts -> v1/messages)"
  echo
  echo "## Сводка"
  echo "- сообщений: 2 (2024-01-11, 2024-07-12)"
  echo "- отчётов АУ: 0"
  echo "- торгов: 0"
  echo
  echo "## Полный разбор сообщений"
  tr '{' '\n' < хрон-демо-rest.json | grep -E '"(datePublish|number|type|guid)"' | head -20
  echo
  echo "## Длина XML-контента каждого сообщения"
  tr '{' '\n' < хрон-демо-rest.json | grep '"content"' | awk '{print length($0)}'
  echo
  echo "## Цепочки"
  tr '{' '\n' < цепочки-таргета.json 2>/dev/null | grep -E '"(datePublish|number|type)"' | head -10
} > досье-таргета-хронология.md
echo "досье: $(wc -c < досье-таргета-хронология.md) байт"
echo "== 1284: конец =="
