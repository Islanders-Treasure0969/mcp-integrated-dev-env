#!/bin/bash

# 拡張MCPサーバ（Puppeteer、Slack、GitHub等）セットアップスクリプト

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
    echo "オプション:"
    echo "  --all          すべてのMCPサーバをインストール"
    echo "  --puppeteer    Puppeteer MCPサーバのみ"
    echo "  --slack        Slack MCPサーバのみ"
    echo "  --github       GitHub MCPサーバのみ"
    echo "  --postgres     PostgreSQL MCPサーバのみ"
    echo "  --gdrive       Google Drive MCPサーバのみ"
    echo "  --filesystem   FileSystem MCPサーバのみ"
    echo "  --sqlite       SQLite MCPサーバのみ"
    echo "  --check        インストール済みMCPサーバを確認"
    echo ""
    echo "例:"
    echo "  $0 --all"
    echo "  $0 --puppeteer --slack"
    echo "  $0 --check"
}

# uvとNode.jsの確認
check_prerequisites() {
    print_header "前提条件チェック"
    
    # uvがインストールされているかチェック
    if ! command -v uv &> /dev/null; then
        print_info "uvをインストールしています..."
        curl -LsSf https://astral.sh/uv/install.sh | sh
        source $HOME/.cargo/env
    fi
    
    print_success "uv: $(uv --version)"
    
    # Node.jsがインストールされているかチェック（Puppeteer用）
    if ! command -v node &> /dev/null; then
        print_warning "Node.jsがインストールされていません。Puppeteer MCPサーバで必要です。"
        print_info "以下のコマンドでインストールしてください："
        print_info "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash"
        print_info "nvm install --lts"
    else
        node_version=$(node --version)
        print_success "Node.js: $node_version"
    fi
    
    # PostgreSQLクライアントの確認（Postgres MCP用）
    if command -v psql &> /dev/null; then
        psql_version=$(psql --version | head -n1)
        print_success "PostgreSQL client: $psql_version"
    else
        print_warning "PostgreSQLクライアントがインストールされていません"
        print_info "Postgres MCPサーバを使用する場合は以下でインストール："
        print_info "brew install postgresql"
    fi
    
    # Python環境の確認
    if command -v python3 &> /dev/null; then
        python_version=$(python3 --version)
        print_success "Python: $python_version"
    else
        print_error "Python3がインストールされていません"
        exit 1
    fi
}

# Puppeteer MCPサーバのセットアップ
setup_puppeteer() {
    print_header "Puppeteer MCPサーバセットアップ"
    
    # Puppeteer MCPサーバをインストール
    print_info "Puppeteer MCPサーバをインストールしています..."
    uvx install mcp-server-puppeteer
    
    print_success "Puppeteer MCPサーバのインストールが完了しました"
    print_info "機能: Webスクレイピング、ページ操作、スクリーンショット、PDF生成"
}

# Slack MCPサーバのセットアップ
setup_slack() {
    print_header "Slack MCPサーバセットアップ"
    
    # Slack MCPサーバをインストール
    print_info "Slack MCPサーバをインストールしています..."
    uvx install mcp-server-slack
    
    print_success "Slack MCPサーバのインストールが完了しました"
    print_info "機能: メッセージ送信、チャンネル管理、ユーザー情報取得"
    print_warning "Slack Bot TokenとApp Tokenを.envファイルに設定してください"
}

# GitHub MCPサーバのセットアップ
setup_github() {
    print_header "GitHub MCPサーバセットアップ"
    
    # GitHub MCPサーバをインストール
    print_info "GitHub MCPサーバをインストールしています..."
    uvx install mcp-server-github
    
    print_success "GitHub MCPサーバのインストールが完了しました"
    print_info "機能: リポジトリ管理、Issues管理、Pull Request操作、コード検索"
    print_warning "GitHub Personal Access Tokenを.envファイルに設定してください"
}

# PostgreSQL MCPサーバのセットアップ
setup_postgres() {
    print_header "PostgreSQL MCPサーバセットアップ"
    
    # PostgreSQL MCPサーバをインストール
    print_info "PostgreSQL MCPサーバをインストールしています..."
    uvx install mcp-server-postgres
    
    print_success "PostgreSQL MCPサーバのインストールが完了しました"
    print_info "機能: SQLクエリ実行、テーブル管理、データベース操作"
    print_warning "PostgreSQL接続文字列を.envファイルに設定してください"
}

# Google Drive MCPサーバのセットアップ
setup_gdrive() {
    print_header "Google Drive MCPサーバセットアップ"
    
    # Google Drive MCPサーバをインストール
    print_info "Google Drive MCPサーバをインストールしています..."
    uvx install mcp-server-google-drive
    
    print_success "Google Drive MCPサーバのインストールが完了しました"
    print_info "機能: ファイル管理、共有設定、フォルダ操作"
    print_warning "Google Drive API認証情報を.envファイルに設定してください"
}

# FileSystem MCPサーバのセットアップ
setup_filesystem() {
    print_header "FileSystem MCPサーバセットアップ"
    
    # FileSystem MCPサーバをインストール
    print_info "FileSystem MCPサーバをインストールしています..."
    uvx install mcp-server-filesystem
    
    print_success "FileSystem MCPサーバのインストールが完了しました"
    print_info "機能: ローカルファイル操作、ディレクトリ管理"
}

# SQLite MCPサーバのセットアップ
setup_sqlite() {
    print_header "SQLite MCPサーバセットアップ"
    
    # SQLite MCPサーバをインストール
    print_info "SQLite MCPサーバをインストールしています..."
    uvx install mcp-server-sqlite
    
    # データディレクトリの作成
    mkdir -p ../data
    
    print_success "SQLite MCPサーバのインストールが完了しました"
    print_info "機能: SQLiteデータベース操作、軽量データ管理"
    print_info "データベースパス: ../data/app.db"
}

# インストール状況確認
check_installation() {
    print_header "MCPサーバインストール状況確認"
    
    mcp_servers=(
        "aws-mcp"
        "terraform-mcp"
        "dbt-mcp"
        "mcp-server-puppeteer"
        "mcp-server-slack"
        "mcp-server-github"
        "mcp-server-postgres"
        "mcp-server-google-drive"
        "mcp-server-filesystem"
        "mcp-server-sqlite"
    )
    
    for server in "${mcp_servers[@]}"; do
        if uvx list | grep -q "$server" 2>/dev/null; then
            print_success "インストール済み: $server"
        else
            print_warning "未インストール: $server"
        fi
    done
}

# 設定ファイルの準備
prepare_config() {
    print_header "設定ファイル準備"
    
    # .envファイルの確認
    if [ ! -f "../.mcp/.env" ]; then
        print_info ".envファイルを作成しています..."
        cp ../.mcp/.env.example ../.mcp/.env
        print_warning ".envファイルを編集して実際の値を設定してください"
    else
        print_success ".envファイル存在"
    fi
    
    # dataディレクトリの作成
    if [ ! -d "../data" ]; then
        mkdir -p ../data
        print_success "dataディレクトリを作成しました"
    fi
    
    print_info "Claude Desktop設定ファイルの場所:"
    print_info "~/.config/Claude/claude_desktop_config.json （Linux）"
    print_info "~/Library/Application Support/Claude/claude_desktop_config.json （macOS）"
    print_info "%APPDATA%\\Claude\\claude_desktop_config.json （Windows）"
}

# セットアップ後の案内
show_next_steps() {
    print_header "次のステップ"
    
    echo ""
    echo "🎯 設定が必要なサービス："
    echo ""
    
    echo "📱 Slack設定:"
    echo "1. https://api.slack.com/apps でSlackアプリを作成"
    echo "2. Bot Token Scopesを設定: channels:read, chat:write, users:read"
    echo "3. .envファイルにSLACK_BOT_TOKENとSLACK_APP_TOKENを設定"
    echo ""
    
    echo "🐙 GitHub設定:"
    echo "1. https://github.com/settings/tokens でPersonal Access Tokenを作成"
    echo "2. 必要なスコープ: repo, read:user, read:org"
    echo "3. .envファイルにGITHUB_PERSONAL_ACCESS_TOKENを設定"
    echo ""
    
    echo "🗄️ PostgreSQL設定:"
    echo "1. PostgreSQLサーバーを起動"
    echo "2. .envファイルにPOSTGRES_CONNECTION_STRINGを設定"
    echo ""
    
    echo "☁️ Google Drive設定:"
    echo "1. Google Cloud ConsoleでDrive API有効化"
    echo "2. OAuth2認証情報を作成"
    echo "3. .envファイルにGoogle認証情報を設定"
    echo ""
    
    echo "🖥️ 最終手順:"
    echo "1. .envファイルを編集: nano ../.mcp/.env"
    echo "2. Claude Desktop設定をコピー:"
    echo "   cp ../.mcp/claude_desktop_config.json ~/Library/Application\\ Support/Claude/"
    echo "3. Claude Desktopを再起動"
    echo ""
    
    echo "🧪 テスト用コマンド例："
    echo '- "PuppeteerでGoogleを開いてスクリーンショットを撮ってください"'
    echo '- "Slackで#generalチャンネルにメッセージを送信してください"'
    echo '- "GitHubで新しいIssueを作成してください"'
    echo '- "PostgreSQLでテーブル一覧を取得してください"'
    echo ""
}

# メイン処理
main() {
    local install_all=false
    local install_puppeteer=false
    local install_slack=false
    local install_github=false
    local install_postgres=false
    local install_gdrive=false
    local install_filesystem=false
    local install_sqlite=false
    local check_only=false
    
    # 引数解析
    while [[ $# -gt 0 ]]; do
        case $1 in
            --all)
                install_all=true
                shift
                ;;
            --puppeteer)
                install_puppeteer=true
                shift
                ;;
            --slack)
                install_slack=true
                shift
                ;;
            --github)
                install_github=true
                shift
                ;;
            --postgres)
                install_postgres=true
                shift
                ;;
            --gdrive)
                install_gdrive=true
                shift
                ;;
            --filesystem)
                install_filesystem=true
                shift
                ;;
            --sqlite)
                install_sqlite=true
                shift
                ;;
            --check)
                check_only=true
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
    
    # 引数が指定されない場合のデフォルト動作
    if ! $install_all && ! $install_puppeteer && ! $install_slack && ! $install_github && ! $install_postgres && ! $install_gdrive && ! $install_filesystem && ! $install_sqlite && ! $check_only; then
        print_info "オプションが指定されていません。--allを使用してすべてインストールします。"
        install_all=true
    fi
    
    # 確認のみの場合
    if $check_only; then
        check_installation
        exit 0
    fi
    
    print_header "拡張MCPサーバセットアップ開始"
    
    # 前提条件チェック
    check_prerequisites
    
    # インストール実行
    if $install_all; then
        setup_puppeteer
        setup_slack
        setup_github
        setup_postgres
        setup_gdrive
        setup_filesystem
        setup_sqlite
    else
        $install_puppeteer && setup_puppeteer
        $install_slack && setup_slack
        $install_github && setup_github
        $install_postgres && setup_postgres
        $install_gdrive && setup_gdrive
        $install_filesystem && setup_filesystem
        $install_sqlite && setup_sqlite
    fi
    
    # 設定ファイル準備
    prepare_config
    
    # インストール確認
    check_installation
    
    # 次ステップの案内
    show_next_steps
    
    print_header "拡張MCPサーバセットアップ完了"
    print_success "Claude Desktopを再起動してMCPサーバを有効化してください！"
}

# スクリプト実行
main "$@"