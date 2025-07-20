#!/bin/bash

# MCPマルチプロジェクト管理スクリプト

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
    echo "使用方法: $0 [コマンド] [オプション]"
    echo ""
    echo "コマンド:"
    echo "  list                  プロジェクト一覧表示"
    echo "  switch PROJECT        プロジェクトに切り替え"
    echo "  status                現在のプロジェクト状況"
    echo "  sync                  プロジェクト設定を同期"
    echo "  backup                全プロジェクトをバックアップ"
    echo "  restore               バックアップから復元"
    echo "  cleanup               不要な設定をクリーンアップ"
    echo ""
    echo "オプション:"
    echo "  --project-dir DIR     プロジェクトディレクトリを指定"
    echo "  --global              グローバル設定も含める"
    echo "  --dry-run             実際には実行せず確認のみ"
    echo ""
    echo "例:"
    echo "  $0 list"
    echo "  $0 switch my-analytics"
    echo "  $0 sync --global"
    echo "  $0 backup"
}

# 設定パス
if [[ "$OSTYPE" == "darwin"* ]]; then
    CLAUDE_CONFIG_DIR="$HOME/Library/Application Support/Claude"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
else
    CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
fi

CLAUDE_CONFIG_FILE="$CLAUDE_CONFIG_DIR/claude_desktop_config.json"
GLOBAL_ENV_DIR="$HOME/.config/mcp"
GLOBAL_ENV_FILE="$GLOBAL_ENV_DIR/.env"
PROJECT_REGISTRY="$HOME/.mcp-projects.json"

# デフォルト値
PROJECT_DIR="$HOME/projects"
INCLUDE_GLOBAL=false
DRY_RUN=false

# 引数解析
COMMAND=""
TARGET_PROJECT=""

while [[ $# -gt 0 ]]; do
    case $1 in
        list|switch|status|sync|backup|restore|cleanup)
            COMMAND="$1"
            if [[ "$1" == "switch" && -n "$2" && ! "$2" =~ ^-- ]]; then
                TARGET_PROJECT="$2"
                shift
            fi
            shift
            ;;
        --project-dir)
            PROJECT_DIR="$2"
            shift 2
            ;;
        --global)
            INCLUDE_GLOBAL=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ -z "$COMMAND" ]]; then
                print_error "不明なコマンド: $1"
                usage
                exit 1
            elif [[ "$COMMAND" == "switch" && -z "$TARGET_PROJECT" ]]; then
                TARGET_PROJECT="$1"
                shift
            else
                print_error "不明なオプション: $1"
                usage
                exit 1
            fi
            ;;
    esac
done

# プロジェクトレジストリの初期化
init_project_registry() {
    if [[ ! -f "$PROJECT_REGISTRY" ]]; then
        echo '{"projects": {}, "current": null, "last_updated": null}' > "$PROJECT_REGISTRY"
    fi
}

# プロジェクトを登録
register_project() {
    local project_name="$1"
    local project_path="$2"
    local project_type="$3"
    
    init_project_registry
    
    local temp_file=$(mktemp)
    
    if command -v jq &> /dev/null; then
        jq --arg name "$project_name" \
           --arg path "$project_path" \
           --arg type "$project_type" \
           --arg updated "$(date -Iseconds)" \
           '.projects[$name] = {
               "path": $path,
               "type": $type,
               "registered": $updated,
               "last_accessed": $updated
           } | .last_updated = $updated' \
           "$PROJECT_REGISTRY" > "$temp_file"
        mv "$temp_file" "$PROJECT_REGISTRY"
    else
        print_error "jqがインストールされていません"
        return 1
    fi
}

# プロジェクト一覧表示
list_projects() {
    print_header "MCPプロジェクト一覧"
    
    init_project_registry
    
    if [[ ! -f "$PROJECT_REGISTRY" ]]; then
        print_info "登録されたプロジェクトがありません"
        return
    fi
    
    if command -v jq &> /dev/null; then
        local current_project=$(jq -r '.current // "none"' "$PROJECT_REGISTRY")
        
        print_info "現在のプロジェクト: $current_project"
        echo ""
        
        echo "登録済みプロジェクト:"
        jq -r '.projects | to_entries[] | "\(.key) (\(.value.type)) - \(.value.path)"' "$PROJECT_REGISTRY" | while read -r line; do
            local project_name=$(echo "$line" | cut -d' ' -f1)
            if [[ "$project_name" == "$current_project" ]]; then
                echo "  → $line"
            else
                echo "    $line"
            fi
        done
    else
        print_error "jqがインストールされていません"
        return 1
    fi
    
    # プロジェクトディレクトリをスキャンして未登録プロジェクトを検出
    echo ""
    echo "未登録のMCPプロジェクト:"
    
    if [[ -d "$PROJECT_DIR" ]]; then
        find "$PROJECT_DIR" -maxdepth 2 -name ".mcp" -type d | while read -r mcp_dir; do
            local project_path=$(dirname "$mcp_dir")
            local project_name=$(basename "$project_path")
            
            # 既に登録済みかチェック
            local is_registered=false
            if command -v jq &> /dev/null; then
                is_registered=$(jq -r --arg path "$project_path" '.projects | to_entries[] | select(.value.path == $path) | .key' "$PROJECT_REGISTRY" | wc -l | tr -d ' ')
            fi
            
            if [[ "$is_registered" == "0" ]]; then
                echo "    $project_name - $project_path"
            fi
        done
    fi
}

# プロジェクトに切り替え
switch_project() {
    local project_name="$1"
    
    if [[ -z "$project_name" ]]; then
        print_error "プロジェクト名が指定されていません"
        usage
        exit 1
    fi
    
    init_project_registry
    
    # プロジェクト情報を取得
    local project_info
    if command -v jq &> /dev/null; then
        project_info=$(jq -r --arg name "$project_name" '.projects[$name] // empty' "$PROJECT_REGISTRY")
    else
        print_error "jqがインストールされていません"
        return 1
    fi
    
    if [[ -z "$project_info" || "$project_info" == "null" ]]; then
        print_error "プロジェクト '$project_name' が見つかりません"
        print_info "利用可能なプロジェクト:"
        list_projects
        exit 1
    fi
    
    local project_path=$(echo "$project_info" | jq -r '.path')
    local project_type=$(echo "$project_info" | jq -r '.type')
    
    print_header "プロジェクト切り替え: $project_name"
    
    # プロジェクトディレクトリの存在確認
    if [[ ! -d "$project_path" ]]; then
        print_error "プロジェクトディレクトリが見つかりません: $project_path"
        exit 1
    fi
    
    # MCP設定の存在確認
    local project_mcp_config="$project_path/.mcp/claude_desktop_config.json"
    if [[ ! -f "$project_mcp_config" ]]; then
        print_warning "プロジェクト固有のMCP設定が見つかりません: $project_mcp_config"
        print_info "グローバル設定のみを使用します"
    else
        # Claude Desktop設定を更新
        if [[ "$DRY_RUN" == true ]]; then
            print_info "[DRY RUN] Claude Desktop設定を更新します: $project_mcp_config → $CLAUDE_CONFIG_FILE"
        else
            mkdir -p "$CLAUDE_CONFIG_DIR"
            cp "$project_mcp_config" "$CLAUDE_CONFIG_FILE"
            print_success "Claude Desktop設定を更新しました"
        fi
    fi
    
    # 現在のプロジェクトを更新
    if [[ "$DRY_RUN" == false ]]; then
        local temp_file=$(mktemp)
        jq --arg name "$project_name" \
           --arg updated "$(date -Iseconds)" \
           '.current = $name | .projects[$name].last_accessed = $updated' \
           "$PROJECT_REGISTRY" > "$temp_file"
        mv "$temp_file" "$PROJECT_REGISTRY"
    fi
    
    print_success "プロジェクト '$project_name' に切り替えました"
    print_info "タイプ: $project_type"
    print_info "パス: $project_path"
    
    if [[ "$DRY_RUN" == false ]]; then
        print_warning "Claude Desktopを再起動してください"
    fi
}

# 現在のプロジェクト状況表示
show_status() {
    print_header "現在のプロジェクト状況"
    
    init_project_registry
    
    if command -v jq &> /dev/null; then
        local current_project=$(jq -r '.current // "none"' "$PROJECT_REGISTRY")
        
        if [[ "$current_project" == "none" || "$current_project" == "null" ]]; then
            print_info "現在アクティブなプロジェクトはありません"
            print_info "グローバル設定のみが有効です"
        else
            local project_info=$(jq -r --arg name "$current_project" '.projects[$name]' "$PROJECT_REGISTRY")
            local project_path=$(echo "$project_info" | jq -r '.path')
            local project_type=$(echo "$project_info" | jq -r '.type')
            local last_accessed=$(echo "$project_info" | jq -r '.last_accessed')
            
            print_success "現在のプロジェクト: $current_project"
            print_info "タイプ: $project_type"
            print_info "パス: $project_path"
            print_info "最終アクセス: $last_accessed"
        fi
    else
        print_error "jqがインストールされていません"
        return 1
    fi
    
    # Claude Desktop設定の確認
    echo ""
    if [[ -f "$CLAUDE_CONFIG_FILE" ]]; then
        print_success "Claude Desktop設定: $CLAUDE_CONFIG_FILE"
        
        if command -v jq &> /dev/null; then
            local server_count=$(jq '.mcpServers | length' "$CLAUDE_CONFIG_FILE" 2>/dev/null || echo "0")
            print_info "設定済みMCPサーバ数: $server_count"
        fi
    else
        print_warning "Claude Desktop設定が見つかりません"
    fi
    
    # グローバル環境変数の確認
    if [[ -f "$GLOBAL_ENV_FILE" ]]; then
        print_success "グローバル環境変数: $GLOBAL_ENV_FILE"
    else
        print_warning "グローバル環境変数が見つかりません"
    fi
}

# プロジェクト設定を同期
sync_projects() {
    print_header "プロジェクト設定同期"
    
    local projects_found=0
    
    # プロジェクトディレクトリをスキャン
    if [[ -d "$PROJECT_DIR" ]]; then
        find "$PROJECT_DIR" -maxdepth 2 -name ".mcp" -type d | while read -r mcp_dir; do
            local project_path=$(dirname "$mcp_dir")
            local project_name=$(basename "$project_path")
            
            # プロジェクトタイプを推測
            local project_type="general"
            if [[ -d "$project_path/terraform" && -d "$project_path/dbt" ]]; then
                project_type="data-engineering"
            elif [[ -d "$project_path/src" && -f "$project_path/package.json" ]]; then
                project_type="web-development"
            elif [[ -d "$project_path/notebooks" ]]; then
                project_type="data-science"
            fi
            
            print_info "プロジェクトを登録: $project_name ($project_type)"
            
            if [[ "$DRY_RUN" == false ]]; then
                register_project "$project_name" "$project_path" "$project_type"
            fi
            
            projects_found=$((projects_found + 1))
        done
    fi
    
    if [[ $projects_found -eq 0 ]]; then
        print_info "新しいプロジェクトは見つかりませんでした"
    else
        print_success "$projects_found 個のプロジェクトを同期しました"
    fi
}

# バックアップ作成
create_backup() {
    print_header "プロジェクト設定バックアップ"
    
    local backup_dir="$HOME/.mcp-backups/projects_$(date '+%Y%m%d_%H%M%S')"
    mkdir -p "$backup_dir"
    
    # プロジェクトレジストリをバックアップ
    if [[ -f "$PROJECT_REGISTRY" ]]; then
        cp "$PROJECT_REGISTRY" "$backup_dir/"
        print_success "プロジェクトレジストリをバックアップしました"
    fi
    
    # Claude Desktop設定をバックアップ
    if [[ -f "$CLAUDE_CONFIG_FILE" ]]; then
        cp "$CLAUDE_CONFIG_FILE" "$backup_dir/claude_desktop_config.json"
        print_success "Claude Desktop設定をバックアップしました"
    fi
    
    # グローバル環境変数をバックアップ
    if [[ -f "$GLOBAL_ENV_FILE" ]]; then
        mkdir -p "$backup_dir/.config/mcp"
        cp "$GLOBAL_ENV_FILE" "$backup_dir/.config/mcp/"
        print_success "グローバル環境変数をバックアップしました"
    fi
    
    print_success "バックアップが完了しました: $backup_dir"
}

# クリーンアップ
cleanup() {
    print_header "設定クリーンアップ"
    
    init_project_registry
    
    local cleaned=0
    
    # 存在しないプロジェクトを削除
    if command -v jq &> /dev/null; then
        local temp_file=$(mktemp)
        
        jq '.projects | to_entries[]' "$PROJECT_REGISTRY" | while read -r entry; do
            local project_name=$(echo "$entry" | jq -r '.key')
            local project_path=$(echo "$entry" | jq -r '.value.path')
            
            if [[ ! -d "$project_path" ]]; then
                print_info "存在しないプロジェクトを削除: $project_name ($project_path)"
                cleaned=$((cleaned + 1))
                
                if [[ "$DRY_RUN" == false ]]; then
                    jq --arg name "$project_name" 'del(.projects[$name])' "$PROJECT_REGISTRY" > "$temp_file"
                    mv "$temp_file" "$PROJECT_REGISTRY"
                fi
            fi
        done
    fi
    
    if [[ $cleaned -eq 0 ]]; then
        print_info "クリーンアップが必要な項目はありませんでした"
    else
        print_success "$cleaned 個の項目をクリーンアップしました"
    fi
}

# メイン実行
main() {
    if [[ -z "$COMMAND" ]]; then
        print_error "コマンドが指定されていません"
        usage
        exit 1
    fi
    
    case $COMMAND in
        list)
            list_projects
            ;;
        switch)
            switch_project "$TARGET_PROJECT"
            ;;
        status)
            show_status
            ;;
        sync)
            sync_projects
            ;;
        backup)
            create_backup
            ;;
        restore)
            print_info "復元機能は setup-global-mcp.sh --restore を使用してください"
            ;;
        cleanup)
            cleanup
            ;;
        *)
            print_error "不明なコマンド: $COMMAND"
            usage
            exit 1
            ;;
    esac
}

# スクリプト実行
main "$@"