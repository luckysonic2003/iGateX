#!/bin/bash
# iGateX のインストーラー (iGateX-x.xx.dmg) を作ります。Finder でダブルクリックしてください（Node.js とインターネット接続が必要）
cd "$(dirname "$0")" || exit 1
xattr -dr com.apple.quarantine . 2>/dev/null
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v node >/dev/null 2>&1; then [ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh" >/dev/null 2>&1; fi
fail() { echo; echo "$1"; read -r -p "Enter で閉じます"; exit 1; }
command -v node >/dev/null 2>&1 || fail "Node.js が見つかりません。https://nodejs.org/ から LTS 版をインストールしてください。"
command -v npm >/dev/null 2>&1 || fail "npm が見つかりません。Node.js を入れ直してください。"

echo "[1/2] 部品を取得しています (初回は数分かかります)..."
npm install --no-audit --no-fund || fail "部品の取得に失敗しました。インターネット接続を確認して、もう一度開いてください。"

echo "[2/2] インストーラーを作っています..."
rm -rf dist-installer
if ! npx --no-install electron-builder --mac dmg --publish never; then
  echo "署名なしの設定でもう一度試します..."
  rm -rf dist-installer
  CSC_IDENTITY_AUTO_DISCOVERY=false npx --no-install electron-builder --mac dmg --publish never -c.mac.identity=null \
    || fail "インストーラーの作成に失敗しました。上の表示を、そのまま教えてください。"
fi
DMG=$(ls dist-installer/*.dmg 2>/dev/null | head -1)
[ -n "$DMG" ] || fail "dmg が見つかりません。"
xattr -cr "$DMG" 2>/dev/null
echo
echo "できました: $(pwd)/$DMG"
echo "dmg を開いて、iGateX を「アプリケーション」へドラッグしてください。"
open dist-installer
read -r -p "Enter で閉じます"
