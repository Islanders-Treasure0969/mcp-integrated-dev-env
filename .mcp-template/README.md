# MCP統合開発環境テンプレートシステム

このディレクトリには、MCP統合開発環境を他のプロジェクトで再利用するためのテンプレートシステムが含まれています。

## 🎯 概要

現在構築したMCP統合環境を基に、新しいプロジェクトで効率的に同様の環境を構築できるテンプレートシステムです。

### 特徴

- **プロジェクトタイプ別テンプレート**: データエンジニアリング、Web開発、データサイエンス、汎用開発
- **グローバル/プロジェクト固有設定の分離**: 効率的な設定管理
- **自動化スクリプト**: ワンコマンドでのプロジェクト作成
- **マルチプロジェクト管理**: プロジェクト間の切り替えと管理

## 📁 ディレクトリ構造

```
.mcp-template/
├── configs/                    # 共通設定
│   ├── global-mcp-config.json  # グローバルMCP設定
│   └── global-env-template     # グローバル環境変数テンプレート
├── templates/                  # プロジェクトタイプ別テンプレート
│   ├── data-engineering/       # データエンジニアリング用
│   ├── web-development/        # Web開発用
│   ├── data-science/           # データサイエンス用
│   └── general/                # 汎用開発用
├── generators/                 # 自動生成スクリプト
│   ├── bootstrap-project.sh    # 新規プロジェクト作成
│   ├── setup-global-mcp.sh     # グローバル設定管理
│   ├── mcp-project-manager.sh  # プロジェクト管理
│   └── generate-aliases.sh     # エイリアス生成
├── profiles/                   # 設定プロファイル（将来拡張用）
└── README.md                   # このファイル
```

## 🚀 クイックスタート

### 1. 新規プロジェクト作成

```bash
# データエンジニアリングプロジェクト
./generators/bootstrap-project.sh \
  --name my-analytics \
  --type data-engineering \
  --path ~/projects

# Web開発プロジェクト
./generators/bootstrap-project.sh \
  --name my-app \
  --type web-development \
  --path ~/projects \
  --port 3000

# データサイエンスプロジェクト  
./generators/bootstrap-project.sh \
  --name my-research \
  --type data-science \
  --path ~/projects \
  --jupyter-port 8888
```

### 2. グローバル設定セットアップ

```bash
# 初回セットアップ
./generators/setup-global-mcp.sh

# 既存設定をバックアップしてからセットアップ
./generators/setup-global-mcp.sh --backup

# 設定確認
./generators/setup-global-mcp.sh --check
```

### 3. プロジェクト管理

```bash
# プロジェクト一覧表示
./generators/mcp-project-manager.sh list

# プロジェクト切り替え
./generators/mcp-project-manager.sh switch my-analytics

# 現在の状況確認
./generators/mcp-project-manager.sh status
```

### 4. エイリアス設定

```bash
# エイリアス一覧表示
./generators/generate-aliases.sh

# zshにエイリアスをインストール
./generators/generate-aliases.sh --shell zsh --install
```

## 📊 プロジェクトタイプ別の特徴

### 🔧 データエンジニアリング

**含まれるMCPサーバ**: dbt, PostgreSQL, SQLite, Google Drive
**ディレクトリ構造**: terraform/, dbt/, .github/workflows/
**環境変数**: Snowflake, dbt Cloud, PostgreSQL, Google Drive

### 🌐 Web開発

**含まれるMCPサーバ**: Puppeteer, PostgreSQL, SQLite
**ディレクトリ構造**: src/, public/, tests/
**環境変数**: PostgreSQL, SQLite, Node.js設定

### 🧪 データサイエンス

**含まれるMCPサーバ**: PostgreSQL, SQLite, Google Drive, Puppeteer
**ディレクトリ構造**: notebooks/, data/, models/, reports/
**環境変数**: PostgreSQL, Google Drive, Jupyter設定

### 🔨 汎用開発

**含まれるMCPサーバ**: SQLite
**ディレクトリ構造**: 最小限
**環境変数**: SQLite, 基本設定のみ

## ⚙️ 設定管理戦略

### グローバル設定

```json
{
  "mcpServers": {
    "aws-mcp": "AWS リソース管理",
    "terraform-mcp": "インフラ設定",
    "github": "コード管理",
    "slack": "コミュニケーション",
    "puppeteer": "自動化",
    "filesystem": "ファイル操作"
  }
}
```

### プロジェクト固有設定

各プロジェクトタイプに応じて、必要なMCPサーバのみを含む軽量な設定。

## 🔄 ワークフロー例

### 新規プロジェクト開始

```bash
# 1. プロジェクト作成
./generators/bootstrap-project.sh --name analytics-v2 --type data-engineering --path ~/projects

# 2. プロジェクトに切り替え
./generators/mcp-project-manager.sh switch analytics-v2

# 3. 環境変数設定
nano ~/projects/analytics-v2/.mcp/.env

# 4. Claude Desktop再起動
claude-restart  # (エイリアス使用)
```

### プロジェクト間の切り替え

```bash
# 現在のプロジェクト確認
./generators/mcp-project-manager.sh status

# 別プロジェクトに切り替え
./generators/mcp-project-manager.sh switch web-app

# Claude Desktop再起動で設定反映
claude-restart
```

## 🛠️ カスタマイズ

### 新しいプロジェクトタイプの追加

1. `templates/` に新しいディレクトリを作成
2. `mcp-config.json` と `.env-template` を配置
3. `bootstrap-project.sh` にタイプを追加

### MCPサーバの追加

1. `configs/global-mcp-config.json` にサーバ定義を追加
2. 必要に応じてプロジェクト固有テンプレートにも追加
3. 環境変数テンプレートを更新

## 📚 関連ドキュメント

- [マルチプロジェクト活用ガイド](../docs/MULTI_PROJECT_GUIDE.md)
- [ベストプラクティス集](../docs/BEST_PRACTICES.md)
- [拡張MCPサーバガイド](../docs/EXTENDED_MCP_GUIDE.md)

## 🔧 トラブルシューティング

### よくある問題

1. **プロジェクト作成時のエラー**
   ```bash
   # パーミッション確認
   chmod +x generators/*.sh
   
   # 依存関係確認
   which jq uv
   ```

2. **MCP設定が反映されない**
   ```bash
   # Claude Desktop再起動
   claude-restart
   
   # 設定ファイル確認
   cat ~/.config/Claude/claude_desktop_config.json | jq .
   ```

3. **環境変数が読み込まれない**
   ```bash
   # ファイル存在確認
   ls -la .mcp/.env
   
   # パス確認
   ./generators/mcp-project-manager.sh status
   ```

## 🤝 コントリビューション

新しいテンプレートや改善案がある場合は、以下の形式でプルリクエストを作成してください：

1. 新しいプロジェクトタイプのテンプレート
2. MCPサーバの統合改善
3. 自動化スクリプトの機能拡張
4. ドキュメントの改善

---

**効率的なMCP統合開発環境をお楽しみください！** 🚀✨