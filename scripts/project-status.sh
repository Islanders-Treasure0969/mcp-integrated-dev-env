#!/bin/bash

# プロジェクト状況確認スクリプト

set -e

# 色付きメッセージ用の関数
print_header() {
    echo ""
    echo "=================================================="
    echo "$1"
    echo "=================================================="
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

print_info() {
    echo "ℹ️  $1"
}

# プロジェクト構造確認
check_project_structure() {
    print_header "プロジェクト構造確認"
    
    # 必要なディレクトリ
    required_dirs=(
        "terraform"
        "dbt"
        ".mcp"
        "scripts"
        "docs"
        ".github/workflows"
    )
    
    for dir in "${required_dirs[@]}"; do
        if [ -d "$dir" ]; then
            print_success "ディレクトリ存在: $dir"
        else
            print_error "ディレクトリ不足: $dir"
        fi
    done
    
    # 必要なファイル
    required_files=(
        "README.md"
        ".mcp/claude_desktop_config.json"
        ".mcp/.env.example"
        "terraform/aws-main.tf"
        "terraform/terraform.tfvars.example"
        "dbt/dbt_project.yml"
        "dbt/profiles.yml.example"
        "scripts/integrated-workflow.sh"
        ".github/workflows/terraform-ci.yml"
        ".github/workflows/dbt-ci.yml"
        ".github/workflows/integration.yml"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            print_success "ファイル存在: $file"
        else
            print_error "ファイル不足: $file"
        fi
    done
}

# 環境確認
check_environment() {
    print_header "環境確認"
    
    # Python
    if command -v python3 &> /dev/null; then
        python_version=$(python3 --version)
        print_success "Python: $python_version"
    else
        print_error "Python3がインストールされていません"
    fi
    
    # uv
    if command -v uv &> /dev/null; then
        uv_version=$(uv --version)
        print_success "uv: $uv_version"
    else
        print_warning "uvがインストールされていません"
    fi
    
    # AWS CLI
    if command -v aws &> /dev/null; then
        aws_version=$(aws --version)
        print_success "AWS CLI: $aws_version"
        
        # AWS認証確認
        if aws sts get-caller-identity &> /dev/null; then
            aws_identity=$(aws sts get-caller-identity --query 'Arn' --output text)
            print_success "AWS認証: $aws_identity"
        else
            print_warning "AWS認証が設定されていません"
        fi
    else
        print_error "AWS CLIがインストールされていません"
    fi
    
    # Terraform
    if command -v terraform &> /dev/null; then
        terraform_version=$(terraform version | head -n1)
        print_success "Terraform: $terraform_version"
    else
        print_error "Terraformがインストールされていません"
    fi
    
    # dbt
    if command -v dbt &> /dev/null; then
        dbt_version=$(dbt --version | head -n1)
        print_success "dbt: $dbt_version"
    else
        print_warning "dbtがインストールされていません"
    fi
}

# MCP設定確認
check_mcp_config() {
    print_header "MCP設定確認"
    
    # Claude Desktop設定ファイル
    claude_config="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
    if [ -f "$claude_config" ]; then
        print_success "Claude Desktop設定ファイル存在"
        print_info "場所: $claude_config"
    else
        print_warning "Claude Desktop設定ファイルが見つかりません"
        print_info "期待される場所: $claude_config"
    fi
    
    # 環境変数ファイル
    if [ -f ".mcp/.env" ]; then
        print_success ".env ファイル存在"
    else
        print_warning ".env ファイルが作成されていません"
        print_info "以下を実行してください: cp .mcp/.env.example .mcp/.env"
    fi
    
    # MCPサーバの可用性確認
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
            print_success "MCPサーバーインストール済み: $server"
        else
            print_warning "MCPサーバー未インストール: $server"
        fi
    done
}

# Terraform状態確認
check_terraform() {
    print_header "Terraform状態確認"
    
    cd terraform 2>/dev/null || {
        print_error "terraformディレクトリが見つかりません"
        return
    }
    
    # terraform.tfvars確認
    if [ -f "terraform.tfvars" ]; then
        print_success "terraform.tfvars ファイル存在"
    else
        print_warning "terraform.tfvars ファイルが作成されていません"
        print_info "以下を実行してください: cp terraform.tfvars.example terraform.tfvars"
    fi
    
    # Terraform初期化状態
    if [ -d ".terraform" ]; then
        print_success "Terraform初期化済み"
        
        # 設定検証
        if terraform validate &> /dev/null; then
            print_success "Terraform設定は有効です"
        else
            print_warning "Terraform設定に問題があります"
        fi
    else
        print_warning "Terraformが初期化されていません"
        print_info "以下を実行してください: terraform init"
    fi
    
    cd .. || exit
}

# dbt状態確認
check_dbt() {
    print_header "dbt状態確認"
    
    cd dbt 2>/dev/null || {
        print_error "dbtディレクトリが見つかりません"
        return
    }
    
    # profiles.yml確認
    if [ -f "$HOME/.dbt/profiles.yml" ]; then
        print_success "dbt profiles.yml ファイル存在"
    else
        print_warning "dbt profiles.yml ファイルが作成されていません"
        print_info "以下を実行してください: cp profiles.yml.example ~/.dbt/profiles.yml"
    fi
    
    # dbt依存関係
    if [ -d "dbt_packages" ]; then
        print_success "dbt依存関係インストール済み"
    else
        print_warning "dbt依存関係がインストールされていません"
        print_info "以下を実行してください: dbt deps"
    fi
    
    # dbt接続テスト（環境変数が設定されている場合のみ）
    if command -v dbt &> /dev/null && [ -f "$HOME/.dbt/profiles.yml" ]; then
        if dbt debug --quiet &> /dev/null; then
            print_success "dbt接続テスト成功"
        else
            print_warning "dbt接続テストに失敗しました"
            print_info "以下を実行してください: dbt debug"
        fi
    fi
    
    cd .. || exit
}

# スクリプト実行権限確認
check_scripts() {
    print_header "スクリプト実行権限確認"
    
    scripts=(
        "scripts/setup-aws-mcp.sh"
        "scripts/setup-terraform-mcp.sh"
        "scripts/setup-dbt-mcp.sh"
        "scripts/integrated-workflow.sh"
        "scripts/project-status.sh"
    )
    
    for script in "${scripts[@]}"; do
        if [ -x "$script" ]; then
            print_success "実行権限あり: $script"
        else
            print_warning "実行権限なし: $script"
            print_info "以下を実行してください: chmod +x $script"
        fi
    done
}

# 推奨次ステップ
show_next_steps() {
    print_header "推奨次ステップ"
    
    echo ""
    echo "🚀 セットアップが完了していない項目がある場合："
    echo ""
    echo "1. 環境設定:"
    echo "   cp .mcp/.env.example .mcp/.env"
    echo "   # .envファイルを編集"
    echo ""
    echo "2. Terraform設定:"
    echo "   cp terraform/terraform.tfvars.example terraform/terraform.tfvars"
    echo "   # terraform.tfvarsファイルを編集"
    echo ""
    echo "3. dbt設定:"
    echo "   cp dbt/profiles.yml.example ~/.dbt/profiles.yml"
    echo "   # profiles.ymlファイルを編集"
    echo ""
    echo "4. MCPサーバーセットアップ:"
    echo "   ./scripts/setup-aws-mcp.sh"
    echo "   ./scripts/setup-terraform-mcp.sh"
    echo "   ./scripts/setup-dbt-mcp.sh"
    echo "   ./scripts/setup-extended-mcp.sh --all"
    echo ""
    echo "5. Claude Desktop設定:"
    echo "   cp .mcp/claude_desktop_config.json ~/Library/Application\\ Support/Claude/"
    echo "   # Claude Desktopを再起動"
    echo ""
    echo "6. 統合テスト:"
    echo "   ./scripts/integrated-workflow.sh setup dev"
    echo "   ./scripts/integrated-workflow.sh deploy dev"
    echo ""
    echo "📚 詳細な手順は docs/SETUP_GUIDE.md を参照してください"
    echo ""
}

# メイン実行
main() {
    print_header "MCP統合開発環境 - プロジェクト状況確認"
    
    check_project_structure
    check_environment
    check_mcp_config
    check_terraform
    check_dbt
    check_scripts
    show_next_steps
    
    print_header "確認完了"
    print_info "このスクリプトを定期的に実行して環境状態を確認してください"
}

# スクリプト実行
main "$@"