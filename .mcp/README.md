# MCP サーバ設定ガイド

このディレクトリには、Claude DesktopでMCPサーバを利用するための設定ファイルが含まれています。

## セットアップ手順

### 1. 環境変数の設定

`.env.example`をコピーして`.env`ファイルを作成し、実際の値を設定してください：

```bash
cp .env.example .env
```

### 2. Claude Desktop設定

以下の設定ファイルをClaude Desktopの設定ディレクトリにコピーしてください：

**macOSの場合:**
```bash
cp claude_desktop_config.json ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

**Windowsの場合:**
```bash
copy claude_desktop_config.json %APPDATA%\Claude\claude_desktop_config.json
```

### 3. 必要なMCPサーバのインストール

以下のコマンドでMCPサーバをインストールします：

```bash
# uvのインストール（まだの場合）
curl -LsSf https://astral.sh/uv/install.sh | sh

# MCPサーバのインストール
uvx install aws-mcp
uvx install terraform-mcp  
uvx install dbt-mcp
```

### 4. Claude Desktopの再起動

設定を反映するためにClaude Desktopを再起動してください。

## 利用可能なMCPサーバ

### AWS MCP Server
- AWS リソースの管理
- CloudFormation統合
- セキュリティベストプラクティス

### Terraform MCP Server  
- Terraform Registry統合
- インフラ設定とセキュリティスキャン
- IaCのベストプラクティス

### dbt MCP Server
- dbtプロジェクトの統合
- メタデータとlineage管理
- セマンティックレイヤー統合

## トラブルシューティング

### ログの確認

**macOS:**
```bash
tail -f ~/Library/Logs/Claude/mcp*.log
```

**Windows:**
```bash
type %APPDATA%\Claude\logs\mcp*.log
```

### よくある問題

1. **環境変数が読み込まれない**
   - `.env`ファイルのパスが正しいか確認
   - ファイルの権限を確認

2. **MCPサーバが起動しない**
   - uvxがインストールされているか確認
   - 必要なMCPサーバがインストールされているか確認

3. **認証エラー**
   - dbt Cloud、AWS、Snowflakeの認証情報を確認
   - トークンの権限が適切か確認