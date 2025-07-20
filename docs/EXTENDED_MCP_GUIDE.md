# 拡張MCPサーバ活用ガイド

このガイドでは、Puppeteer、Slack、GitHub、PostgreSQL等の拡張MCPサーバの設定と活用方法を説明します。

## 🎯 利用可能なMCPサーバ一覧

### 基本MCPサーバ
- **AWS MCP Server**: AWSリソース管理
- **Terraform MCP Server**: インフラ設定とセキュリティ
- **dbt MCP Server**: データパイプライン管理

### 拡張MCPサーバ
- **Puppeteer**: Webスクレイピング、UI自動化
- **Slack**: チーム コミュニケーション自動化
- **GitHub**: コード管理、Issue/PR操作
- **PostgreSQL**: リレーショナルデータベース操作
- **Google Drive**: クラウドファイル管理
- **FileSystem**: ローカルファイル操作
- **SQLite**: 軽量データベース操作

## 🔧 セットアップ手順

### 1. 拡張MCPサーバのインストール

```bash
# すべての拡張MCPサーバをインストール
./scripts/setup-extended-mcp.sh --all

# 特定のサーバのみインストール
./scripts/setup-extended-mcp.sh --puppeteer --slack --github

# インストール状況確認
./scripts/setup-extended-mcp.sh --check
```

### 2. 環境変数の設定

```bash
# 環境変数ファイルを作成
cp .mcp/.env.example .mcp/.env

# 環境変数を編集
nano .mcp/.env
```

### 3. Claude Desktop設定の更新

```bash
# 設定ファイルをClaude Desktopにコピー
cp .mcp/claude_desktop_config.json ~/Library/Application\ Support/Claude/

# Claude Desktopを再起動
```

## 📋 各MCPサーバの設定詳細

### 🎭 Puppeteer MCP Server

#### 機能
- Webページのスクレイピング
- 自動ブラウザ操作
- スクリーンショット撮影
- PDF生成
- フォーム自動入力

#### 設定
```bash
# Node.jsが必要（未インストールの場合）
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install --lts
```

#### 使用例
```
「GoogleでPythonについて検索してスクリーンショットを撮ってください」
「https://example.comをPDFに変換してください」
「指定したWebページの見出し一覧を取得してください」
```

### 💬 Slack MCP Server

#### 機能
- メッセージ送信
- チャンネル管理
- ユーザー情報取得
- ファイル共有
- 通知自動化

#### 設定
1. **Slackアプリの作成**
   ```
   https://api.slack.com/apps にアクセス
   → 「Create New App」をクリック
   → 「From scratch」を選択
   ```

2. **Bot Token Scopes設定**
   ```
   OAuth & Permissions → Scopes → Bot Token Scopes：
   - channels:read
   - chat:write
   - users:read
   - files:write
   ```

3. **環境変数設定**
   ```bash
   SLACK_BOT_TOKEN=xoxb-your-bot-token
   SLACK_APP_TOKEN=xapp-your-app-token
   SLACK_WORKSPACE_URL=https://your-workspace.slack.com
   ```

#### 使用例
```
「#generalチャンネルに今日のデプロイ完了を報告してください」
「Slackでチーム全体にアップデート通知を送信してください」
「特定のユーザーにダイレクトメッセージを送ってください」
```

### 🐙 GitHub MCP Server

#### 機能
- リポジトリ操作
- Issue管理
- Pull Request操作
- コード検索
- 統計情報取得

#### 設定
1. **Personal Access Token作成**
   ```
   https://github.com/settings/tokens にアクセス
   → 「Generate new token (classic)」をクリック
   ```

2. **必要なスコープ**
   ```
   ✅ repo (フルアクセス)
   ✅ read:user
   ✅ read:org
   ✅ workflow (GitHub Actions)
   ```

3. **環境変数設定**
   ```bash
   GITHUB_PERSONAL_ACCESS_TOKEN=ghp_your_token_here
   GITHUB_USERNAME=your_username
   GITHUB_DEFAULT_REPO=your-default-repo
   ```

#### 使用例
```
「新しいIssueを作成してバグレポートを記録してください」
「最新のPull Request一覧を取得してください」
「指定したリポジトリのコントリビューター統計を表示してください」
```

### 🗄️ PostgreSQL MCP Server

#### 機能
- SQLクエリ実行
- テーブル管理
- データベーススキーマ操作
- インデックス管理
- パフォーマンス分析

#### 設定
1. **PostgreSQLサーバーのセットアップ**
   ```bash
   # Homebrewでインストール（macOS）
   brew install postgresql
   
   # サービス開始
   brew services start postgresql
   
   # データベース作成
   createdb your_database
   ```

2. **環境変数設定**
   ```bash
   POSTGRES_CONNECTION_STRING=postgresql://user:password@localhost:5432/database
   POSTGRES_HOST=localhost
   POSTGRES_PORT=5432
   POSTGRES_DATABASE=your_database
   POSTGRES_USER=your_user
   POSTGRES_PASSWORD=your_password
   ```

#### 使用例
```
「PostgreSQLでユーザーテーブルを作成してください」
「売上データの月次集計クエリを実行してください」
「データベースのパフォーマンス統計を確認してください」
```

### ☁️ Google Drive MCP Server

#### 機能
- ファイル管理
- フォルダ操作
- 共有設定
- ファイル検索
- 権限管理

#### 設定
1. **Google Cloud Console設定**
   ```
   https://console.cloud.google.com/ にアクセス
   → プロジェクト作成
   → APIs & Services → Library → Google Drive API を有効化
   ```

2. **OAuth2認証情報作成**
   ```
   APIs & Services → Credentials → Create Credentials → OAuth client ID
   → Desktop application
   ```

3. **環境変数設定**
   ```bash
   GOOGLE_CLIENT_ID=your_client_id
   GOOGLE_CLIENT_SECRET=your_client_secret
   GOOGLE_REFRESH_TOKEN=your_refresh_token
   ```

#### 使用例
```
「Google Driveでプロジェクトフォルダを作成してください」
「最新のスプレッドシートファイルを検索してください」
「特定のフォルダを指定ユーザーと共有してください」
```

### 📁 FileSystem MCP Server

#### 機能
- ローカルファイル操作
- ディレクトリ管理
- ファイル検索
- 権限変更
- バックアップ操作

#### 設定
環境変数設定は不要です。プロジェクトルートディレクトリで動作します。

#### 使用例
```
「プロジェクト内のPythonファイル一覧を取得してください」
「特定のログファイルの最新10行を表示してください」
「設定ファイルのバックアップを作成してください」
```

### 🗃️ SQLite MCP Server

#### 機能
- SQLiteデータベース操作
- 軽量データ管理
- クエリ実行
- テーブル操作
- データインポート/エクスポート

#### 設定
```bash
# データディレクトリは自動作成されます
# データベースパス: ./data/app.db

SQLITE_DATABASE_PATH=/Users/iwashita/開発/ai_agent/dev-project/data/app.db
```

#### 使用例
```
「SQLiteでログデータ用のテーブルを作成してください」
「アプリケーションのユーザー統計を取得してください」
「CSVファイルをSQLiteテーブルにインポートしてください」
```

## 🎨 実際の活用シナリオ

### シナリオ1: CI/CDパイプライン自動化

```
1. GitHubで新しいPull Requestを作成
2. Terraformでインフラ変更をデプロイ
3. dbtでデータパイプラインをテスト
4. 結果をSlackでチームに通知
```

**Claude指示例:**
```
「GitHubでfeature/new-analyticsブランチのPull Requestを作成し、
Terraformでステージング環境にデプロイして、
dbtテストを実行した後、
結果を#data-teamチャンネルにSlackで報告してください」
```

### シナリオ2: データ分析レポート自動化

```
1. PostgreSQLから最新データを抽出
2. Pythonでデータ分析実行
3. 結果をGoogle Driveのスプレッドシートに保存
4. Slackでレポート完了を通知
```

**Claude指示例:**
```
「PostgreSQLから今月の売上データを取得し、
分析結果をGoogle Driveの月次レポートシートに保存して、
完了をSlackの#executivesチャンネルに報告してください」
```

### シナリオ3: Webサイト監視自動化

```
1. Puppeteerで重要なWebページを定期チェック
2. スクリーンショットを撮影
3. 異常を検知したらSlackでアラート
4. GitHubにIssueを自動作成
```

**Claude指示例:**
```
「Puppeteerでhttps://our-app.comのダッシュボードページを確認し、
エラーがある場合はスクリーンショットを撮って、
Slackでアラートを送信し、
GitHubに緊急Issueを作成してください」
```

### シナリオ4: ドキュメント管理自動化

```
1. dbtでデータドキュメントを生成
2. Terraformドキュメントを更新
3. GitHub READMEを自動更新
4. Google Driveの共有フォルダに同期
```

**Claude指示例:**
```
「dbt docsとTerraformドキュメントを最新化し、
GitHub READMEの設定セクションを更新して、
Google Driveのプロジェクトフォルダに同期してください」
```

## 🔧 トラブルシューティング

### よくある問題と解決方法

#### 1. Puppeteerエラー

**問題**: `Error: Failed to launch the browser process`
**解決方法**:
```bash
# Chromiumの依存関係をインストール
# Ubuntu/Debian
sudo apt-get install -y libglib2.0-0 libnss3 libatk-bridge2.0-0 libdrm2 libxcomposite1 libxdamage1 libxrandr2 libgbm1 libxss1 libasound2

# macOS
# 通常は追加インストール不要
```

#### 2. Slack認証エラー

**問題**: `Invalid auth token`
**解決方法**:
```bash
# トークンの確認
echo $SLACK_BOT_TOKEN

# アプリがワークスペースにインストールされているか確認
# Slack App管理画面 → Install App → Install to Workspace
```

#### 3. GitHub API制限エラー

**問題**: `API rate limit exceeded`
**解決方法**:
```bash
# Personal Access Tokenを使用（未認証より制限が緩い）
# 必要に応じてGitHub Appsを検討
```

#### 4. PostgreSQL接続エラー

**問題**: `Connection refused`
**解決方法**:
```bash
# PostgreSQLサービス状態確認
brew services list | grep postgresql

# サービス開始
brew services start postgresql

# 接続テスト
psql -h localhost -U your_user -d your_database
```

### ログ確認方法

```bash
# Claude Desktop MCPログ
tail -f ~/Library/Logs/Claude/mcp*.log

# 特定のMCPサーバのデバッグ
uvx run mcp-server-puppeteer --debug

# 環境変数確認
env | grep -E "(SLACK|GITHUB|POSTGRES|GOOGLE)"
```

## 📚 参考リンク

### 公式ドキュメント
- [MCP公式サイト](https://modelcontextprotocol.io/)
- [Anthropic MCP Servers](https://github.com/modelcontextprotocol/servers)
- [Claude Desktop MCP](https://docs.anthropic.com/en/docs/claude-code/mcp)

### 各サービスAPI
- [Slack API](https://api.slack.com/)
- [GitHub API](https://docs.github.com/en/rest)
- [Google Drive API](https://developers.google.com/drive/api)
- [Puppeteer Documentation](https://pptr.dev/)

### 開発リソース
- [MCP SDK TypeScript](https://github.com/modelcontextprotocol/typescript-sdk)
- [MCP SDK Python](https://github.com/modelcontextprotocol/python-sdk)

---

**AIの力で開発ワークフローを革新しましょう！** 🚀✨