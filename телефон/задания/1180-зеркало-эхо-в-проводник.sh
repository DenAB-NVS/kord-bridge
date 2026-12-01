#!/data/data/com.termux/files/usr/bin/bash
# 1180: ЗЕРКАЛО локальных эхо в проводник телефона: копия как .txt (открывается по тапу),
# автосинхронизация раз в минуту, автозапуск после перезагрузки (нужен Termux:Boot).
echo "== 1180: зеркало эхо в проводник =="

SH="$HOME/storage/shared/kord-эхо-локально"
mkdir -p "$SH"

sync_once() {
  for f in "$HOME"/kord-echo/локально/*.md; do
    [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"
  done
}

# 1) немедленная копия как .txt
sync_once
rm -f "$SH"/*.md 2>/dev/null && echo "старые .md удалены из общей памяти"
echo "--- файлы в проводнике (общая память) ---"
ls -l "$SH"

# 2) фоновый цикл автосинхронизации (убиваем старый, запускаем новый)
pkill -f "kord-эхо-локально" 2>/dev/null
nohup bash -c 'SH="$HOME/storage/shared/kord-эхо-локально"; while true; do mkdir -p "$SH"; for f in "$HOME"/kord-echo/локально/*.md; do [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"; done; sleep 60; done' >/dev/null 2>&1 &
echo "цикл автосинхронизации запущен: PID $!"

# 3) автозапуск после перезагрузки
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/kord-echo-mirror.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
nohup bash -c 'SH="$HOME/storage/shared/kord-эхо-локально"; while true; do mkdir -p "$SH"; for f in "$HOME"/kord-echo/локально/*.md; do [ -f "$f" ] && cp -u "$f" "$SH/$(basename "${f%.md}").txt"; done; sleep 60; done' >/dev/null 2>&1 &
EOF
chmod +x "$HOME/.termux/boot/kord-echo-mirror.sh"
echo "boot-скрипт установлен (сработает после перезагрузки, если стоит Termux:Boot)"

echo "== 1180: конец =="
