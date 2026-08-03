#!/usr/bin/env bash
#
# 01-install-waydroid.sh
#
# Ubuntu 24.04 (aarch64) 上に Waydroid をインストールする。
# 実行前に必ず 00-check-kernel-support.sh を実行し、binder対応を確認しておくこと。
#
# 参考:
#   - 公式インストール手順: curl -s https://repo.waydro.id | sudo bash -s <codename>
#   - Ubuntu 24.04 (noble) は universe リポジトリにも waydroid パッケージが存在する
#
# 使い方:
#   bash provisioning/01-install-waydroid.sh
#
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[NG]${NC} $1"; }

if [ "$(id -u)" -eq 0 ]; then
    err "このスクリプトはrootで直接実行せず、一般ユーザーで実行してください（内部でsudoを使います）"
    exit 1
fi

echo "=== 1. 必要パッケージのインストール ==="
sudo apt update
sudo apt install -y curl ca-certificates lxc-utils

echo ""
echo "=== 2. Waydroidリポジトリの追加 ==="
CODENAME="$(lsb_release -sc 2>/dev/null || true)"
if [ -z "$CODENAME" ]; then
    CODENAME="$(grep -oP '(?<=VERSION_CODENAME=).*' /etc/os-release | tr -d '"')"
fi
echo "検出されたOSコードネーム: ${CODENAME:-不明}"

if [ -z "$CODENAME" ]; then
    err "OSコードネームを自動検出できませんでした。手動で確認し、以下を実行してください:"
    echo "    curl -s https://repo.waydro.id | sudo bash -s <codename>"
    exit 1
fi

curl -s https://repo.waydro.id | sudo bash -s "$CODENAME"

echo ""
echo "=== 3. Waydroid本体のインストール ==="
sudo apt update
sudo apt install -y waydroid

echo ""
echo "=== 4. インストール確認 ==="
if command -v waydroid >/dev/null 2>&1; then
    ok "waydroid コマンドがインストールされました: $(waydroid version 2>&1 | head -n1)"
else
    err "waydroid コマンドが見つかりません。インストールに失敗した可能性があります"
    exit 1
fi

echo ""
echo "=== 5. Wayland セッション確認 ==="
if [ "${XDG_SESSION_TYPE:-}" = "wayland" ]; then
    ok "Waylandセッションで実行中です"
else
    warn "現在のセッションタイプ: ${XDG_SESSION_TYPE:-不明}"
    warn "Waydroidはヘッドレスサーバー環境ではWaylandコンポジタ(weston等)を別途起動する必要があります"
    warn "→ 次のステップは docs/02-waydroid-verification.md の「ヘッドレス環境での起動」を参照してください"
fi

echo ""
echo "=== 次のステップ ==="
echo "1. Android コンテナを初期化する:"
echo "     sudo waydroid init"
echo "   ※ ここで binder driver 関連のエラーが出た場合は、"
echo "     docs/02-waydroid-verification.md のトラブルシューティングを参照してください"
echo ""
echo "2. セッションを開始する:"
echo "     sudo systemctl start waydroid-container"
echo "     weston &   # ヘッドレスの場合、仮想Waylandコンポジタが必要"
echo "     waydroid session start"
echo ""
echo "3. 動作確認:"
echo "     waydroid status"
echo ""
echo "結果は docs/progress.md に記録してください。"
