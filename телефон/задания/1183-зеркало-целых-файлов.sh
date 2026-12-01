#!/data/data/com.termux/files/usr/bin/bash
# 1183: ПЕРЕЗАПУСК зеркала в проводник: автосинхронизация целых локальных файлов (.оригинал.md включительно)
# + автозапуск после перезагрузки. На GitHub остаётся заглушка (данные в git не уходят).
echo "== 1183: зеркало с целыми файлами =="
SH="$HOME/storage/shared/kord-эхо-локально"
mkdir -p "$SH"

# немедленная синхронизация всех локальных файлов как .txt
for f in "$HOME"/kord-echo/локально/*.md; do
  [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"
done
echo "--- зеркало в проводнике ---"
ls -l "$SH"

# фоновый цикл автосинхронизации раз в минуту (старый убиваем, новый запускаем)
pkill -f "kord-эхо-локально" 2>/dev/null
nohup bash -c 'SH="$HOME/storage/shared/kord-эхо-локально"; while true; do mkdir -p "$SH"; for f in "$HOME"/kord-echo/локально/*.md; do [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"; done; sleep 60; done' >/dev/null 2>&1 &
echo "цикл автосинхронизации запущен: PID $!"

# автозапуск после перезагрузки
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/kord-echo-mirror.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
nohup bash -c 'SH="$HOME/storage/shared/kord-эхо-локально"; while true; do mkdir -p "$SH"; for f in "$HOME"/kord-echo/локально/*.md; do [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"; done; sleep 60; done' >/dev/null 2>&1 &
EOF
chmod +x "$HOME/.termux/boot/kord-echo-mirror.sh"
echo "boot-скрипт восстановлен (нужен Termux:Boot)"

echo "== 1183: конец =="
