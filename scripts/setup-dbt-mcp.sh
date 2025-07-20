#!/bin/bash

# dbt MCP Server セットアップスクリプト

set -e

echo "🚀 dbt MCP Server セットアップを開始します..."

# uvがインストールされているかチェック
if ! command -v uv &> /dev/null; then
    echo "📦 uvをインストールしています..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source $HOME/.cargo/env
fi

# dbt MCP Serverをインストール
echo "🔧 dbt MCP Serverをインストールしています..."
uvx install dbt-mcp

# dbt Coreをインストール（Snowflakeアダプター含む）
echo "📦 dbt Coreをインストールしています..."
if ! command -v dbt &> /dev/null; then
    pip3 install dbt-snowflake || echo "⚠️  dbt-snowflakeのインストールに失敗しました。手動でインストールしてください："
    echo "pip3 install dbt-snowflake"
fi

# dbtディレクトリに移動
DBT_DIR="../dbt"
cd "$DBT_DIR"

# profiles.ymlファイルの作成をチェック
DBT_PROFILES_DIR="$HOME/.dbt"
if [ ! -d "$DBT_PROFILES_DIR" ]; then
    echo "📁 dbt profiles ディレクトリを作成しています..."
    mkdir -p "$DBT_PROFILES_DIR"
fi

if [ ! -f "$DBT_PROFILES_DIR/profiles.yml" ]; then
    echo "📝 profiles.ymlファイルを作成しています..."
    cp profiles.yml.example "$DBT_PROFILES_DIR/profiles.yml"
    echo "⚠️  ~/.dbt/profiles.yml ファイルを実際の値に編集してください。"
fi

# 環境変数ファイルの作成をチェック
if [ ! -f "../.mcp/.env" ]; then
    echo "📝 環境変数ファイルを作成してください..."
    echo "cd ../.mcp && cp .env.example .env"
    echo "その後、実際の値に編集してください。"
fi

# dbtの依存関係をインストール
echo "📦 dbt依存関係をインストールしています..."
if [ -f "packages.yml" ]; then
    dbt deps
fi

# dbt設定を検証
echo "✅ dbt設定を検証しています..."
dbt debug || echo "⚠️  dbt設定に問題があります。profiles.ymlと環境変数を確認してください。"

echo "✅ dbt MCP Server セットアップが完了しました！"
echo ""
echo "📋 次のステップ："
echo "1. ~/.dbt/profiles.yml ファイルを編集"
echo "2. ../.mcp/.env ファイルを編集"
echo "3. Snowflakeに接続テスト: dbt debug"
echo "4. モデルの実行: dbt run"
echo "5. テストの実行: dbt test"
echo "6. ドキュメント生成: dbt docs generate"
echo "7. Claude Desktopを再起動してMCPサーバを有効化"
echo ""
echo "🔧 利用可能なdbtコマンド："
echo "- dbt run         : モデルを実行"
echo "- dbt test        : テストを実行"
echo "- dbt docs generate : ドキュメント生成"
echo "- dbt docs serve  : ドキュメントサーバ起動"
echo "- dbt debug       : 接続テスト"
echo "- dbt seed        : シードデータ読み込み"