#!/data/data/com.termux/files/usr/bin/bash
# 1270: РАЗВЕДКА GUID КАРТОЧКИ ЧЕЛОВЕКА ПО ВСЕМ ЛОКАЛЬНЫМ ФАЙЛАМ.
# 1269: guid не нашёлся по шаблону ссылки persons/<guid> в
# txt/json/md. Ищем шире: guid-шаблон во всех файлах, ключ
# "guid" в JSON, контексты person — всё с маскировкой <GUID>.
# В эхо — имена файлов и замаскированные фрагменты; значения
# guid и личные данные не печатаются.
# ~/ефрсб-разведка/
echo "== 1270: разведка guid =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- файлы в каталоге (имена и размеры) --"
ls -la | awk '{print $5, $9}' | head -40

echo "-- в каких файлах есть guid-шаблон --"
grep -lE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' * 2>/dev/null

echo "-- сколько уникальных guid-подобных строк (без значений) --"
grep -ohE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' * 2>/dev/null | sort -u | wc -l

echo "-- контекст ключа guid (замаскировано) --"
grep -ohE '"guid"[^,}]{0,45}' * 2>/dev/null | sed -E 's/[0-9a-f]{8}-[0-9a-f-]{27}/<GUID>/g' | sort -u | head -10

echo "-- контексты person-ссылок (замаскировано) --"
grep -ohE 'person[s]?[/"=:][^"}]{0,50}' * 2>/dev/null | sed -E 's/[0-9a-f]{8}-[0-9a-f-]{27}/<GUID>/g' | sort -u | head -15

echo "-- контексты id в JSON-ответах поиска (замаскировано) --"
grep -ohE '"(id|personId|personGuid)"[^,}]{0,45}' *.json 2>/dev/null | sed -E 's/[0-9a-f]{8}-[0-9a-f-]{27}/<GUID>/g' | sort -u | head -10
echo "== 1270: конец =="
