#!/bin/bash

# Terraform MCP Server セットアップスクリプト

set -e

echo "🚀 Terraform MCP Server セットアップを開始します..."

# uvがインストールされているかチェック
if ! command -v uv &> /dev/null; then
    echo "📦 uvをインストールしています..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source $HOME/.cargo/env
fi

# Terraform MCP Serverをインストール
echo "🔧 Terraform MCP Serverをインストールしています..."
uvx install terraform-mcp

# Terraformがインストールされているかチェック
if ! command -v terraform &> /dev/null; then
    echo "📦 Terraformをインストールしています..."
    
    # macOSの場合はHomebrewを使用
    if [[ "$OSTYPE" == "darwin"* ]]; then
        if command -v brew &> /dev/null; then
            brew tap hashicorp/tap
            brew install hashicorp/tap/terraform
        else
            echo "⚠️  Homebrewがインストールされていません。"
            echo "以下のサイトからTerraformをインストールしてください："
            echo "https://www.terraform.io/downloads"
            exit 1
        fi
    else
        echo "⚠️  Terraformがインストールされていません。"
        echo "以下のサイトからインストールしてください："
        echo "https://www.terraform.io/downloads"
        exit 1
    fi
fi

# Checkov（セキュリティスキャナー）をインストール
echo "🔒 Checkov（セキュリティスキャナー）をインストールしています..."
if ! command -v checkov &> /dev/null; then
    pip3 install checkov || echo "⚠️  Checkovのインストールに失敗しました。手動でインストールしてください："
    echo "pip3 install checkov"
fi

# pre-commit（コードフォーマッター）をインストール
echo "🔧 pre-commitをインストールしています..."
if ! command -v pre-commit &> /dev/null; then
    pip3 install pre-commit || echo "⚠️  pre-commitのインストールに失敗しました。手動でインストールしてください："
    echo "pip3 install pre-commit"
fi

# Terraform設定ディレクトリに移動
TERRAFORM_DIR="../terraform"
cd "$TERRAFORM_DIR"

# terraform.tfvarsファイルの作成をチェック
if [ ! -f "terraform.tfvars" ]; then
    echo "📝 terraform.tfvarsファイルを作成しています..."
    cp terraform.tfvars.example terraform.tfvars
    echo "⚠️  terraform.tfvarsファイルを実際の値に編集してください。"
fi

# Terraformを初期化
echo "🔄 Terraformを初期化しています..."
terraform init

# Terraformの検証
echo "✅ Terraform設定を検証しています..."
terraform validate

# Checkovでセキュリティスキャン
if command -v checkov &> /dev/null; then
    echo "🔒 セキュリティスキャンを実行しています..."
    checkov -d . --framework terraform || echo "⚠️  セキュリティの警告があります。確認してください。"
fi

echo "✅ Terraform MCP Server セットアップが完了しました！"
echo ""
echo "📋 次のステップ："
echo "1. terraform.tfvarsファイルを編集（必要に応じて）"
echo "2. インフラ作成: terraform plan && terraform apply"
echo "3. Claude Desktopを再起動してMCPサーバを有効化"
echo ""
echo "🔧 利用可能なTerraformコマンド："
echo "- terraform plan    : 変更計画を確認"
echo "- terraform apply   : インフラを作成"
echo "- terraform destroy : インフラを削除"
echo "- terraform fmt     : コードフォーマット"
echo "- checkov -d .      : セキュリティスキャン"