#!/data/data/com.termux/files/usr/bin/bash
# 1216: ПОСЛЕДНИЙ ГРЕП КОНФИГА ПОРТАЛА.
# 1: контексты FedresursUrl — рядом лежит объект путей.
# 2: все вхождения PersonCard.
# 3: все вхождения SfactMessage.
# Всё локально, без сети. В эхо — только код. ~/ефрсб-разведка/
echo "== 1216: конфиг портала =="

W="$HOME/ефрсб-разведка"
cd "$W" || exit 1

echo "-- 1: контексты FedresursUrl --"
grep -ohE '.{40}FedresursUrl.{100}' main.js all.js common.js chunk18.js 2>/dev/null | cut -c1-140 | sort -u | head -4

echo "-- 2: все вхождения PersonCard --"
grep -ohE 'PersonCard.{1,50}' main.js all.js common.js chunk18.js 2>/dev/null | sort -u | head -6

echo "-- 3: все вхождения SfactMessage --"
grep -ohE 'SfactMessage.{1,50}' main.js all.js common.js chunk18.js 2>/dev/null | sort -u | head -4
echo "== 1216: конец =="
