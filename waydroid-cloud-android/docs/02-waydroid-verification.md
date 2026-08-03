# 02. Waydroid 動作検証手順（フェーズ1・2）

Oracle Cloud Ampere A1 (ARM/aarch64) 上でWaydroidを動かすための検証手順とトラブルシューティング。

## 前提

Ubuntu 24.04 の Linux 6.x カーネルは、多くの場合 `CONFIG_ANDROID_BINDER` が有効化された状態で配布されていますが、**クラウドプロバイダ提供のカスタムカーネルではこの限りではありません**。Oracle Cloud標準イメージのARM用カーネルがどうなっているかは実機確認が必須です。

## 手順

### ステップ1: カーネルのbinder対応確認

```bash
git clone https://github.com/<your-username>/waydroid-cloud-android.git
cd waydroid-cloud-android
bash provisioning/00-check-kernel-support.sh
```

結果が `[OK]` 中心であれば次に進みます。`[WARN]` や `[NG]` が出た場合は「よくあるエラーと対処」を参照してください。

### ステップ2: Waydroidインストール

```bash
bash provisioning/01-install-waydroid.sh
```

### ステップ3: ヘッドレス環境でのWayland準備

Oracle CloudのVMにはディスプレイがないため、仮想的なWaylandコンポジタが必要です。

```bash
sudo apt install -y weston
weston --backend=headless-backend.so --idle-time=0 &
```

### ステップ4: Android コンテナ初期化・起動

```bash
sudo waydroid init
sudo systemctl start waydroid-container
WAYLAND_DISPLAY=wayland-1 waydroid session start &
waydroid status
```

`waydroid status` で `Session: RUNNING` と `Container: RUNNING` が表示されれば成功です。

### ステップ5: 画面確認（VNC経由、フェーズ2）

まだWeb配信は組んでいないため、この段階ではSSHポートフォワーディング＋VNCで確認します。

```bash
# VM側
sudo apt install -y tigervnc-standalone-server
# weston の出力をVNC経由で見られるようにする方法は環境依存のため、
# 検証結果に応じて docs/progress.md に手順を追記していく
```

```bash
# ローカル側（Mac/Windows/Linux）
ssh -L 5901:localhost:5901 -i <SSH鍵> ubuntu@<VMのPublic IP>
# その後、VNCクライアントで localhost:5901 に接続
```

## よくあるエラーと対処

### `Failed to load binder driver` / `modprobe: FATAL: Module binder_linux not found`

原因: カーネルにbinderモジュールが含まれていない。

対処:
1. `sudo apt install linux-headers-$(uname -r)` でヘッダーをインストールし、DKMSでのビルドを試す
2. Waydroidインストーラがbinder_linux-dkmsパッケージを含む場合はそれを利用
3. それでも解決しない場合、binder対応済みの代替カーネル（例: linux-zen相当のARM版）の存在有無を調査する。ARM64向けにはx86_64ほど選択肢が多くない点に注意

### `psi=1` が必要と言われる場合

原因: `CONFIG_PSI_DEFAULT_DISABLED=y` になっている。

対処:
```bash
sudo nano /etc/default/grub
# GRUB_CMDLINE_LINUX="... psi=1" のように追記
sudo update-grub
sudo reboot
```
※ ARM環境ではGRUBではなく別のブートローダー（u-boot等）の場合があるため、Oracle Cloud VMのブート方式を事前に確認すること。

### Waylandセッションが見つからない（ヘッドレスサーバーのため）

原因: Waydroidはデスクトップ環境のWaylandセッションを前提としているため、GUIなしのサーバーでは工夫が必要。

対処: `weston --backend=headless-backend.so` で仮想Waylandコンポジタを起動してから `waydroid session start` を実行する。

## 検証結果の記録

このドキュメントで解決しなかった問題や、Oracle Cloud ARM環境特有の知見は `docs/progress.md` に随時追記してください。将来的にこのファイル自体も実際の検証結果を反映して更新します。
