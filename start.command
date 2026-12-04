#!/bin/bash
# iGateX: Finder でダブルクリックすると起動します（Node.js が必要）
cd "$(dirname "$0")" || exit 1
# ダウンロードしたファイルに付く「隔離」属性を外す（初回の警告対策）
xattr -dr com.apple.quarantine . 2>/dev/null
# Finder経由だと PATH が短いので、Node.js の一般的な場所を足す（Homebrew / 公式インストーラ / nvm）
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v node >/dev/null 2>&1; then
  [ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh" >/dev/null 2>&1
fi
if ! command -v node >/dev/null 2>&1; then
  echo "Node.js が見つかりません。https://nodejs.org/ から LTS 版をインストールしてください。"
  read -r -p "Enter で閉じます"
  exit 1
fi
exec node igatex.js --open --keep-awake
