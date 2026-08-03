#!/usr/bin/env bash
#
# 00-check-kernel-support.sh
#
# Waydroidを動かす前に、ホストカーネルがbinder/binderfsに対応しているかを確認するスクリプト。
# Oracle Cloud Ampere A1 (ARM/aarch64) の標準Ubuntuイメージは、クラウド向け汎用カーネルのため
# binderモジュールを含んでいない可能性が高い。事前にこのスクリプトで確認してから
# provisioning/01-install-waydroid.sh に進むこと。
#
# 使い方:
#   bash provisioning/00-check-kernel-support.sh
#
set -uo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[NG]${NC} $1"; }

echo "=== システム情報 ==="
echo "アーキテクチャ: $(uname -m)"
echo "カーネルバージョン: $(uname -r)"
echo "OS: $(lsb_release -ds 2>/dev/null || cat /etc/os-release | grep PRETTY_NAME | cut -d= -f2)"
echo ""

RESULT_OK=true

echo "=== 1. binder_linux モジュールの存在確認 ==="
KVER="$(uname -r)"
if find "/lib/modules/${KVER}" -name 'binder_linux*' 2>/dev/null | grep -q .; then
    ok "binder_linux モジュールが見つかりました"
else
    warn "binder_linux モジュールが /lib/modules/${KVER} 内に見つかりません"
    warn "→ DKMSでのビルド、または binder 対応済みカーネル(linux-zen等)への切り替えが必要な可能性があります"
    RESULT_OK=false
fi
echo ""

echo "=== 2. カーネルにrust_binder / binderが組み込み(built-in)かどうか確認 ==="
if [ -f "/boot/config-${KVER}" ]; then
    CONFIG_FILE="/boot/config-${KVER}"
elif [ -f "/proc/config.gz" ]; then
    CONFIG_FILE="/tmp/config-extracted"
    zcat /proc/config.gz > "$CONFIG_FILE"
else
    CONFIG_FILE=""
fi

if [ -n "$CONFIG_FILE" ] && [ -f "$CONFIG_FILE" ]; then
    if grep -qE '^CONFIG_ANDROID_BINDER(_IPC)?=y' "$CONFIG_FILE"; then
        ok "binder はカーネルに組み込み(built-in)されています (CONFIG_ANDROID_BINDER=y)"
    elif grep -qE '^CONFIG_ANDROID_BINDER(_IPC)?=m' "$CONFIG_FILE"; then
        ok "binder はモジュール(module)としてビルドされています (CONFIG_ANDROID_BINDER=m)"
    else
        warn "カーネルコンフィグに CONFIG_ANDROID_BINDER の有効化が見当たりません"
        RESULT_OK=false
    fi
else
    warn "カーネルコンフィグファイルが見つからず自動確認できませんでした（手動確認が必要）"
fi
echo ""

echo "=== 3. binderfs マウント確認 ==="
if mount | grep -q binderfs; then
    ok "binderfs は既にマウントされています"
elif [ -d /dev/binderfs ]; then
    warn "/dev/binderfs ディレクトリは存在しますが、マウントはされていません"
else
    warn "/dev/binderfs が存在しません（waydroid init 実行時に自動作成される場合があります）"
fi
echo ""

echo "=== 4. PSI (Pressure Stall Information) の有効化確認 ==="
if [ -n "$CONFIG_FILE" ] && [ -f "$CONFIG_FILE" ]; then
    if grep -qE '^CONFIG_PSI=y' "$CONFIG_FILE"; then
        if grep -qE '^CONFIG_PSI_DEFAULT_DISABLED=y' "$CONFIG_FILE"; then
            warn "PSI は組み込まれていますが CONFIG_PSI_DEFAULT_DISABLED=y のため"
            warn "→ ブートパラメータに 'psi=1' の追加が必要です（/etc/default/grub の GRUB_CMDLINE_LINUX に追記）"
        else
            ok "PSI はデフォルトで有効になっています"
        fi
    else
        warn "CONFIG_PSI が有効になっていません。Waydroidの一部機能に影響する可能性があります"
    fi
fi
echo ""

echo "=== 5. LXC の利用可否確認 ==="
if command -v lxc-checkconfig >/dev/null 2>&1; then
    ok "lxc-checkconfig コマンドが利用可能です。以下で詳細確認できます:"
    echo "    sudo lxc-checkconfig"
else
    warn "lxc-checkconfig が見つかりません（後で 'sudo apt install lxc-utils' 等でインストール可能）"
fi
echo ""

echo "=== 総合判定 ==="
if $RESULT_OK; then
    ok "主要な項目はクリアしています。provisioning/01-install-waydroid.sh に進んでください"
else
    err "いくつかの項目で問題が見つかりました"
    echo ""
    echo "対処の選択肢:"
    echo "  1) binder_linux-dkms パッケージのインストールを試す"
    echo "     sudo apt update && sudo apt install linux-headers-\$(uname -r)"
    echo "     (Waydroid公式リポジトリ追加後) sudo apt install waydroid"
    echo "     → Waydroidインストーラ自身がDKMSでbinderモジュールをビルドしようとします"
    echo ""
    echo "  2) それでも失敗する場合、binder対応済みの代替カーネル導入を検討"
    echo "     (Ubuntu標準ではARM64向けのxanmod/zenカーネル提供が限定的なため要調査)"
    echo ""
    echo "  3) 詳細ログは 'waydroid log' や 'journalctl -u waydroid-container' で確認"
fi
echo ""
echo "この結果は docs/progress.md に記録することを推奨します。"
