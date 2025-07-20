#!/bin/bash

# MCP統合プロジェクト作成スクリプト

set -e

# 色付きメッセージ用の関数
print_info() {
    echo "ℹ️  $1"
}

print_success() {
    echo "✅ $1"
}

print_warning() {
    echo "⚠️  $1"
}

print_error() {
    echo "❌ $1"
}

print_header() {
    echo ""
    echo "=================================================="
    echo "$1"
    echo "=================================================="
}

# 使用方法
usage() {
    echo "使用方法: $0 [オプション]"
    echo ""
    echo "必須オプション:"
    echo "  --name PROJECT_NAME        プロジェクト名"
    echo "  --type PROJECT_TYPE         プロジェクトタイプ"
    echo "  --path PROJECT_PATH         プロジェクト作成パス"
    echo ""
    echo "プロジェクトタイプ:"
    echo "  data-engineering           データエンジニアリング"
    echo "  web-development            Web開発"
    echo "  data-science               データサイエンス"
    echo "  general                    汎用開発"
    echo ""
    echo "オプション設定:"
    echo "  --company COMPANY_NAME      会社名（dbt用）"
    echo "  --team TEAM_NAME           チーム名"
    echo "  --environment ENV          環境（dev/staging/prod）"
    echo "  --port PORT                ポート番号（Web開発用）"
    echo "  --jupyter-port PORT        Jupyterポート（データサイエンス用）"
    echo "  --global-only              グローバル設定のみ使用"
    echo "  --no-mcp                   MCP設定をスキップ"
    echo ""
    echo "例:"
    echo "  $0 --name my-analytics --type data-engineering --path ~/projects"
    echo "  $0 --name my-app --type web-development --path ~/projects --port 3000"
    echo "  $0 --name research --type data-science --path ~/projects --jupyter-port 8888"
}

# デフォルト値
PROJECT_NAME=""
PROJECT_TYPE=""
PROJECT_PATH=""
COMPANY_NAME="yourcompany"
TEAM_NAME="data-team"
ENVIRONMENT="dev"
PORT="3000"
JUPYTER_PORT="8888"
GLOBAL_ONLY=false
NO_MCP=false

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(dirname "$SCRIPT_DIR")"

# 引数解析
while [[ $# -gt 0 ]]; do
    case $1 in
        --name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        --type)
            PROJECT_TYPE="$2"
            shift 2
            ;;
        --path)
            PROJECT_PATH="$2"
            shift 2
            ;;
        --company)
            COMPANY_NAME="$2"
            shift 2
            ;;
        --team)
            TEAM_NAME="$2"
            shift 2
            ;;
        --environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --port)
            PORT="$2"
            shift 2
            ;;
        --jupyter-port)
            JUPYTER_PORT="$2"
            shift 2
            ;;
        --global-only)
            GLOBAL_ONLY=true
            shift
            ;;
        --no-mcp)
            NO_MCP=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            print_error "不明なオプション: $1"
            usage
            exit 1
            ;;
    esac
done

# 必須パラメータのチェック
if [[ -z "$PROJECT_NAME" || -z "$PROJECT_TYPE" || -z "$PROJECT_PATH" ]]; then
    print_error "必須パラメータが不足しています"
    usage
    exit 1
fi

# プロジェクトタイプの検証
valid_types=("data-engineering" "web-development" "data-science" "general")
if [[ ! " ${valid_types[@]} " =~ " ${PROJECT_TYPE} " ]]; then
    print_error "無効なプロジェクトタイプ: $PROJECT_TYPE"
    print_info "有効なタイプ: ${valid_types[*]}"
    exit 1
fi

# 変数設定
FULL_PROJECT_PATH="$PROJECT_PATH/$PROJECT_NAME"
USER_EMAIL=$(git config user.email 2>/dev/null || echo "user@example.com")

# テンプレート変数の置換
replace_template_vars() {
    local file="$1"
    
    # macOSとLinuxの両方に対応した sed
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' \
            -e "s|{{PROJECT_NAME}}|$PROJECT_NAME|g" \
            -e "s|{{PROJECT_ROOT}}|$FULL_PROJECT_PATH|g" \
            -e "s|{{COMPANY}}|$COMPANY_NAME|g" \
            -e "s|{{TEAM_NAME}}|$TEAM_NAME|g" \
            -e "s|{{ENVIRONMENT}}|$ENVIRONMENT|g" \
            -e "s|{{USER_EMAIL}}|$USER_EMAIL|g" \
            -e "s|{{PORT}}|$PORT|g" \
            -e "s|{{JUPYTER_PORT}}|$JUPYTER_PORT|g" \
            -e "s|{{USER}}|$(whoami)|g" \
            -e "s|{{PASSWORD}}|password|g" \
            -e "s|{{HOST}}|localhost|g" \
            -e "s|{{SNOWFLAKE_ACCOUNT}}|your-account|g" \
            "$file"
    else
        # Linux
        sed -i \
            -e "s|{{PROJECT_NAME}}|$PROJECT_NAME|g" \
            -e "s|{{PROJECT_ROOT}}|$FULL_PROJECT_PATH|g" \
            -e "s|{{COMPANY}}|$COMPANY_NAME|g" \
            -e "s|{{TEAM_NAME}}|$TEAM_NAME|g" \
            -e "s|{{ENVIRONMENT}}|$ENVIRONMENT|g" \
            -e "s|{{USER_EMAIL}}|$USER_EMAIL|g" \
            -e "s|{{PORT}}|$PORT|g" \
            -e "s|{{JUPYTER_PORT}}|$JUPYTER_PORT|g" \
            -e "s|{{USER}}|$(whoami)|g" \
            -e "s|{{PASSWORD}}|password|g" \
            -e "s|{{HOST}}|localhost|g" \
            -e "s|{{SNOWFLAKE_ACCOUNT}}|your-account|g" \
            "$file"
    fi
}

# プロジェクト作成
create_project() {
    print_header "プロジェクト作成: $PROJECT_NAME"
    
    # プロジェクトディレクトリの作成
    if [[ -d "$FULL_PROJECT_PATH" ]]; then
        print_error "プロジェクトディレクトリが既に存在します: $FULL_PROJECT_PATH"
        exit 1
    fi
    
    mkdir -p "$FULL_PROJECT_PATH"
    print_success "プロジェクトディレクトリを作成しました: $FULL_PROJECT_PATH"
    
    # 基本ディレクトリ構造の作成
    mkdir -p "$FULL_PROJECT_PATH"/{.mcp,scripts,docs,data}
    
    if [[ "$PROJECT_TYPE" == "data-engineering" ]]; then
        mkdir -p "$FULL_PROJECT_PATH"/{terraform,dbt,.github/workflows}
    elif [[ "$PROJECT_TYPE" == "web-development" ]]; then
        mkdir -p "$FULL_PROJECT_PATH"/{src,public,tests}
    elif [[ "$PROJECT_TYPE" == "data-science" ]]; then
        mkdir -p "$FULL_PROJECT_PATH"/{notebooks,data/{raw,processed,external},models,reports}
    fi
    
    print_success "基本ディレクトリ構造を作成しました"
}

# MCP設定の作成
create_mcp_config() {
    if [[ "$NO_MCP" == true ]]; then
        print_info "MCP設定をスキップしました"
        return
    fi
    
    print_header "MCP設定作成"
    
    # プロジェクト固有のMCP設定
    if [[ "$GLOBAL_ONLY" == false ]]; then
        local template_config="$TEMPLATE_DIR/templates/$PROJECT_TYPE/mcp-config.json"
        local target_config="$FULL_PROJECT_PATH/.mcp/claude_desktop_config.json"
        
        if [[ -f "$template_config" ]]; then
            cp "$template_config" "$target_config"
            replace_template_vars "$target_config"
            print_success "プロジェクト固有のMCP設定を作成しました"
        else
            print_warning "テンプレートが見つかりません: $template_config"
        fi
    fi
    
    # 環境変数ファイルの作成
    local template_env="$TEMPLATE_DIR/templates/$PROJECT_TYPE/.env-template"
    local target_env="$FULL_PROJECT_PATH/.mcp/.env"
    
    if [[ -f "$template_env" ]]; then
        cp "$template_env" "$target_env"
        replace_template_vars "$target_env"
        print_success "環境変数ファイルを作成しました"
        print_warning ".mcp/.env ファイルを編集して実際の値を設定してください"
    else
        print_warning "環境変数テンプレートが見つかりません: $template_env"
    fi
}

# READMEの作成
create_readme() {
    print_header "README作成"
    
    cat > "$FULL_PROJECT_PATH/README.md" << EOF
# $PROJECT_NAME

$PROJECT_TYPE プロジェクト

## 概要

このプロジェクトは MCP統合開発環境を使用して作成されました。

## セットアップ

### 1. 環境変数設定

\`\`\`bash
# .mcp/.env ファイルを編集
nano .mcp/.env
\`\`\`

### 2. MCP設定

\`\`\`bash
# Claude Desktop設定（プロジェクト固有の場合）
cp .mcp/claude_desktop_config.json ~/Library/Application\\ Support/Claude/

# Claude Desktopを再起動
\`\`\`

## 使用方法

### Claude Desktop活用例

EOF

    # プロジェクトタイプ別の使用例
    case $PROJECT_TYPE in
        "data-engineering")
            cat >> "$FULL_PROJECT_PATH/README.md" << EOF
\`\`\`
「dbtモデルを実行してデータパイプラインを確認してください」
「Terraformでインフラをデプロイしてください」
「PostgreSQLでデータ品質をチェックしてください」
\`\`\`
EOF
            ;;
        "web-development")
            cat >> "$FULL_PROJECT_PATH/README.md" << EOF
\`\`\`
「Puppeteerでアプリケーションの自動テストを実行してください」
「データベースのマイグレーションを確認してください」
「UIコンポーネントのスクリーンショットを撮ってください」
\`\`\`
EOF
            ;;
        "data-science")
            cat >> "$FULL_PROJECT_PATH/README.md" << EOF
\`\`\`
「データセットを分析してサマリーを作成してください」
「機械学習モデルの性能を評価してください」
「Puppeteerで外部データを収集してください」
\`\`\`
EOF
            ;;
        "general")
            cat >> "$FULL_PROJECT_PATH/README.md" << EOF
\`\`\`
「プロジェクトのファイル構造を確認してください」
「SQLiteでデータを管理してください」
\`\`\`
EOF
            ;;
    esac

    cat >> "$FULL_PROJECT_PATH/README.md" << EOF

## 開発環境

- プロジェクトタイプ: $PROJECT_TYPE
- 環境: $ENVIRONMENT
- 作成日: $(date '+%Y-%m-%d')

## 参考リンク

- [MCP統合開発環境](https://github.com/your-repo/mcp-dev-env)
- [拡張MCPサーバガイド](docs/EXTENDED_MCP_GUIDE.md)

EOF

    print_success "README.mdを作成しました"
}

# git初期化
init_git() {
    print_header "Git初期化"
    
    cd "$FULL_PROJECT_PATH"
    
    # .gitignore作成
    cat > .gitignore << EOF
# Environment variables
.env
.env.local
.env.*.local

# Dependencies
node_modules/
venv/
env/
.venv/

# IDE
.vscode/settings.json
.idea/

# OS
.DS_Store
Thumbs.db

# Logs
logs/
*.log

# Data
data/raw/
data/external/
*.db
*.sqlite

# Temporary files
tmp/
temp/
.tmp/

# Build artifacts
dist/
build/
target/

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.pytest_cache/

# dbt
dbt_packages/
target/
profiles.yml

# Terraform
*.tfstate
*.tfstate.*
.terraform/
.terraform.lock.hcl

# Jupyter
.ipynb_checkpoints/

EOF

    # git初期化
    git init
    git add .
    git commit -m "Initial commit: $PROJECT_TYPE project setup with MCP integration

🚀 Generated with MCP Bootstrap Tool

Co-Authored-By: Claude <noreply@anthropic.com>"
    
    print_success "Gitリポジトリを初期化しました"
}

# セットアップガイダンス
show_next_steps() {
    print_header "セットアップ完了"
    
    echo ""
    echo "🎉 プロジェクト '$PROJECT_NAME' が正常に作成されました！"
    echo ""
    echo "📍 プロジェクト場所: $FULL_PROJECT_PATH"
    echo "📋 プロジェクトタイプ: $PROJECT_TYPE"
    echo ""
    echo "🔧 次のステップ:"
    echo ""
    echo "1. プロジェクトディレクトリに移動:"
    echo "   cd $FULL_PROJECT_PATH"
    echo ""
    
    if [[ "$NO_MCP" == false ]]; then
        echo "2. 環境変数を設定:"
        echo "   nano .mcp/.env"
        echo ""
        
        if [[ "$GLOBAL_ONLY" == false ]]; then
            echo "3. Claude Desktop設定を更新:"
            echo "   cp .mcp/claude_desktop_config.json ~/Library/Application\\ Support/Claude/"
            echo "   # Claude Desktopを再起動"
            echo ""
        fi
    fi
    
    case $PROJECT_TYPE in
        "data-engineering")
            echo "4. データエンジニアリング特有の設定:"
            echo "   - dbt Cloud接続設定"
            echo "   - Snowflake認証情報"
            echo "   - Terraform AWS認証"
            ;;
        "web-development")
            echo "4. Web開発特有の設定:"
            echo "   - データベース接続設定"
            echo "   - API Keys設定"
            ;;
        "data-science")
            echo "4. データサイエンス特有の設定:"
            echo "   - Jupyter Notebook起動: jupyter lab --port $JUPYTER_PORT"
            echo "   - データセット配置: data/raw/"
            ;;
    esac
    
    echo ""
    echo "📚 詳細なガイド:"
    echo "   - README.md を参照"
    echo "   - MCP活用例は docs/ を確認"
    echo ""
    echo "🤖 Claude Desktop活用例:"
    echo '   「プロジェクトの概要を説明してください」'
    echo '   「開発環境のセットアップ状況を確認してください」'
    echo ""
}

# メイン実行
main() {
    print_header "MCP統合プロジェクト作成開始"
    
    print_info "プロジェクト名: $PROJECT_NAME"
    print_info "プロジェクトタイプ: $PROJECT_TYPE"
    print_info "作成パス: $FULL_PROJECT_PATH"
    print_info "環境: $ENVIRONMENT"
    
    create_project
    create_mcp_config
    create_readme
    init_git
    show_next_steps
    
    print_header "プロジェクト作成完了"
}

# スクリプト実行
main "$@"