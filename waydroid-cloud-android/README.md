# waydroid-cloud-android

クラウドVM上で実際のAndroid（Waydroid）を動かし、ブラウザからリモート操作できるようにするプロジェクト。

## 全体アーキテクチャ

```
[ブラウザ]
   ↓ HTTPS
[Cloudflare Tunnel]  … ゲートウェイ・SSL終端・DDoS対策
   ↓
[Oracle Cloud VM: Ampere A1 (ARM, Always Free枠)]
   ├─ Waydroid          … Androidコンテナ本体（LXC + binder）
   ├─ 画面配信サーバー    … noVNC (フェーズ3で WebRTC 化を検討)
   └─ セッション管理API   … 起動/停止、状態管理

[GitHub]
   ├─ このリポジトリ … コード・スクリプト・CI/CD
   └─ GitHub Actions … VMへの自動デプロイ
```

**重要な前提**
- GitHub Pages単体ではAndroidは動きません。GitHubはコード管理・CI/CDまでの役割です。
- 実行本体はOracle Cloud（Ampere A1, ARM, Always Free）のVM上で動きます。
- ARM上のWaydroidは公式に完全サポートされているわけではなく、カーネルのbinder/binderfs対応状況に依存して動作しないことがあります。フェーズ1の検証で必ず確認してください。

## ディレクトリ構成

| ディレクトリ | 役割 |
|---|---|
| `infra/` | Oracle Cloud VM構築手順・IaC（Terraform導入は将来検討、現状は手順書＋スクリプト） |
| `provisioning/` | Waydroidインストール・カーネル設定・binder有効化スクリプト |
| `streaming/` | noVNC / websockify のセットアップ設定 |
| `server/` | セッション管理API（Node.js） |
| `web/` | ブラウザ側の接続UI |
| `docs/` | 手順書・トラブルシューティング・検証ログ |
| `.github/workflows/` | CI/CD（VMへのデプロイ自動化） |

## 進め方（フェーズ）

- [ ] **フェーズ1: 検証** — Oracle Cloud VM作成 → SSH接続 → カーネルのbinder対応確認 → `waydroid init` が通るか確認
- [ ] **フェーズ2: ローカル動作確認** — VNC経由でAndroid画面が見えるか確認
- [ ] **フェーズ3: Web配信** — noVNCでブラウザから見えるようにする
- [ ] **フェーズ4: 公開** — Cloudflare Tunnelで安全に公開
- [ ] **フェーズ5: 自動化** — GitHub ActionsでCI/CD構築

進捗は `docs/progress.md` に検証結果を随時記録していきます。

## クイックスタート（フェーズ1）

1. Oracle CloudでAmpere A1インスタンスを作成する（手順は `docs/01-oracle-vm-setup.md` 参照）
2. VMにSSH接続する
3. 検証スクリプトを実行する

```bash
# VM上で実行
curl -fsSL https://raw.githubusercontent.com/<your-username>/waydroid-cloud-android/main/provisioning/00-check-kernel-support.sh | bash
```

もしくはリポジトリをcloneしてから実行:

```bash
git clone https://github.com/<your-username>/waydroid-cloud-android.git
cd waydroid-cloud-android
bash provisioning/00-check-kernel-support.sh
```

詳細は `docs/01-oracle-vm-setup.md` と `docs/02-waydroid-verification.md` を参照してください。

## ライセンス

MIT（`LICENSE` 参照）
