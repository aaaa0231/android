# server/

フェーズ3以降で使用するセッション管理API用ディレクトリ。

想定する役割:
- Waydroidセッションの起動・停止をAPI経由で制御
- Cloudflare Tunnel経由でのアクセス制御と連携
- Node.js (Express等) での実装を想定

**現時点では未着手です。** まずは `provisioning/` でのWaydroid動作検証（フェーズ1・2）を優先してください。
