#!/bin/bash

# AWS MCP Server セットアップスクリプト

set -e

echo "🚀 AWS MCP Server セットアップを開始します..."

# uvがインストールされているかチェック
if ! command -v uv &> /dev/null; then
    echo "📦 uvをインストールしています..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source $HOME/.cargo/env
fi

# AWS MCP Serverをインストール
echo "🔧 AWS MCP Serverをインストールしています..."
uvx install aws-mcp

# AWS CLIがインストールされているかチェック
if ! command -v aws &> /dev/null; then
    echo "⚠️  AWS CLIがインストールされていません。"
    echo "以下のコマンドでインストールしてください："
    echo "curl 'https://awscli.amazonaws.com/AWSCLIV2.pkg' -o 'AWSCLIV2.pkg'"
    echo "sudo installer -pkg AWSCLIV2.pkg -target /"
    exit 1
fi

# AWS認証設定をチェック
echo "🔍 AWS認証設定をチェックしています..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo "⚠️  AWS認証が設定されていません。"
    echo "以下のコマンドで設定してください："
    echo "aws configure"
    exit 1
fi

# Terraformがインストールされているかチェック
if ! command -v terraform &> /dev/null; then
    echo "⚠️  Terraformがインストールされていません。"
    echo "以下のサイトからインストールしてください："
    echo "https://www.terraform.io/downloads"
    exit 1
fi

# terraform.tfvarsファイルの作成をチェック
TERRAFORM_DIR="../terraform"
if [ ! -f "$TERRAFORM_DIR/terraform.tfvars" ]; then
    echo "📝 terraform.tfvarsファイルを作成してください..."
    echo "cd $TERRAFORM_DIR && cp terraform.tfvars.example terraform.tfvars"
    echo "その後、実際の値に編集してください。"
fi

echo "✅ AWS MCP Server セットアップが完了しました！"
echo ""
echo "📋 次のステップ："
echo "1. terraform.tfvarsファイルを編集"
echo "2. Terraformでインフラを作成: cd $TERRAFORM_DIR && terraform init && terraform plan"
echo "3. Claude Desktopを再起動してMCPサーバを有効化"