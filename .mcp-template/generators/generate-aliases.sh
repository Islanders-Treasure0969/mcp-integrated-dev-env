#!/bin/bash

# MCP開発環境用のエイリアス生成スクリプト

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
    echo "  --shell SHELL           シェルタイプ (bash, zsh, fish)"
    echo "  --install               エイリアスをシェル設定に追加"
    echo "  --remove                エイリアスをシェル設定から削除"
    echo "  --output FILE           出力ファイルを指定"
    echo ""
    echo "例:"
    echo "  $0 --shell zsh --install"
    echo "  $0 --output ~/.mcp-aliases"
}

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(dirname "$SCRIPT_DIR")"

# デフォルト値
SHELL_TYPE="bash"
INSTALL_MODE=false
REMOVE_MODE=false
OUTPUT_FILE=""

# 引数解析
while [[ $# -gt 0 ]]; do
    case $1 in
        --shell)
            SHELL_TYPE="$2"
            shift 2
            ;;
        --install)
            INSTALL_MODE=true
            shift
            ;;
        --remove)
            REMOVE_MODE=true
            shift
            ;;
        --output)
            OUTPUT_FILE="$2"
            shift 2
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

# シェル設定ファイルの決定
get_shell_config_file() {
    case $SHELL_TYPE in
        bash)
            echo "$HOME/.bashrc"
            ;;
        zsh)
            echo "$HOME/.zshrc"
            ;;
        fish)
            echo "$HOME/.config/fish/config.fish"
            ;;
        *)
            print_error "サポートされていないシェル: $SHELL_TYPE"
            exit 1
            ;;
    esac
}

# エイリアス生成
generate_aliases() {
    local shell_type="$1"
    
    case $shell_type in
        bash|zsh)
            cat << 'EOF'
# MCP統合開発環境用エイリアス

# === MCPプロジェクト管理 ===
alias mcplist="$HOME/.mcp-template/generators/mcp-project-manager.sh list"
alias mcpswitch="$HOME/.mcp-template/generators/mcp-project-manager.sh switch"
alias mcpstatus="$HOME/.mcp-template/generators/mcp-project-manager.sh status"
alias mcpsync="$HOME/.mcp-template/generators/mcp-project-manager.sh sync"
alias mcpbackup="$HOME/.mcp-template/generators/mcp-project-manager.sh backup"
alias mcpcleanup="$HOME/.mcp-template/generators/mcp-project-manager.sh cleanup"

# === プロジェクト作成 ===
alias mcpnew="$HOME/.mcp-template/generators/bootstrap-project.sh"
alias mcpnew-data="$HOME/.mcp-template/generators/bootstrap-project.sh --type data-engineering"
alias mcpnew-web="$HOME/.mcp-template/generators/bootstrap-project.sh --type web-development"
alias mcpnew-ds="$HOME/.mcp-template/generators/bootstrap-project.sh --type data-science"
alias mcpnew-general="$HOME/.mcp-template/generators/bootstrap-project.sh --type general"

# === グローバル設定管理 ===
alias mcpglobal="$HOME/.mcp-template/generators/setup-global-mcp.sh"
alias mcpcheck="$HOME/.mcp-template/generators/setup-global-mcp.sh --check"
alias mcpglobal-backup="$HOME/.mcp-template/generators/setup-global-mcp.sh --backup"
alias mcpglobal-restore="$HOME/.mcp-template/generators/setup-global-mcp.sh --restore"

# === MCP サーバ管理 ===
alias mcpinstall="$HOME/.mcp-template/../scripts/setup-extended-mcp.sh"
alias mcpinstall-all="$HOME/.mcp-template/../scripts/setup-extended-mcp.sh --all"
alias mcpinstall-check="$HOME/.mcp-template/../scripts/setup-extended-mcp.sh --check"

# === 便利なショートカット ===
alias mcpcd='cd $(mcpstatus | grep "パス:" | cut -d" " -f2)'
alias mcpenv='nano $(pwd)/.mcp/.env'
alias mcpconfig='nano $(pwd)/.mcp/claude_desktop_config.json'

# === Claude Desktop操作 ===
alias claude-restart='osascript -e "quit app \"Claude\"" && sleep 2 && open -a "Claude"'
alias claude-logs='tail -f ~/Library/Logs/Claude/mcp*.log'
alias claude-config='open ~/Library/Application\ Support/Claude/'

# === 統合ワークフロー ===
alias mcpworkflow="$HOME/.mcp-template/../scripts/integrated-workflow.sh"
alias mcpdeploy="$HOME/.mcp-template/../scripts/integrated-workflow.sh deploy"
alias mcptest="$HOME/.mcp-template/../scripts/integrated-workflow.sh test"

# === プロジェクト情報表示 ===
mcpinfo() {
    echo "🎯 現在のMCPプロジェクト情報:"
    mcpstatus
    echo ""
    echo "📁 プロジェクト一覧:"
    mcplist
}

# === 新規プロジェクト作成ヘルパー ===
mcpcreate() {
    local name="$1"
    local type="$2"
    local path="${3:-$HOME/projects}"
    
    if [[ -z "$name" || -z "$type" ]]; then
        echo "使用方法: mcpcreate <project-name> <type> [path]"
        echo "タイプ: data-engineering, web-development, data-science, general"
        return 1
    fi
    
    mcpnew --name "$name" --type "$type" --path "$path"
    mcpsync
    mcpswitch "$name"
}

# === 環境変数設定ヘルパー ===
mcpsetenv() {
    local key="$1"
    local value="$2"
    
    if [[ -z "$key" || -z "$value" ]]; then
        echo "使用方法: mcpsetenv <KEY> <VALUE>"
        return 1
    fi
    
    if [[ -f "$(pwd)/.mcp/.env" ]]; then
        echo "$key=$value" >> "$(pwd)/.mcp/.env"
        echo "✅ 環境変数を設定しました: $key"
    else
        echo "❌ .mcp/.env ファイルが見つかりません"
        return 1
    fi
}

# === 設定確認ヘルパー ===
mcpverify() {
    echo "🔍 MCP環境確認中..."
    
    # プロジェクト状況確認
    mcpstatus
    
    # MCPサーバ確認
    echo ""
    echo "🔧 MCPサーバ確認:"
    mcpinstall-check
    
    # Claude Desktop設定確認
    echo ""
    echo "🖥️ Claude Desktop設定:"
    if [[ -f ~/Library/Application\ Support/Claude/claude_desktop_config.json ]]; then
        echo "✅ Claude Desktop設定ファイル存在"
    else
        echo "❌ Claude Desktop設定ファイルが見つかりません"
    fi
}
EOF
            ;;
        fish)
            cat << 'EOF'
# MCP統合開発環境用エイリアス（Fish Shell）

# === MCPプロジェクト管理 ===
alias mcplist "$HOME/.mcp-template/generators/mcp-project-manager.sh list"
alias mcpswitch "$HOME/.mcp-template/generators/mcp-project-manager.sh switch"
alias mcpstatus "$HOME/.mcp-template/generators/mcp-project-manager.sh status"
alias mcpsync "$HOME/.mcp-template/generators/mcp-project-manager.sh sync"
alias mcpbackup "$HOME/.mcp-template/generators/mcp-project-manager.sh backup"
alias mcpcleanup "$HOME/.mcp-template/generators/mcp-project-manager.sh cleanup"

# === プロジェクト作成 ===
alias mcpnew "$HOME/.mcp-template/generators/bootstrap-project.sh"
alias mcpnew-data "$HOME/.mcp-template/generators/bootstrap-project.sh --type data-engineering"
alias mcpnew-web "$HOME/.mcp-template/generators/bootstrap-project.sh --type web-development"
alias mcpnew-ds "$HOME/.mcp-template/generators/bootstrap-project.sh --type data-science"
alias mcpnew-general "$HOME/.mcp-template/generators/bootstrap-project.sh --type general"

# === グローバル設定管理 ===
alias mcpglobal "$HOME/.mcp-template/generators/setup-global-mcp.sh"
alias mcpcheck "$HOME/.mcp-template/generators/setup-global-mcp.sh --check"
alias mcpglobal-backup "$HOME/.mcp-template/generators/setup-global-mcp.sh --backup"
alias mcpglobal-restore "$HOME/.mcp-template/generators/setup-global-mcp.sh --restore"

# === MCP サーバ管理 ===
alias mcpinstall "$HOME/.mcp-template/../scripts/setup-extended-mcp.sh"
alias mcpinstall-all "$HOME/.mcp-template/../scripts/setup-extended-mcp.sh --all"
alias mcpinstall-check "$HOME/.mcp-template/../scripts/setup-extended-mcp.sh --check"

# === 便利なショートカット ===
alias mcpenv "nano (pwd)/.mcp/.env"
alias mcpconfig "nano (pwd)/.mcp/claude_desktop_config.json"

# === Claude Desktop操作 ===
alias claude-restart 'osascript -e "quit app \"Claude\""; and sleep 2; and open -a "Claude"'
alias claude-logs 'tail -f ~/Library/Logs/Claude/mcp*.log'
alias claude-config 'open ~/Library/Application\ Support/Claude/'

# === 関数（Fish用） ===
function mcpinfo
    echo "🎯 現在のMCPプロジェクト情報:"
    mcpstatus
    echo ""
    echo "📁 プロジェクト一覧:"
    mcplist
end

function mcpcreate
    set name $argv[1]
    set type $argv[2]
    set path $argv[3]
    
    if test -z "$path"
        set path "$HOME/projects"
    end
    
    if test -z "$name"; or test -z "$type"
        echo "使用方法: mcpcreate <project-name> <type> [path]"
        echo "タイプ: data-engineering, web-development, data-science, general"
        return 1
    end
    
    mcpnew --name "$name" --type "$type" --path "$path"
    mcpsync
    mcpswitch "$name"
end
EOF
            ;;
    esac
}

# エイリアスをシェル設定に追加
install_aliases() {
    local shell_config_file=$(get_shell_config_file)
    local aliases_content=$(generate_aliases "$SHELL_TYPE")
    
    print_header "エイリアスインストール"
    
    # バックアップ作成
    if [[ -f "$shell_config_file" ]]; then
        cp "$shell_config_file" "${shell_config_file}.backup.$(date +%Y%m%d_%H%M%S)"
        print_success "設定ファイルをバックアップしました: ${shell_config_file}.backup.*"
    fi
    
    # エイリアスセクションの確認
    if grep -q "# MCP統合開発環境用エイリアス" "$shell_config_file" 2>/dev/null; then
        print_warning "MCPエイリアスが既に存在します。上書きしますか？ (y/N)"
        read -r response
        if [[ "$response" != "y" && "$response" != "Y" ]]; then
            print_info "インストールをキャンセルしました"
            return 0
        fi
        
        # 既存のMCPエイリアスを削除
        if [[ "$SHELL_TYPE" == "bash" || "$SHELL_TYPE" == "zsh" ]]; then
            sed -i.tmp '/# MCP統合開発環境用エイリアス/,/^$/d' "$shell_config_file"
        else
            sed -i.tmp '/# MCP統合開発環境用エイリアス（Fish Shell）/,/^$/d' "$shell_config_file"
        fi
        rm -f "${shell_config_file}.tmp"
    fi
    
    # エイリアスを追加
    echo "" >> "$shell_config_file"
    echo "$aliases_content" >> "$shell_config_file"
    
    print_success "エイリアスを $shell_config_file に追加しました"
    print_info "以下のコマンドで設定を反映してください："
    
    case $SHELL_TYPE in
        bash)
            print_info "source ~/.bashrc"
            ;;
        zsh)
            print_info "source ~/.zshrc"
            ;;
        fish)
            print_info "source ~/.config/fish/config.fish"
            ;;
    esac
}

# エイリアスをシェル設定から削除
remove_aliases() {
    local shell_config_file=$(get_shell_config_file)
    
    print_header "エイリアス削除"
    
    if [[ ! -f "$shell_config_file" ]]; then
        print_error "設定ファイルが見つかりません: $shell_config_file"
        return 1
    fi
    
    # バックアップ作成
    cp "$shell_config_file" "${shell_config_file}.backup.$(date +%Y%m%d_%H%M%S)"
    print_success "設定ファイルをバックアップしました"
    
    # MCPエイリアスを削除
    if [[ "$SHELL_TYPE" == "bash" || "$SHELL_TYPE" == "zsh" ]]; then
        sed -i.tmp '/# MCP統合開発環境用エイリアス/,/^$/d' "$shell_config_file"
    else
        sed -i.tmp '/# MCP統合開発環境用エイリアス（Fish Shell）/,/^$/d' "$shell_config_file"
    fi
    rm -f "${shell_config_file}.tmp"
    
    print_success "MCPエイリアスを削除しました"
}

# ファイルに出力
output_to_file() {
    local output_file="$1"
    local aliases_content=$(generate_aliases "$SHELL_TYPE")
    
    print_header "エイリアスファイル生成"
    
    echo "$aliases_content" > "$output_file"
    print_success "エイリアスを $output_file に出力しました"
    
    print_info "以下のコマンドで読み込むことができます："
    print_info "source $output_file"
}

# 使用可能なエイリアス一覧表示
show_available_aliases() {
    print_header "利用可能なMCPエイリアス"
    
    cat << 'EOF'
📋 プロジェクト管理:
  mcplist          - プロジェクト一覧表示
  mcpswitch <name> - プロジェクト切り替え
  mcpstatus        - 現在のプロジェクト状況
  mcpsync          - プロジェクト設定同期
  mcpbackup        - 設定バックアップ
  mcpcleanup       - 不要設定削除

🎯 プロジェクト作成:
  mcpnew           - 新規プロジェクト作成
  mcpnew-data      - データエンジニアリング用
  mcpnew-web       - Web開発用
  mcpnew-ds        - データサイエンス用
  mcpnew-general   - 汎用開発用
  mcpcreate        - ヘルパー関数

⚙️ グローバル設定:
  mcpglobal        - グローバル設定セットアップ
  mcpcheck         - 設定確認
  mcpglobal-backup - グローバル設定バックアップ
  mcpglobal-restore- グローバル設定復元

🔧 MCPサーバ管理:
  mcpinstall       - MCPサーバインストール
  mcpinstall-all   - 全MCPサーバインストール
  mcpinstall-check - インストール状況確認

💻 Claude Desktop:
  claude-restart   - Claude Desktop再起動
  claude-logs      - MCPログ確認
  claude-config    - 設定フォルダ開く

🛠️ ユーティリティ:
  mcpinfo          - 環境情報表示
  mcpverify        - 設定検証
  mcpenv           - 環境変数編集
  mcpconfig        - MCP設定編集
  mcpcd            - プロジェクトディレクトリに移動
EOF
}

# メイン実行
main() {
    if [[ "$REMOVE_MODE" == true ]]; then
        remove_aliases
        return 0
    fi
    
    if [[ -n "$OUTPUT_FILE" ]]; then
        output_to_file "$OUTPUT_FILE"
        return 0
    fi
    
    if [[ "$INSTALL_MODE" == true ]]; then
        install_aliases
        return 0
    fi
    
    # デフォルト: エイリアス一覧表示
    show_available_aliases
    echo ""
    print_info "エイリアスをインストールするには: $0 --shell $SHELL_TYPE --install"
}

# スクリプト実行
main "$@"