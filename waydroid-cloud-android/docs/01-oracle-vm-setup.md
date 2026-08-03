# 01. Oracle Cloud VM セットアップ手順

## 1. アカウント作成

1. https://cloud.oracle.com/free にアクセスしてアカウントを作成
2. クレジットカード（本人確認用、課金はされない前提だが上位プランへの意図しない移行に注意）を登録
3. **Home Region の選択に注意**: Always Free の Ampere A1 リソースは、選択した Home Region 内でのみ利用可能で、後から変更できません。日本からのアクセスなら Tokyo または Osaka リージョンが候補ですが、リージョンによっては Ampere A1 の空き容量がない場合があります。空きがない場合は Always Free 対象の別リージョンも検討してください。

## 2. インスタンス作成

1. コンソールで **Compute > Instances > Create Instance** に進む
2. **Image**: Canonical Ubuntu 24.04 Minimal (aarch64) を選択
3. **Shape**: `VM.Standard.A1.Flex` (Ampere / ARM-based) を選択
   - Always Free枠: 4 OCPU / 24GB RAM まで無料（1台 or 2台に分割可能）
   - 今回はまず1台にフルスペック割り当てを推奨（4 OCPU / 24GB RAM）
4. **SSH keys**: 新規に鍵ペアを生成しダウンロード、または既存の公開鍵を貼り付け
5. **Networking**: デフォルトVCNでOK。パブリックIPを割り当てる設定にする
6. 作成後、インスタンス詳細ページで **Public IP アドレス** を確認

## 3. セキュリティルール（重要）

デフォルトではSSH(22番)のみ開放されています。今後のフェーズで以下も開放が必要になります（今の時点ではメモのみ、実際に開けるのはフェーズ3以降）。

- 22/tcp: SSH（フェーズ1から必要）
- 5901/tcp や 6080/tcp 等: VNC/noVNC（フェーズ3で必要、それまでは開けない）

**Ingress ルールの追加場所**: VCN > Security Lists（またはNetwork Security Groups）> Ingress Rules

## 4. SSH接続確認

```bash
chmod 400 ~/Downloads/ssh-key-*.key
ssh -i ~/Downloads/ssh-key-*.key ubuntu@<Public IP>
```

接続できたらフェーズ1の検証スクリプトに進みます（`docs/02-waydroid-verification.md`）。

## 既知の注意点（2026年時点）

- ARM (Ampere A1) の Always Free 容量は、リージョンによって「Out of Capacity」でインスタンス作成に失敗することがあります。時間帯を変えて再試行するか、別の対象リージョンを検討してください。
- Always Free の条件変更がアナウンスされることがあるため、契約前に公式ページ（cloud.oracle.com/free）で最新の割当を確認してください。
