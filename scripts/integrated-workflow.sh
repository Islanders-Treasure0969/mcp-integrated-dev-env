#!/bin/bash

# Terraform + dbt + Snowflake 統合ワークフロー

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

# 使用方法
usage() {
    echo "使用方法: $0 [コマンド] [環境]"
    echo ""
    echo "コマンド:"
    echo "  setup     - 初期セットアップ"
    echo "  deploy    - インフラとデータパイプラインをデプロイ"
    echo "  test      - テストの実行"
    echo "  docs      - ドキュメント生成"
    echo "  cleanup   - リソースのクリーンアップ"
    echo ""
    echo "環境:"
    echo "  dev       - 開発環境"
    echo "  staging   - ステージング環境"
    echo "  prod      - 本番環境"
    echo ""
    echo "例:"
    echo "  $0 setup dev"
    echo "  $0 deploy staging"
    echo "  $0 test prod"
}

# 環境設定
set_environment() {
    local env=$1
    
    case $env in
        dev)
            export TF_VAR_environment="dev"
            export DBT_TARGET="dev"
            ;;
        staging)
            export TF_VAR_environment="staging"
            export DBT_TARGET="staging"
            ;;
        prod)
            export TF_VAR_environment="prod"
            export DBT_TARGET="prod"
            ;;
        *)
            print_error "無効な環境: $env"
            usage
            exit 1
            ;;
    esac
    
    print_info "環境を設定しました: $env"
}

# 初期セットアップ
setup() {
    local env=$1
    
    print_info "初期セットアップを開始します（環境: $env）..."
    
    # MCP Serversのセットアップ
    print_info "MCP Serversをセットアップしています..."
    ./setup-aws-mcp.sh
    ./setup-terraform-mcp.sh
    ./setup-dbt-mcp.sh
    
    print_success "初期セットアップが完了しました"
}

# インフラとデータパイプラインのデプロイ
deploy() {
    local env=$1
    
    print_info "デプロイを開始します（環境: $env）..."
    
    # 1. Terraformでインフラを作成
    print_info "Terraformでインフラを作成しています..."
    cd ../terraform
    
    # Terraformの初期化
    terraform init
    
    # プランの確認
    terraform plan -var-file="terraform.tfvars"
    
    # ユーザーに確認
    echo ""
    read -p "Terraformプランを確認しました。続行しますか？ (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "デプロイをキャンセルしました"
        exit 1
    fi
    
    # インフラを作成
    terraform apply -var-file="terraform.tfvars" -auto-approve
    
    print_success "インフラの作成が完了しました"
    
    # 2. dbtでデータパイプラインを実行
    print_info "dbtでデータパイプラインを実行しています..."
    cd ../dbt
    
    # dbt依存関係をインストール
    dbt deps
    
    # dbt接続をテスト
    dbt debug --target $DBT_TARGET
    
    # dbtシードデータを読み込み
    if [ -d "seeds" ] && [ "$(ls -A seeds)" ]; then
        dbt seed --target $DBT_TARGET
    fi
    
    # dbtモデルを実行
    dbt run --target $DBT_TARGET
    
    print_success "データパイプラインの実行が完了しました"
    
    cd ../scripts
    print_success "デプロイが完了しました"
}

# テストの実行
run_tests() {
    local env=$1
    
    print_info "テストを開始します（環境: $env）..."
    
    # 1. Terraformの検証とセキュリティスキャン
    print_info "Terraformの検証とセキュリティスキャンを実行しています..."
    cd ../terraform
    
    terraform validate
    
    if command -v checkov &> /dev/null; then
        checkov -d . --framework terraform
    else
        print_warning "Checkovがインストールされていません。セキュリティスキャンをスキップします。"
    fi
    
    # 2. dbtテストの実行
    print_info "dbtテストを実行しています..."
    cd ../dbt
    
    dbt test --target $DBT_TARGET
    
    cd ../scripts
    print_success "すべてのテストが完了しました"
}

# ドキュメント生成
generate_docs() {
    local env=$1
    
    print_info "ドキュメントを生成します（環境: $env）..."
    
    # 1. Terraformドキュメント
    print_info "Terraformドキュメントを生成しています..."
    cd ../terraform
    
    if command -v terraform-docs &> /dev/null; then
        terraform-docs markdown table . > README.md
    else
        print_warning "terraform-docsがインストールされていません。"
    fi
    
    # 2. dbtドキュメント
    print_info "dbtドキュメントを生成しています..."
    cd ../dbt
    
    dbt docs generate --target $DBT_TARGET
    
    print_info "dbtドキュメントサーバーを起動するには以下を実行してください："
    echo "cd ../dbt && dbt docs serve --target $DBT_TARGET"
    
    cd ../scripts
    print_success "ドキュメント生成が完了しました"
}

# リソースのクリーンアップ
cleanup() {
    local env=$1
    
    print_warning "リソースをクリーンアップします（環境: $env）..."
    
    # ユーザーに確認
    echo ""
    read -p "本当にすべてのリソースを削除しますか？ (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "クリーンアップをキャンセルしました"
        exit 1
    fi
    
    # dbtのクリーンアップ
    print_info "dbtリソースをクリーンアップしています..."
    cd ../dbt
    dbt clean
    
    # Terraformリソースの削除
    print_info "Terraformリソースを削除しています..."
    cd ../terraform
    terraform destroy -var-file="terraform.tfvars" -auto-approve
    
    cd ../scripts
    print_success "クリーンアップが完了しました"
}

# メイン処理
main() {
    local command=$1
    local env=$2
    
    if [ $# -ne 2 ]; then
        usage
        exit 1
    fi
    
    set_environment $env
    
    case $command in
        setup)
            setup $env
            ;;
        deploy)
            deploy $env
            ;;
        test)
            run_tests $env
            ;;
        docs)
            generate_docs $env
            ;;
        cleanup)
            cleanup $env
            ;;
        *)
            print_error "無効なコマンド: $command"
            usage
            exit 1
            ;;
    esac
}

# スクリプトの実行
main "$@"