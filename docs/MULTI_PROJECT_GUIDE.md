# マルチプロジェクト活用ガイド

このガイドでは、構築したMCP統合環境を複数のプロジェクトで効率的に活用する方法を説明します。

## 🎯 アプローチ比較

### 1. ハイブリッド構成（推奨）

```
グローバル設定（共通MCPサーバ）
├── AWS MCP Server
├── Terraform MCP Server  
├── GitHub MCP Server
├── Slack MCP Server
├── Puppeteer MCP Server
└── FileSystem MCP Server

プロジェクト固有設定
├── data-engineering/
│   ├── dbt MCP Server
│   ├── PostgreSQL MCP Server
│   └── Google Drive MCP Server
├── web-development/
│   ├── PostgreSQL MCP Server
│   └── SQLite MCP Server
└── data-science/
    ├── PostgreSQL MCP Server
    ├── SQLite MCP Server
    ├── Google Drive MCP Server
    └── Puppeteer MCP Server
```

### 2. グローバル設定のみ

**メリット**: 一度設定すれば全プロジェクトで使用可能
**デメリット**: プロジェクト固有の柔軟性が低い
**適用場面**: 同種のプロジェクトを多数扱う場合

### 3. プロジェクト固有設定のみ

**メリット**: 完全にプロジェクト独立、柔軟性が高い
**デメリット**: 設定の重複、管理コストが高い
**適用場面**: プロジェクト間の要件が大きく異なる場合

## 🚀 新規プロジェクト作成

### プロジェクトブートストラップ

```bash
# データエンジニアリングプロジェクト
./.mcp-template/generators/bootstrap-project.sh \
  --name analytics-platform \
  --type data-engineering \
  --path ~/projects \
  --company yourcompany \
  --team data-team

# Web開発プロジェクト
./.mcp-template/generators/bootstrap-project.sh \
  --name web-app \
  --type web-development \
  --path ~/projects \
  --port 3000

# データサイエンスプロジェクト
./.mcp-template/generators/bootstrap-project.sh \
  --name ml-research \
  --type data-science \
  --path ~/projects \
  --jupyter-port 8888
```

### プロジェクトタイプ別の特徴

#### 📊 データエンジニアリング
**含まれるMCPサーバ**: dbt, PostgreSQL, SQLite, Google Drive
**ディレクトリ構造**: terraform/, dbt/, .github/workflows/
**活用例**:
```
「dbtモデルを実行してデータパイプラインを確認してください」
「Terraformでインフラをデプロイして、PostgreSQLでデータ品質をチェックしてください」
```

#### 🌐 Web開発
**含まれるMCPサーバ**: Puppeteer, PostgreSQL, SQLite
**ディレクトリ構造**: src/, public/, tests/
**活用例**:
```
「Puppeteerでアプリケーションの自動テストを実行してください」
「データベースのマイグレーションを確認してください」
```

#### 🧪 データサイエンス
**含まれるMCPサーバ**: PostgreSQL, SQLite, Google Drive, Puppeteer
**ディレクトリ構造**: notebooks/, data/, models/, reports/
**活用例**:
```
「データセットを分析してサマリーを作成してください」
「Puppeteerで外部データを収集してください」
```

#### 🔧 汎用開発
**含まれるMCPサーバ**: SQLite
**ディレクトリ構造**: 最小限
**活用例**:
```
「プロジェクトのファイル構造を確認してください」
「SQLiteでデータを管理してください」
```

## 🔄 プロジェクト管理

### プロジェクト間の切り替え

```bash
# プロジェクト一覧表示
./.mcp-template/generators/mcp-project-manager.sh list

# 特定のプロジェクトに切り替え
./.mcp-template/generators/mcp-project-manager.sh switch analytics-platform

# 現在のプロジェクト状況確認
./.mcp-template/generators/mcp-project-manager.sh status
```

### プロジェクト設定の同期

```bash
# 新しいプロジェクトを自動検出して登録
./.mcp-template/generators/mcp-project-manager.sh sync

# グローバル設定も含めて同期
./.mcp-template/generators/mcp-project-manager.sh sync --global
```

## ⚙️ グローバル設定管理

### 初回セットアップ

```bash
# グローバルMCP設定をセットアップ
./.mcp-template/generators/setup-global-mcp.sh

# 既存設定をバックアップしてからセットアップ
./.mcp-template/generators/setup-global-mcp.sh --backup
```

### 設定の更新と管理

```bash
# 現在の設定確認
./.mcp-template/generators/setup-global-mcp.sh --check

# 既存設定を更新（新しいMCPサーバを追加）
./.mcp-template/generators/setup-global-mcp.sh --update

# バックアップから復元
./.mcp-template/generators/setup-global-mcp.sh --restore
```

## 📁 ディレクトリ構成例

### 推奨プロジェクト配置

```
~/projects/
├── analytics-platform/          # データエンジニアリング
│   ├── .mcp/
│   │   ├── claude_desktop_config.json
│   │   └── .env
│   ├── terraform/
│   ├── dbt/
│   └── README.md
├── web-app/                     # Web開発
│   ├── .mcp/
│   ├── src/
│   ├── public/
│   └── tests/
├── ml-research/                 # データサイエンス
│   ├── .mcp/
│   ├── notebooks/
│   ├── data/
│   └── models/
└── general-tools/               # 汎用開発
    ├── .mcp/
    └── scripts/

~/.config/mcp/                   # グローバル設定
├── .env                        # 全プロジェクト共通の環境変数
└── claude_desktop_config.json  # グローバルMCPサーバ設定

~/.mcp-projects.json            # プロジェクト管理レジストリ
```

## 🔧 環境変数管理

### グローバル環境変数（~/.config/mcp/.env）

```bash
# 全プロジェクト共通
GITHUB_PERSONAL_ACCESS_TOKEN=ghp_xxx
SLACK_BOT_TOKEN=xoxb-xxx
AWS_PROFILE=default
```

### プロジェクト固有環境変数（{project}/.mcp/.env）

```bash
# データエンジニアリング用
DBT_CLOUD_TOKEN=xxx
SNOWFLAKE_ACCOUNT=xxx
POSTGRES_CONNECTION_STRING=postgresql://...

# Web開発用  
NODE_ENV=development
DATABASE_URL=postgresql://...
JWT_SECRET=xxx
```

## 🎨 プロジェクト活用パターン

### パターン1: データパイプライン開発

```bash
# 1. データエンジニアリングプロジェクトに切り替え
mcp-project-manager.sh switch analytics-platform

# 2. Claude Desktopで統合開発
「Terraformでインフラをデプロイし、dbtでデータパイプラインを実行して、結果をSlackで報告してください」
```

### パターン2: マルチプロジェクト監視

```bash
# 複数プロジェクトの状況を確認
for project in analytics-platform web-app ml-research; do
  mcp-project-manager.sh switch $project
  # Claude Desktopで各プロジェクトの状況確認
done
```

### パターン3: チーム協力

```bash
# プロジェクトテンプレートを共有
git clone your-team/mcp-templates
cd mcp-templates

# チームメンバーが新規プロジェクトを作成
./bootstrap-project.sh --name team-project --type data-engineering --path ~/projects
```

## 🔒 セキュリティとベストプラクティス

### 環境変数管理

1. **グローバル vs プロジェクト固有の分離**
   ```bash
   # グローバル: チーム共通のAPI Key
   SLACK_BOT_TOKEN=xoxb-team-token
   
   # プロジェクト固有: 環境別のDB接続
   POSTGRES_CONNECTION_STRING=postgresql://dev-db/...
   ```

2. **機密情報の管理**
   ```bash
   # .gitignore に追加
   .mcp/.env
   .env
   *.env.local
   ```

### アクセス制御

1. **MCPサーバの権限制限**
   ```json
   {
     "postgres": {
       "args": ["--read-only", "--schema=public"]
     }
   }
   ```

2. **プロジェクト間の分離**
   ```bash
   # プロジェクト固有のファイルシステムアクセス
   "filesystem": {
     "args": ["mcp-server-filesystem", "/path/to/specific/project"]
   }
   ```

## 🧪 テストとデバッグ

### プロジェクト設定のテスト

```bash
# 設定の妥当性確認
./.mcp-template/generators/setup-global-mcp.sh --check

# プロジェクト切り替えのテスト
./.mcp-template/generators/mcp-project-manager.sh switch test-project --dry-run
```

### トラブルシューティング

#### よくある問題

1. **プロジェクト切り替え後にMCPサーバが認識されない**
   ```bash
   # Claude Desktopを再起動
   # 設定ファイルの構文確認
   cat ~/.config/Claude/claude_desktop_config.json | jq .
   ```

2. **環境変数が読み込まれない**
   ```bash
   # ファイルパスの確認
   ls -la {project}/.mcp/.env
   
   # 環境変数の確認
   cat {project}/.mcp/.env | grep -v '^#'
   ```

3. **プロジェクトが登録されない**
   ```bash
   # 手動で同期実行
   ./.mcp-template/generators/mcp-project-manager.sh sync
   
   # プロジェクト構造の確認
   find ~/projects -name ".mcp" -type d
   ```

## 📚 参考リンク

- [基本MCP活用ガイド](../scripts/mcp-workflow.md)
- [拡張MCPサーバガイド](EXTENDED_MCP_GUIDE.md)
- [詳細セットアップガイド](SETUP_GUIDE.md)

---

**効率的なマルチプロジェクト開発をお楽しみください！** 🚀✨