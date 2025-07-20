#!/bin/bash

# MCP デバッグ支援スクリプト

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
    echo "使用方法: $0 [コマンド]"
    echo ""
    echo "コマンド:"
    echo "  check-env       環境の基本確認"
    echo "  check-config    MCP設定ファイルの確認"
    echo "  test-servers    MCPサーバの動作テスト"
    echo "  claude-debug    Claude CLI デバッグの実行"
    echo "  fix-common      一般的な問題の修正"
    echo "  logs            Claude Desktop ログの確認"
    echo ""
    echo "例:"
    echo "  $0 check-env"
    echo "  $0 claude-debug \"MCPサーバの状態を確認してください\""
}

# 環境確認
check_environment() {
    print_header "環境確認"
    
    # uvx の確認
    if command -v uvx &> /dev/null; then
        uvx_version=$(uvx --version)
        print_success "uvx: $uvx_version"
    else
        print_error "uvx がインストールされていません"
        print_info "以下のコマンドでインストールしてください："
        print_info "curl -LsSf https://astral.sh/uv/install.sh | sh"
        return 1
    fi
    
    # Claude CLI の確認
    if command -v claude &> /dev/null; then
        claude_version=$(claude --version 2>&1 | head -n1)
        print_success "Claude CLI: $claude_version"
    else
        print_error "Claude CLI がインストールされていません"
        return 1
    fi
    
    # jq の確認
    if command -v jq &> /dev/null; then
        jq_version=$(jq --version)
        print_success "jq: $jq_version"
    else
        print_warning "jq がインストールされていません（JSON解析に便利）"
        print_info "brew install jq"
    fi
    
    # Node.js の確認（Puppeteer用）
    if command -v node &> /dev/null; then
        node_version=$(node --version)
        print_success "Node.js: $node_version"
    else
        print_warning "Node.js がインストールされていません（Puppeteer MCPサーバで必要）"
    fi
}

# MCP設定確認
check_config() {
    print_header "MCP設定確認"
    
    local claude_config_dir
    if [[ "$OSTYPE" == "darwin"* ]]; then
        claude_config_dir="$HOME/Library/Application Support/Claude"
    else
        claude_config_dir="$HOME/.config/Claude"
    fi
    
    local claude_config_file="$claude_config_dir/claude_desktop_config.json"
    
    # 設定ディレクトリの確認
    if [[ -d "$claude_config_dir" ]]; then
        print_success "Claude設定ディレクトリ存在: $claude_config_dir"
    else
        print_error "Claude設定ディレクトリが見つかりません: $claude_config_dir"
        print_info "mkdir -p \"$claude_config_dir\""
        return 1
    fi
    
    # 設定ファイルの確認
    if [[ -f "$claude_config_file" ]]; then
        print_success "Claude設定ファイル存在: $claude_config_file"
        
        # JSON構文の確認
        if command -v jq &> /dev/null; then
            if jq . "$claude_config_file" > /dev/null 2>&1; then
                print_success "JSON構文は正常です"
                
                # MCPサーバ数の確認
                local server_count=$(jq '.mcpServers | length' "$claude_config_file")
                print_info "設定済みMCPサーバ数: $server_count"
                
                # サーバ一覧の表示
                print_info "設定済みMCPサーバ:"
                jq -r '.mcpServers | keys[]' "$claude_config_file" | sed 's/^/  - /'
            else
                print_error "JSON構文エラーがあります"
                return 1
            fi
        else
            print_warning "jqがないため詳細確認をスキップ"
        fi
    else
        print_error "Claude設定ファイルが見つかりません: $claude_config_file"
        return 1
    fi
    
    # 環境変数ファイルの確認
    local env_file="$(pwd)/.mcp/.env"
    if [[ -f "$env_file" ]]; then
        print_success "環境変数ファイル存在: $env_file"
    else
        print_warning "環境変数ファイルが見つかりません: $env_file"
    fi
}

# MCPサーバテスト
test_mcp_servers() {
    print_header "MCPサーバ動作テスト"
    
    # 利用可能なサーバのテスト
    local servers=(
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
    
    for server in "${servers[@]}"; do
        print_info "テスト中: $server"
        
        # uv tool list で確認
        if uv tool list | grep -q "$server" 2>/dev/null; then
            print_success "  インストール済み: $server"
        else
            print_warning "  未インストール: $server"
            print_info "  インストール: uvx install $server"
        fi
    done
}

# Claude CLI デバッグ実行
claude_debug() {
    local prompt="$1"
    
    if [[ -z "$prompt" ]]; then
        prompt="MCPサーバの接続状況を確認してください"
    fi
    
    print_header "Claude CLI デバッグ実行"
    print_info "プロンプト: $prompt"
    
    # 環境変数の設定
    export PATH="$HOME/.local/bin:$PATH"
    
    # Claude CLI の実行
    print_info "Claude CLI を実行しています..."
    
    if echo "$prompt" | claude --mcp-debug; then
        print_success "Claude CLI デバッグが正常に実行されました"
    else
        print_error "Claude CLI デバッグでエラーが発生しました"
        
        print_info "トラブルシューティング:"
        print_info "1. Claude Desktop が起動していることを確認"
        print_info "2. MCP設定ファイルの構文を確認"
        print_info "3. MCPサーバがインストールされていることを確認"
        print_info "4. 環境変数が正しく設定されていることを確認"
    fi
}

# 一般的な問題の修正
fix_common_issues() {
    print_header "一般的な問題の修正"
    
    # uvx のインストール確認
    if ! command -v uvx &> /dev/null; then
        print_info "uvx をインストールしています..."
        curl -LsSf https://astral.sh/uv/install.sh | sh
        export PATH="$HOME/.local/bin:$PATH"
        print_success "uvx をインストールしました"
    fi
    
    # Claude設定ディレクトリの作成
    local claude_config_dir
    if [[ "$OSTYPE" == "darwin"* ]]; then
        claude_config_dir="$HOME/Library/Application Support/Claude"
    else
        claude_config_dir="$HOME/.config/Claude"
    fi
    
    if [[ ! -d "$claude_config_dir" ]]; then
        mkdir -p "$claude_config_dir"
        print_success "Claude設定ディレクトリを作成しました: $claude_config_dir"
    fi
    
    # 基本的なMCPサーバのインストール
    local basic_servers=(
        "mcp-server-filesystem"
        "mcp-server-sqlite"
    )
    
    for server in "${basic_servers[@]}"; do
        if ! uv tool list | grep -q "$server" 2>/dev/null; then
            print_info "$server をインストールしています..."
            uvx install "$server"
            print_success "$server をインストールしました"
        fi
    done
    
    print_success "一般的な問題の修正が完了しました"
}

# Claude Desktop ログ確認
check_logs() {
    print_header "Claude Desktop ログ確認"
    
    local log_dir
    if [[ "$OSTYPE" == "darwin"* ]]; then
        log_dir="$HOME/Library/Logs/Claude"
    else
        log_dir="$HOME/.local/share/Claude/logs"
    fi
    
    if [[ -d "$log_dir" ]]; then
        print_success "ログディレクトリ: $log_dir"
        
        # 最新のログファイルを表示
        local latest_log=$(find "$log_dir" -name "*.log" -type f -exec ls -t {} + 2>/dev/null | head -n1)
        
        if [[ -n "$latest_log" ]]; then
            print_info "最新のログファイル: $latest_log"
            print_info "最新10行:"
            tail -n 10 "$latest_log" || print_warning "ログの読み込みに失敗しました"
        else
            print_warning "ログファイルが見つかりません"
        fi
    else
        print_warning "ログディレクトリが見つかりません: $log_dir"
    fi
}

# メイン実行
main() {
    local command="$1"
    shift
    
    case "$command" in
        check-env)
            check_environment
            ;;
        check-config)
            check_config
            ;;
        test-servers)
            test_mcp_servers
            ;;
        claude-debug)
            claude_debug "$*"
            ;;
        fix-common)
            fix_common_issues
            ;;
        logs)
            check_logs
            ;;
        ""|--help|-h)
            usage
            ;;
        *)
            print_error "不明なコマンド: $command"
            usage
            exit 1
            ;;
    esac
}

# スクリプト実行
main "$@"