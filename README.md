# MCP統合開発環境

MCPサーバを活用したSnowflake + dbt + AWS + Terraformの効率的な開発環境です。

## 🎯 概要

このプロジェクトは、Model Context Protocol (MCP) サーバを使用して、データエンジニアリングワークフローにAIアシスタントを統合した開発環境を提供します。

### 主な特徴

#### 基本MCPサーバ
- **AWS MCP Server**: AWS リソース管理とインフラ操作
- **Terraform MCP Server**: インフラ設定とセキュリティスキャン
- **dbt MCP Server**: データモデルとlineage管理

#### 拡張MCPサーバ
- **Puppeteer**: Webスクレイピング、UI自動化
- **Slack**: チーム コミュニケーション自動化
- **GitHub**: コード管理、Issue/PR操作
- **PostgreSQL**: リレーショナルデータベース操作
- **Google Drive**: クラウドファイル管理
- **FileSystem**: ローカルファイル操作
- **SQLite**: 軽量データベース操作

#### その他
- **統合CI/CD**: GitHub Actionsによる自動化
- **セキュリティ**: Checkovによるセキュリティスキャン

## 🏗️ アーキテクチャ

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Claude AI     │◄──►│   MCP Servers   │◄──►│  Infrastructure │
│   Assistant     │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │  Development    │
                    │  Environment    │
                    └─────────────────┘
                              │
                    ┌─────────────────────────────────┐
                    │                                 │
            ┌───────▼────────┐              ┌────────▼────────┐
            │   Terraform    │              │      dbt        │
            │ Infrastructure │              │ Data Pipeline   │
            └────────────────┘              └─────────────────┘
                    │                              │
                    ▼                              ▼
            ┌───────────────┐              ┌─────────────────┐
            │     AWS       │              │   Snowflake     │
            │   Resources   │              │  Data Warehouse │
            └───────────────┘              └─────────────────┘
```

## 🚀 クイックスタート

### 前提条件

- Python 3.11+
- AWS CLI（設定済み）
- Terraform 1.6+
- Claude Desktop
- Snowflakeアカウント

### 1. セットアップ

```bash
# リポジトリをクローン
git clone <your-repo-url>
cd dev-project

# 基本MCPサーバのセットアップ
./scripts/integrated-workflow.sh setup dev

# 拡張MCPサーバのセットアップ
./scripts/setup-extended-mcp.sh --all
```

### 2. 環境変数の設定

```bash
# MCP設定用の環境変数
cd .mcp
cp .env.example .env
# .envファイルを編集して実際の値を設定

# Terraform変数
cd ../terraform
cp terraform.tfvars.example terraform.tfvars
# terraform.tfvarsファイルを編集

# dbtプロファイル設定
cd ../dbt
cp profiles.yml.example ~/.dbt/profiles.yml
# profiles.ymlファイルを編集
```

### 3. Claude Desktop設定

```bash
# MCP設定をClaude Desktopにコピー
cp .mcp/claude_desktop_config.json ~/Library/Application\ Support/Claude/claude_desktop_config.json

# Claude Desktopを再起動
```

### 4. デプロイ

```bash
# 開発環境にデプロイ
./scripts/integrated-workflow.sh deploy dev
```

## 📁 プロジェクト構造

```
dev-project/
├── .github/
│   ├── workflows/          # GitHub Actions ワークフロー
│   └── dependabot.yml      # 依存関係更新設定
├── .mcp/
│   ├── claude_desktop_config.json  # Claude Desktop設定
│   ├── .env.example        # 環境変数テンプレート
│   └── README.md           # MCP設定ガイド
├── terraform/
│   ├── aws-main.tf         # AWS リソース定義
│   ├── snowflake-integration.tf  # Snowflake統合
│   ├── terraform.tfvars.example   # 変数テンプレート
│   └── .pre-commit-config.yaml    # Pre-commit設定
├── dbt/
│   ├── models/             # dbtモデル
│   │   ├── staging/        # ステージングレイヤー
│   │   ├── intermediate/   # 中間レイヤー
│   │   └── marts/          # マートレイヤー
│   ├── dbt_project.yml     # dbtプロジェクト設定
│   ├── profiles.yml.example # dbt接続設定テンプレート
│   └── packages.yml        # dbt依存関係
├── scripts/
│   ├── setup-aws-mcp.sh    # AWS MCP セットアップ
│   ├── setup-terraform-mcp.sh  # Terraform MCP セットアップ
│   ├── setup-dbt-mcp.sh    # dbt MCP セットアップ
│   ├── integrated-workflow.sh  # 統合ワークフロー
│   └── mcp-workflow.md     # MCP活用ガイド
└── docs/
    └── (ドキュメント)
```

## 🔧 使用方法

### コマンドライン操作

```bash
# 統合ワークフロー
./scripts/integrated-workflow.sh [コマンド] [環境]

# 使用例
./scripts/integrated-workflow.sh deploy dev     # 開発環境デプロイ
./scripts/integrated-workflow.sh test staging  # ステージング環境テスト
./scripts/integrated-workflow.sh docs prod     # 本番環境ドキュメント生成
```

### AI アシスタント活用

Claude Desktopで以下のようなリクエストが可能：

#### AWS操作
```
「S3バケットの一覧を取得して、dbt用のバケットの使用量を確認してください」
「新しいIAMロールを作成して、最小権限の原則に従って設定してください」
```

#### Terraform操作
```
「現在のTerraformの状態を確認して、リソースの依存関係を教えてください」
「セキュリティグループの設定をCheckovでスキャンしてください」
```

#### dbt操作
```
「dbtモデルの実行計画を生成して、データリネージを確認してください」
「新しい顧客セグメント分析用のマートテーブルを作成してください」
```

#### 拡張MCPサーバ活用
```
「PuppeteerでGoogleを開いてスクリーンショットを撮ってください」
「Slackの#generalチャンネルにデプロイ完了を報告してください」
「GitHubで新しいIssueを作成してバグレポートを記録してください」
「PostgreSQLでユーザーテーブルのレコード数を確認してください」
「Google Driveでプロジェクトフォルダを作成してください」
```

## 🧪 テストとCI/CD

### ローカルテスト

```bash
# Terraformテスト
cd terraform
terraform validate
checkov -d . --framework terraform

# dbtテスト
cd dbt
dbt debug
dbt test

# 統合テスト
./scripts/integrated-workflow.sh test dev
```

### CI/CD パイプライン

- **プルリクエスト**: 自動テストと検証
- **mainブランチ**: 自動デプロイ（ステージング/本番）
- **セキュリティスキャン**: Checkovによる自動スキャン
- **依存関係更新**: Dependabotによる自動更新

## 📊 監視とロギング

### メトリクス

- dbt実行時間とステータス
- Terraformリソース使用状況
- Snowflakeクエリパフォーマンス

### ログ

```bash
# dbtログ
tail -f ~/.dbt/logs/dbt.log

# Claude Desktop MCPログ（Mac）
tail -f ~/Library/Logs/Claude/mcp*.log

# Terraformログ
export TF_LOG=DEBUG
terraform plan
```

## 🔒 セキュリティ

### ベストプラクティス

- 最小権限の原則
- シークレットの環境変数管理
- 定期的なセキュリティスキャン
- アクセスログの監視

### セキュリティツール

- **Checkov**: Terraformセキュリティスキャン
- **AWS Config**: リソース設定監視
- **dbt Tests**: データ品質テスト

## 🆘 トラブルシューティング

### よくある問題

#### MCP接続エラー
```bash
# Claude Desktopログを確認
tail -f ~/Library/Logs/Claude/mcp*.log

# 環境変数を確認
cat .mcp/.env
```

#### Terraform エラー
```bash
# 状態確認
terraform show
terraform refresh

# プロバイダー更新
terraform init -upgrade
```

#### dbt 接続エラー
```bash
# 接続テスト
dbt debug

# プロファイル確認
cat ~/.dbt/profiles.yml
```

## 📚 ドキュメント

### セットアップガイド
- [詳細セットアップガイド](docs/SETUP_GUIDE.md)
- [拡張MCPサーバガイド](docs/EXTENDED_MCP_GUIDE.md)

### 活用ガイド
- [基本MCP活用ガイド](scripts/mcp-workflow.md)
- [拡張MCPサーバ活用例](docs/EXTENDED_MCP_GUIDE.md#実際の活用シナリオ)

### 技術仕様
- [Terraform設定](terraform/README.md)
- [dbt設定](dbt/README.md)
- [CI/CD設定](.github/workflows/README.md)

## 🤝 コントリビューション

1. フォークを作成
2. フィーチャーブランチを作成 (`git checkout -b feature/amazing-feature`)
3. 変更をコミット (`git commit -m 'Add amazing feature'`)
4. ブランチをプッシュ (`git push origin feature/amazing-feature`)
5. プルリクエストを作成

## 📝 ライセンス

このプロジェクトはMITライセンスの下で公開されています。

## 📞 サポート

問題やご質問がある場合は、GitHubのIssuesを作成してください。

---

**Happy Coding with AI! 🚀✨**