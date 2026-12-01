#!/data/data/com.termux/files/usr/bin/bash
# 1197: ПРОВЕРКА ЭТАПА 2 + ЗЕРКАЛО РАБОТЫ В ПРОВОДНИК.
# 1) счётчики и целостность артефактов (уверенность, что этап одолен);
# 2) новая видимая папка kord-работа с текущими CSV;
# 3) фоновая автосинхронизация раз в минуту + boot-скрипт; оживление старого зеркала эха.
echo "== 1197: зеркало работы =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1
SH="$HOME/storage/shared/kord-работа"
mkdir -p "$SH"

echo "--- 1. проверка этапа 2 ---"
echo "база-должников.csv: $(wc -l < база-должников.csv 2>/dev/null) строк (ожидаем 1200)"
echo "кандидаты-свежие.csv: $(wc -l < кандидаты-свежие.csv 2>/dev/null) строк (ожидаем 17)"
echo "горячие.csv: $(wc -l < горячие.csv 2>/dev/null) строк (ожидаем 11)"
echo "горячие-ссылки.txt: $(wc -l < горячие-ссылки.txt 2>/dev/null) строк (ожидаем 11)"
echo "дубликаты guid в базе: $(cut -d';' -f1 база-должников.csv 2>/dev/null | sort | uniq -d | wc -l) (ожидаем 0)"
echo "уникальных ИНН в базе: $(cut -d';' -f3 база-должников.csv 2>/dev/null | sort -u | wc -l)"
echo "горячие по статусам:"
cut -d';' -f4 горячие.csv 2>/dev/null | sort | uniq -c

echo "--- 2. копия в проводник (kord-работа) ---"
for f in база-должников.csv кандидаты-свежие.csv горячие.csv горячие-ранг.csv горячие-ссылки.txt; do
  [ -f "$f" ] && cp -u "$f" "$SH/$f"
done
ls -l "$SH"

echo "--- 3. фоновая автосинхронизация ---"
pkill -f 'shared/kord-работа' 2>/dev/null
nohup bash -c 'SH="$HOME/storage/shared/kord-работа"; W="$HOME/ефрсб-разведка"; while true; do mkdir -p "$SH"; for f in база-должников.csv кандидаты-свежие.csv горячие.csv горячие-ранг.csv горячие-ссылки.txt; do [ -f "$W/$f" ] && cp -u "$W/$f" "$SH/$f"; done; sleep 60; done' >/dev/null 2>&1 &
echo "цикл работы запущен: PID $!"
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/kord-work-mirror.sh" <<'BEOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
nohup bash -c 'SH="$HOME/storage/shared/kord-работа"; W="$HOME/ефрсб-разведка"; while true; do mkdir -p "$SH"; for f in база-должников.csv кандидаты-свежие.csv горячие.csv горячие-ранг.csv горячие-ссылки.txt; do [ -f "$W/$f" ] && cp -u "$W/$f" "$SH/$f"; done; sleep 60; done' >/dev/null 2>&1 &
BEOF
chmod +x "$HOME/.termux/boot/kord-work-mirror.sh"
echo "boot-скрипт положен (нужен Termux:Boot)"

echo "--- 4. старое зеркало эха ---"
if [ "$(pgrep -f 'shared/kord-эхо-локально' | wc -l)" = "0" ]; then
  nohup bash -c 'SH="$HOME/storage/shared/kord-эхо-локально"; while true; do mkdir -p "$SH"; for f in "$HOME"/kord-echo/локально/*.md; do [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"; done; sleep 60; done' >/dev/null 2>&1 &
  echo "старый цикл эха оживлён: PID $!"
else
  echo "старый цикл эха жив"
fi

echo "== 1197: конец =="
