# セットアップガイド

このガイドでは、MCP統合開発環境を一から構築する手順を詳しく説明します。

## 📋 前提条件チェックリスト

### 必要なソフトウェア

- [ ] **Python 3.11以上**
  ```bash
  python3 --version
  # Python 3.11.0 以上であることを確認
  ```

- [ ] **Node.js 18以上** (一部のツールで必要)
  ```bash
  node --version
  # v18.0.0 以上であることを確認
  ```

- [ ] **Git**
  ```bash
  git --version
  ```

- [ ] **AWS CLI**
  ```bash
  aws --version
  ```

- [ ] **Terraform**
  ```bash
  terraform version
  # Terraform v1.6.0 以上であることを確認
  ```

- [ ] **Claude Desktop**
  - [Claude Desktop](https://claude.ai/desktop)からダウンロード

### アカウント要件

- [ ] **AWSアカウント** (管理者権限)
- [ ] **Snowflakeアカウント** (ACCOUNTADMIN権限推奨)
- [ ] **dbt Cloudアカウント** (オプション)
- [ ] **GitHubアカウント** (CI/CD用)

## 🔧 ステップ1: 基本環境構築

### 1.1 プロジェクトのクローン

```bash
# プロジェクトをクローン
git clone <your-repository-url>
cd dev-project

# ディレクトリ構造を確認
ls -la
```

### 1.2 Python環境構築

```bash
# 仮想環境作成（推奨）
python3 -m venv venv
source venv/bin/activate  # Linuxの場合
# または
# venv\Scripts\activate  # Windowsの場合

# 必要なパッケージをインストール
pip install --upgrade pip
pip install uv
```

### 1.3 uvのインストール

```bash
# uvのインストール（高速Pythonパッケージマネージャー）
curl -LsSf https://astral.sh/uv/install.sh | sh

# パスを通す
source $HOME/.cargo/env

# インストール確認
uv --version
```

## 🔧 ステップ2: AWS設定

### 2.1 AWS CLIの設定

```bash
# AWS CLIを設定
aws configure

# 入力項目:
# AWS Access Key ID: your-access-key
# AWS Secret Access Key: your-secret-key
# Default region name: us-east-1
# Default output format: json
```

### 2.2 AWS認証確認

```bash
# 認証状態を確認
aws sts get-caller-identity

# 出力例:
# {
#     "UserId": "AIDACKCEVSQ6C2EXAMPLE",
#     "Account": "123456789012",
#     "Arn": "arn:aws:iam::123456789012:user/DevAdmin"
# }
```

## 🔧 ステップ3: Snowflake設定

### 3.1 Snowflake接続情報の確認

必要な情報：
- アカウント識別子
- ユーザー名とパスワード
- ロール（SYSADMIN以上推奨）
- ウェアハウス
- データベース

### 3.2 Snowflakeテスト接続

```bash
# snowflake-connector-pythonをインストール
pip install snowflake-connector-python

# Python経由で接続テスト
python3 -c "
import snowflake.connector
conn = snowflake.connector.connect(
    account='your-account',
    user='your-user',
    password='your-password',
    warehouse='COMPUTE_WH'
)
print('Snowflake connection successful!')
conn.close()
"
```

## 🔧 ステップ4: MCP Servers設定

### 4.1 MCPサーバのインストール

```bash
# すべてのMCPサーバを一括インストール
./scripts/setup-aws-mcp.sh
./scripts/setup-terraform-mcp.sh
./scripts/setup-dbt-mcp.sh
```

各スクリプトが実行する内容：

#### AWS MCP Server
- AWS MCPサーバのインストール
- AWS CLI認証確認
- Terraformの検証

#### Terraform MCP Server
- Terraform MCPサーバのインストール
- Checkov（セキュリティスキャナー）のインストール
- pre-commitのインストール
- Terraform初期化

#### dbt MCP Server
- dbt MCPサーバのインストール
- dbt-snowflakeのインストール
- dbt設定確認

### 4.2 環境変数の設定

```bash
# MCP用環境変数ファイルを作成
cd .mcp
cp .env.example .env
```

`.env`ファイルを編集：

```bash
# dbt Cloud設定
DBT_CLOUD_HOST=https://your-account.getdbt.com
DBT_CLOUD_TOKEN=your_token_here
DBT_CLOUD_ACCOUNT_ID=your_account_id

# AWS設定
AWS_PROFILE=default
AWS_REGION=us-east-1

# Snowflake設定
SNOWFLAKE_ACCOUNT=your_account
SNOWFLAKE_USER=your_user
SNOWFLAKE_PASSWORD=your_password
SNOWFLAKE_WAREHOUSE=COMPUTE_WH
SNOWFLAKE_DATABASE=ANALYTICS
SNOWFLAKE_SCHEMA=DBT_DEV
```

### 4.3 Claude Desktop設定

```bash
# Claude Desktop設定ファイルをコピー
cp .mcp/claude_desktop_config.json ~/Library/Application\ Support/Claude/claude_desktop_config.json

# Windowsの場合:
# copy .mcp\claude_desktop_config.json %APPDATA%\Claude\claude_desktop_config.json
```

**重要**: Claude Desktopを再起動してMCPサーバを有効化してください。

## 🔧 ステップ5: Terraform設定

### 5.1 Terraform変数設定

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars`を編集：

```hcl
# AWS設定
aws_region = "us-east-1"

# プロジェクト設定
environment  = "dev"
project_name = "mcp-integration"
owner        = "your-team"

# Snowflake設定
snowflake_aws_account_id = "066084966145"
snowflake_external_id    = "your-unique-external-id"
```

### 5.2 Terraform初期化と検証

```bash
# Terraform初期化
terraform init

# 設定検証
terraform validate

# プラン確認
terraform plan
```

## 🔧 ステップ6: dbt設定

### 6.1 dbtプロファイル設定

```bash
# dbtプロファイルディレクトリ作成
mkdir -p ~/.dbt

# プロファイルファイルをコピー
cp dbt/profiles.yml.example ~/.dbt/profiles.yml
```

`~/.dbt/profiles.yml`を編集：

```yaml
mcp_integration:
  outputs:
    dev:
      type: snowflake
      account: "your_account"
      user: "your_user"
      password: "your_password"
      role: "SYSADMIN"
      database: "ANALYTICS"
      warehouse: "COMPUTE_WH"
      schema: "DBT_DEV"
      threads: 4
  target: dev
```

### 6.2 dbt接続テスト

```bash
cd dbt

# dbt依存関係インストール
dbt deps

# 接続テスト
dbt debug

# 成功例:
# Configuration:
#   profiles.yml file [OK found and valid]
#   dbt_project.yml file [OK found and valid]
# 
# Required dependencies:
#  - git [OK found]
# 
# Connection:
#   account: your_account
#   user: your_user
#   database: ANALYTICS
#   warehouse: COMPUTE_WH
#   role: SYSADMIN
#   schema: DBT_DEV
#   type: snowflake
#   authenticator: snowflake
#   Connection test: [OK connection ok]
```

## 🔧 ステップ7: 統合テスト

### 7.1 統合ワークフローテスト

```bash
# 統合セットアップテスト
./scripts/integrated-workflow.sh setup dev

# デプロイテスト
./scripts/integrated-workflow.sh deploy dev

# テスト実行
./scripts/integrated-workflow.sh test dev
```

### 7.2 MCPサーバ動作確認

Claude Desktopで以下をテスト：

```
「AWS S3バケットの一覧を取得してください」
「Terraformの現在の状態を確認してください」 
「dbtプロジェクトのモデル一覧を取得してください」
```

## 🔧 ステップ8: CI/CD設定（オプション）

### 8.1 GitHub Secrets設定

GitHubリポジトリの Settings > Secrets and variables > Actions で以下を設定：

```
# AWS認証
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY

# Snowflake認証
SNOWFLAKE_ACCOUNT
SNOWFLAKE_USER
SNOWFLAKE_PASSWORD
SNOWFLAKE_ROLE
SNOWFLAKE_DATABASE
SNOWFLAKE_WAREHOUSE
SNOWFLAKE_SCHEMA
```

### 8.2 ブランチ保護設定

1. Settings > Branches
2. Add rule
3. Branch name pattern: `main`
4. ✅ Require status checks to pass before merging
5. ✅ Require branches to be up to date before merging

## 🎯 次のステップ

### 開発開始

```bash
# 新しいフィーチャーブランチ作成
git checkout -b feature/your-feature

# 開発作業...

# 変更をコミット
git add .
git commit -m "Add new feature"

# プッシュ
git push origin feature/your-feature
```

### AI支援開発の活用

Claude Desktopを使って：

1. **インフラ管理**: AWS リソースの作成・監視
2. **データパイプライン**: dbtモデルの作成・テスト
3. **セキュリティ**: 設定のスキャンと改善
4. **ドキュメント**: 自動生成と更新

## 🆘 トラブルシューティング

### よくある問題と解決方法

#### 1. MCP接続エラー

**症状**: Claude DesktopでMCPサーバが認識されない

**解決方法**:
```bash
# ログを確認
tail -f ~/Library/Logs/Claude/mcp*.log

# 設定ファイル確認
cat ~/Library/Application\ Support/Claude/claude_desktop_config.json

# 環境変数確認
cat .mcp/.env

# Claude Desktop再起動
```

#### 2. AWS認証エラー

**症状**: `Unable to locate credentials`

**解決方法**:
```bash
# 認証情報確認
aws configure list

# 認証テスト
aws sts get-caller-identity

# 設定し直し
aws configure
```

#### 3. Snowflake接続エラー

**症状**: `Failed to connect to Snowflake`

**解決方法**:
```bash
# 接続情報確認
cat ~/.dbt/profiles.yml

# dbt接続テスト
dbt debug

# 環境変数確認
echo $SNOWFLAKE_ACCOUNT
```

#### 4. Terraform エラー

**症状**: `Error: Failed to query available provider packages`

**解決方法**:
```bash
# プロバイダー更新
terraform init -upgrade

# キャッシュクリア
rm -rf .terraform
terraform init
```

## 📚 参考資料

- [MCP公式ドキュメント](https://modelcontextprotocol.io/introduction)
- [AWS MCP Server](https://awslabs.github.io/mcp/)
- [dbt MCP Server](https://docs.getdbt.com/blog/introducing-dbt-mcp-server)
- [Terraform MCP Server](https://github.com/hashicorp/terraform-mcp-server)

## 📞 サポート

問題が解決しない場合は、以下の情報と共にGitHub Issuesに報告してください：

1. 実行したコマンド
2. エラーメッセージ
3. 環境情報（OS、バージョン等）
4. ログファイル（適切な部分のみ）

---

**セットアップが完了したら、AIを活用した効率的な開発をお楽しみください！** 🚀