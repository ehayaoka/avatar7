#!/bin/bash
# しゃべるキャラクター（18枚版） 起動用ファイル（ダブルクリックで起動）
cd "$(dirname "$0")" || exit 1
PORT=8766
URL="http://127.0.0.1:${PORT}/index.html"

open_browser() { open -a "Google Chrome" "$URL" 2>/dev/null || open "$URL"; }

if curl -s -o /dev/null --max-time 2 "$URL"; then
  echo "すでに起動しています。ブラウザを開きます。"
  open_browser
  exit 0
fi

echo "しゃべるキャラクターを起動します。"
echo "使っているあいだは、このウィンドウを閉じないでください。"
( for i in 1 2 3 4 5 6 7 8 9 10; do sleep 0.5; curl -s -o /dev/null --max-time 1 "$URL" && break; done; open_browser ) &

if [ -x /usr/bin/perl ]; then
  exec /usr/bin/perl server.pl "$PORT"
elif command -v python3 >/dev/null 2>&1; then
  exec python3 server.py "$PORT"
else
  echo "perl も python3 も見つからないため起動できません。"
  read -r -p "Enter キーで閉じます。"
fi
