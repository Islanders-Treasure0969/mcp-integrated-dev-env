#!/bin/bash

# グローバルMCP設定セットアップスクリプト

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
    echo "  --backup              既存設定をバックアップ"
    echo "  --restore             バックアップから復元"
    echo "  --update              既存設定を更新"
    echo "  --check               現在の設定を確認"
    echo ""
    echo "例:"
    echo "  $0                    # グローバル設定をセットアップ"
    echo "  $0 --backup          # 既存設定をバックアップしてからセットアップ"
    echo "  $0 --check           # 現在の設定を確認"
}

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(dirname "$SCRIPT_DIR")"

# Claude Desktop設定パス
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    CLAUDE_CONFIG_DIR="$HOME/Library/Application Support/Claude"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
else
    # Windows (WSL)
    CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
fi

CLAUDE_CONFIG_FILE="$CLAUDE_CONFIG_DIR/claude_desktop_config.json"
GLOBAL_ENV_DIR="$HOME/.config/mcp"
GLOBAL_ENV_FILE="$GLOBAL_ENV_DIR/.env"

# バックアップディレクトリ
BACKUP_DIR="$HOME/.mcp-backups"

# デフォルト値
BACKUP_MODE=false
RESTORE_MODE=false
UPDATE_MODE=false
CHECK_MODE=false

# 引数解析
while [[ $# -gt 0 ]]; do
    case $1 in
        --backup)
            BACKUP_MODE=true
            shift
            ;;
        --restore)
            RESTORE_MODE=true
            shift
            ;;
        --update)
            UPDATE_MODE=true
            shift
            ;;
        --check)
            CHECK_MODE=true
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

# 現在の設定確認
check_current_config() {
    print_header "現在のMCP設定確認"
    
    # Claude Desktop設定
    if [[ -f "$CLAUDE_CONFIG_FILE" ]]; then
        print_success "Claude Desktop設定ファイル存在: $CLAUDE_CONFIG_FILE"
        
        if command -v jq &> /dev/null; then
            echo "現在のMCPサーバ:"
            jq -r '.mcpServers | keys[]' "$CLAUDE_CONFIG_FILE" 2>/dev/null | sed 's/^/  - /' || echo "  (解析できませんでした)"
        else
            print_warning "jqがインストールされていません。詳細確認にはjqが必要です"
        fi
    else
        print_warning "Claude Desktop設定ファイルが見つかりません: $CLAUDE_CONFIG_FILE"
    fi
    
    # グローバル環境変数
    if [[ -f "$GLOBAL_ENV_FILE" ]]; then
        print_success "グローバル環境変数ファイル存在: $GLOBAL_ENV_FILE"
    else
        print_warning "グローバル環境変数ファイルが見つかりません: $GLOBAL_ENV_FILE"
    fi
    
    # MCPサーバのインストール状況
    print_info "MCPサーバインストール状況:"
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
        if command -v uvx &> /dev/null && uvx list | grep -q "$server" 2>/dev/null; then
            print_success "  $server"
        else
            print_warning "  $server (未インストール)"
        fi
    done
}

# バックアップ作成
create_backup() {
    print_header "設定バックアップ作成"
    
    local backup_timestamp=$(date '+%Y%m%d_%H%M%S')
    local backup_path="$BACKUP_DIR/backup_$backup_timestamp"
    
    mkdir -p "$backup_path"
    
    # Claude Desktop設定をバックアップ
    if [[ -f "$CLAUDE_CONFIG_FILE" ]]; then
        cp "$CLAUDE_CONFIG_FILE" "$backup_path/claude_desktop_config.json"
        print_success "Claude Desktop設定をバックアップしました"
    fi
    
    # グローバル環境変数をバックアップ
    if [[ -f "$GLOBAL_ENV_FILE" ]]; then
        cp "$GLOBAL_ENV_FILE" "$backup_path/.env"
        print_success "グローバル環境変数をバックアップしました"
    fi
    
    print_success "バックアップを作成しました: $backup_path"
    
    # バックアップ一覧表示
    print_info "利用可能なバックアップ:"
    ls -la "$BACKUP_DIR" | grep backup_ | awk '{print "  " $9 " (" $6 " " $7 " " $8 ")"}'
}

# バックアップから復元
restore_backup() {
    print_header "バックアップからの復元"
    
    if [[ ! -d "$BACKUP_DIR" ]]; then
        print_error "バックアップディレクトリが見つかりません: $BACKUP_DIR"
        exit 1
    fi
    
    # 利用可能なバックアップを表示
    print_info "利用可能なバックアップ:"
    local backups=($(ls "$BACKUP_DIR" | grep backup_ | sort -r))
    
    if [[ ${#backups[@]} -eq 0 ]]; then
        print_error "バックアップが見つかりません"
        exit 1
    fi
    
    for i in "${!backups[@]}"; do
        echo "  $((i+1)): ${backups[i]}"
    done
    
    # ユーザーに選択させる
    read -p "復元するバックアップの番号を入力してください (1-${#backups[@]}): " choice
    
    if [[ ! "$choice" =~ ^[0-9]+$ ]] || [[ "$choice" -lt 1 ]] || [[ "$choice" -gt ${#backups[@]} ]]; then
        print_error "無効な選択です"
        exit 1
    fi
    
    local selected_backup="${backups[$((choice-1))]}"
    local backup_path="$BACKUP_DIR/$selected_backup"
    
    print_info "復元中: $selected_backup"
    
    # Claude Desktop設定を復元
    if [[ -f "$backup_path/claude_desktop_config.json" ]]; then
        mkdir -p "$CLAUDE_CONFIG_DIR"
        cp "$backup_path/claude_desktop_config.json" "$CLAUDE_CONFIG_FILE"
        print_success "Claude Desktop設定を復元しました"
    fi
    
    # グローバル環境変数を復元
    if [[ -f "$backup_path/.env" ]]; then
        mkdir -p "$GLOBAL_ENV_DIR"
        cp "$backup_path/.env" "$GLOBAL_ENV_FILE"
        print_success "グローバル環境変数を復元しました"
    fi
    
    print_success "復元が完了しました"
}

# グローバル設定のセットアップ
setup_global_config() {
    print_header "グローバルMCP設定セットアップ"
    
    # Claude Desktop設定ディレクトリ作成
    mkdir -p "$CLAUDE_CONFIG_DIR"
    
    # グローバル環境変数ディレクトリ作成
    mkdir -p "$GLOBAL_ENV_DIR"
    
    # グローバルMCP設定を生成
    local temp_config=$(mktemp)
    cp "$TEMPLATE_DIR/configs/global-mcp-config.json" "$temp_config"
    
    # プレースホルダーを置換
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s|{{PROJECT_ROOT}}|PROJECT_ROOT_PLACEHOLDER|g" "$temp_config"
    else
        sed -i "s|{{PROJECT_ROOT}}|PROJECT_ROOT_PLACEHOLDER|g" "$temp_config"
    fi
    
    if [[ "$UPDATE_MODE" == true && -f "$CLAUDE_CONFIG_FILE" ]]; then
        # 既存設定とマージ
        print_info "既存設定を更新します..."
        
        if command -v jq &> /dev/null; then
            # jqを使って設定をマージ
            local existing_config=$(cat "$CLAUDE_CONFIG_FILE")
            local new_config=$(cat "$temp_config")
            
            echo "$existing_config" | jq --argjson new "$new_config" '.mcpServers += $new.mcpServers' > "$CLAUDE_CONFIG_FILE"
            print_success "既存設定に新しいMCPサーバを追加しました"
        else
            print_warning "jqがインストールされていません。手動で設定をマージしてください"
            cp "$temp_config" "${CLAUDE_CONFIG_FILE}.new"
            print_info "新しい設定を ${CLAUDE_CONFIG_FILE}.new に保存しました"
        fi
    else
        # 新規作成または上書き
        cp "$temp_config" "$CLAUDE_CONFIG_FILE"
        print_success "Claude Desktop設定を作成しました: $CLAUDE_CONFIG_FILE"
    fi
    
    rm "$temp_config"
    
    # グローバル環境変数の作成
    if [[ ! -f "$GLOBAL_ENV_FILE" ]]; then
        cp "$TEMPLATE_DIR/configs/global-env-template" "$GLOBAL_ENV_FILE"
        print_success "グローバル環境変数テンプレートを作成しました: $GLOBAL_ENV_FILE"
        print_warning "環境変数ファイルを編集して実際の値を設定してください"
    else
        print_info "グローバル環境変数ファイルは既に存在します: $GLOBAL_ENV_FILE"
    fi
}

# セットアップ後のガイダンス
show_setup_guidance() {
    print_header "セットアップ完了"
    
    echo ""
    echo "🎉 グローバルMCP設定が完了しました！"
    echo ""
    echo "📁 設定ファイル場所:"
    echo "  - Claude Desktop: $CLAUDE_CONFIG_FILE"
    echo "  - グローバル環境変数: $GLOBAL_ENV_FILE"
    echo ""
    echo "🔧 次のステップ:"
    echo ""
    echo "1. 環境変数を設定:"
    echo "   nano $GLOBAL_ENV_FILE"
    echo ""
    echo "2. Claude Desktopを再起動"
    echo ""
    echo "3. MCPサーバが未インストールの場合:"
    echo "   ./scripts/setup-extended-mcp.sh --all"
    echo ""
    echo "4. 新しいプロジェクト作成:"
    echo "   ./.mcp-template/generators/bootstrap-project.sh --name my-project --type data-engineering --path ~/projects"
    echo ""
    echo "🧪 テスト:"
    echo '   Claude Desktopで「利用可能なMCPサーバを確認してください」と聞いてみてください'
    echo ""
    echo "🔄 設定管理コマンド:"
    echo "  - 設定確認: $0 --check"
    echo "  - バックアップ: $0 --backup"
    echo "  - 復元: $0 --restore"
    echo "  - 更新: $0 --update"
    echo ""
}

# メイン実行
main() {
    # チェックモード
    if [[ "$CHECK_MODE" == true ]]; then
        check_current_config
        exit 0
    fi
    
    # 復元モード
    if [[ "$RESTORE_MODE" == true ]]; then
        restore_backup
        exit 0
    fi
    
    print_header "グローバルMCP設定セットアップ開始"
    
    # バックアップ作成
    if [[ "$BACKUP_MODE" == true ]]; then
        create_backup
    fi
    
    # グローバル設定セットアップ
    setup_global_config
    
    # 現在の設定確認
    check_current_config
    
    # ガイダンス表示
    show_setup_guidance
    
    print_header "グローバルMCP設定セットアップ完了"
}

# スクリプト実行
main "$@"