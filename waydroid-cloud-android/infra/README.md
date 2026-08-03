# infra/

Oracle Cloud VM構築の自動化用ディレクトリ。

現状はコンソール操作での手動構築を前提にしています（`docs/01-oracle-vm-setup.md` 参照）。将来的にここへ以下を追加予定:

- OCI CLI を使ったインスタンス作成スクリプト
- Terraform（`oci` provider）による Infrastructure as Code 化

**現時点では未着手です。** まず手動でのVM作成とWaydroid検証（フェーズ1・2）を優先し、手順が固まってから自動化に着手します。
