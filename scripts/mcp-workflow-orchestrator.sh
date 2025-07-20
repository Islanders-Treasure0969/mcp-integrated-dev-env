#!/bin/bash

# MCP統合開発ワークフロー・オーケストレーター
# 複数のMCPサーバを組み合わせた効率的な開発フローを自動化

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
    echo "==================================================="
    echo "$1"
    echo "==================================================="
}

# 使用方法
usage() {
    echo "MCP統合開発ワークフロー・オーケストレーター"
    echo ""
    echo "使用方法: $0 [ワークフロー] [オプション]"
    echo ""
    echo "利用可能なワークフロー:"
    echo "  new-feature     新機能開発フロー"
    echo "  debug-issue     問題調査・解決フロー"
    echo "  data-analysis   データ分析フロー"
    echo "  deploy-prep     デプロイ準備フロー"
    echo "  test-suite      包括的テストフロー"
    echo "  api-integration APIクライアント開発フロー"
    echo ""
    echo "例:"
    echo "  $0 new-feature --name user-auth --type web"
    echo "  $0 debug-issue --error \"API timeout\""
    echo "  $0 data-analysis --source \"competitor-prices\""
}

# MCP CLI実行ヘルパー
run_mcp_command() {
    local prompt="$1"
    local description="$2"
    
    print_info "$description"
    echo "$prompt" | claude --mcp-debug
    echo ""
}

# 新機能開発ワークフロー
new_feature_workflow() {
    local feature_name="$1"
    local feature_type="$2"
    local requirements="$3"
    
    print_header "新機能開発ワークフロー: $feature_name"
    
    # Step 1: Sequential Thinking - 要件分析・設計
    run_mcp_command \
        "新機能「$feature_name」（タイプ: $feature_type）を開発します。要件: $requirements。段階的な実装計画を立て、技術選択の理由も含めて詳細に設計してください。" \
        "要件分析・設計計画の立案"
    
    # Step 2: Memory - 設計決定の記録
    run_mcp_command \
        "上記の設計決定、技術選択、実装計画を「$feature_name-design-$(date +%Y%m%d)」として記憶してください。" \
        "設計決定の記録"
    
    # Step 3: Filesystem - プロジェクト構造作成
    if [[ "$feature_type" == "web" ]]; then
        run_mcp_command \
            "「$feature_name」機能用のWebアプリケーション構造を作成してください。React/Express.js構成で、以下を含める: コンポーネント、API ルート、テストファイル、設定ファイル。" \
            "Webアプリケーション構造の作成"
    elif [[ "$feature_type" == "api" ]]; then
        run_mcp_command \
            "「$feature_name」機能用のAPI構造を作成してください。RESTful設計で、以下を含める: ルートハンドラー、ミドルウェア、バリデーション、テストファイル。" \
            "API構造の作成"
    else
        run_mcp_command \
            "「$feature_name」機能用の汎用プロジェクト構造を作成してください。" \
            "プロジェクト構造の作成"
    fi
    
    # Step 4: SQLite - テストデータベース準備
    run_mcp_command \
        "「$feature_name」機能に必要なデータベーススキーマを設計し、テスト用のSQLiteデータベースを作成してください。サンプルデータも投入してください。" \
        "テストデータベースの準備"
    
    # Step 5: 次のステップの提案
    run_mcp_command \
        "「$feature_name」機能の実装を開始するための次のアクションアイテムを提案してください。優先順位と推定工数も含めてください。" \
        "次のアクションアイテムの提案"
    
    print_success "新機能開発ワークフロー完了: $feature_name"
}

# 問題調査・解決ワークフロー
debug_issue_workflow() {
    local error_description="$1"
    local context="$2"
    
    print_header "問題調査・解決ワークフロー"
    
    # Step 1: Memory - 過去の類似問題確認
    run_mcp_command \
        "「$error_description」に関連する過去の問題と解決策を検索してください。類似のエラーパターンがあれば教えてください。" \
        "過去の類似問題の確認"
    
    # Step 2: Sequential Thinking - 体系的原因分析
    run_mcp_command \
        "以下の問題を体系的に分析してください: $error_description。コンテキスト: $context。考えられる原因を分類し、調査手順を段階的に提案してください。" \
        "体系的原因分析"
    
    # Step 3: Filesystem - 関連ファイル調査
    run_mcp_command \
        "問題「$error_description」に関連する可能性があるファイルを確認してください: ログファイル、設定ファイル、最近変更されたソースコード。" \
        "関連ファイルの調査"
    
    # Step 4: AWS - インフラ状況確認（該当する場合）
    run_mcp_command \
        "AWSリソースの状況を確認してください。問題「$error_description」に関連する可能性がある異常やアラートを調査してください。" \
        "インフラ状況の確認"
    
    # Step 5: SQLite - データ整合性確認
    run_mcp_command \
        "データベースの整合性を確認してください。問題「$error_description」に関連するデータの異常や破損がないか調査してください。" \
        "データ整合性の確認"
    
    # Step 6: 解決策の提案と記録
    run_mcp_command \
        "調査結果に基づいて、問題「$error_description」の解決策を提案してください。短期的対処法と長期的改善策の両方を含めてください。解決策を「debug-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "解決策の提案と記録"
    
    print_success "問題調査・解決ワークフロー完了"
}

# データ分析ワークフロー
data_analysis_workflow() {
    local data_source="$1"
    local analysis_goal="$2"
    
    print_header "データ分析ワークフロー: $data_source"
    
    # Step 1: データ収集戦略の立案
    run_mcp_command \
        "データソース「$data_source」から「$analysis_goal」の目的でデータ分析を行います。データ収集戦略と分析アプローチを段階的に計画してください。" \
        "データ収集戦略の立案"
    
    # Step 2: Puppeteer - データ自動収集
    run_mcp_command \
        "データソース「$data_source」から必要なデータを自動収集するスクリプトを作成してください。効率的で信頼性の高い収集方法を実装してください。" \
        "データ自動収集の実装"
    
    # Step 3: SQLite - データ保存・前処理
    run_mcp_command \
        "収集したデータを適切なスキーマでSQLiteデータベースに保存し、分析用の前処理（クレンジング、正規化、集計）を実行してください。" \
        "データ保存・前処理"
    
    # Step 4: Sequential Thinking - データ分析実行
    run_mcp_command \
        "保存されたデータから「$analysis_goal」に関する洞察を抽出してください。統計分析、トレンド分析、異常検知を実行し、ビジネス価値のある発見をまとめてください。" \
        "データ分析と洞察抽出"
    
    # Step 5: Memory - 分析結果の記録
    run_mcp_command \
        "分析結果、得られた洞察、今後のアクションアイテムを「analysis-$data_source-$(date +%Y%m%d)」として記録してください。" \
        "分析結果の記録"
    
    print_success "データ分析ワークフロー完了: $data_source"
}

# デプロイ準備ワークフロー
deploy_prep_workflow() {
    local environment="$1"
    local application="$2"
    
    print_header "デプロイ準備ワークフロー: $application → $environment"
    
    # Step 1: Sequential Thinking - デプロイ計画
    run_mcp_command \
        "アプリケーション「$application」を「$environment」環境にデプロイする計画を立ててください。前提条件、リスク、ロールバック戦略を含めてください。" \
        "デプロイ計画の立案"
    
    # Step 2: AWS - インフラ準備確認
    run_mcp_command \
        "「$environment」環境のAWSインフラが正しく設定されているか確認してください。必要なリソース、セキュリティ設定、監視設定をチェックしてください。" \
        "インフラ準備状況の確認"
    
    # Step 3: Filesystem - デプロイスクリプト準備
    run_mcp_command \
        "「$application」の「$environment」環境用デプロイスクリプトを作成してください。ビルド、テスト、デプロイ、ヘルスチェックを含む包括的なスクリプトにしてください。" \
        "デプロイスクリプトの作成"
    
    # Step 4: テスト実行
    run_mcp_command \
        "デプロイ前の品質チェックを実行してください。ユニットテスト、統合テスト、セキュリティスキャンの結果を確認してください。" \
        "デプロイ前品質チェック"
    
    # Step 5: Memory - デプロイ手順記録
    run_mcp_command \
        "デプロイ計画、チェックリスト、注意事項を「deploy-$application-$environment-$(date +%Y%m%d)」として記録してください。" \
        "デプロイ手順の記録"
    
    print_success "デプロイ準備ワークフロー完了: $application → $environment"
}

# 包括的テストワークフロー
test_suite_workflow() {
    local test_scope="$1"
    local test_type="$2"
    
    print_header "包括的テストワークフロー: $test_scope"
    
    # Step 1: Sequential Thinking - テスト戦略
    run_mcp_command \
        "「$test_scope」の「$test_type」テストについて包括的なテスト戦略を立ててください。テストピラミッド、カバレッジ目標、自動化範囲を定義してください。" \
        "テスト戦略の策定"
    
    # Step 2: Filesystem - テストコード作成
    run_mcp_command \
        "テスト戦略に基づいて、「$test_scope」用のテストコードを作成してください。ユニットテスト、統合テスト、E2Eテストを含めてください。" \
        "テストコードの作成"
    
    # Step 3: SQLite - テストデータ準備
    run_mcp_command \
        "テスト実行用のデータベースとテストデータを準備してください。テストケースごとに適切なデータセットを作成してください。" \
        "テストデータの準備"
    
    # Step 4: Puppeteer - E2Eテスト自動化
    if [[ "$test_type" == "e2e" || "$test_type" == "all" ]]; then
        run_mcp_command \
            "「$test_scope」のE2Eテストを自動化してください。ユーザージャーニー全体をカバーする包括的なテストシナリオを実装してください。" \
            "E2Eテスト自動化"
    fi
    
    # Step 5: テスト実行・結果分析
    run_mcp_command \
        "すべてのテストを実行し、結果を分析してください。失敗したテストの原因を調査し、品質メトリクスをレポートしてください。" \
        "テスト実行・結果分析"
    
    # Step 6: Memory - テスト結果記録
    run_mcp_command \
        "テスト結果、品質メトリクス、改善提案を「test-$test_scope-$(date +%Y%m%d)」として記録してください。" \
        "テスト結果の記録"
    
    print_success "包括的テストワークフロー完了: $test_scope"
}

# APIクライアント開発ワークフロー
api_integration_workflow() {
    local api_name="$1"
    local api_url="$2"
    local auth_type="$3"
    
    print_header "APIクライアント開発ワークフロー: $api_name"
    
    # Step 1: Memory - API仕様記録
    run_mcp_command \
        "API「$api_name」の仕様を記録してください。エンドポイント: $api_url、認証: $auth_type。レート制限、レスポンス形式、エラーハンドリングも含めてください。" \
        "API仕様の記録"
    
    # Step 2: Sequential Thinking - クライアント設計
    run_mcp_command \
        "API「$api_name」のクライアント実装を設計してください。認証処理、エラーハンドリング、レート制限対応、レスポンス変換を含む包括的な設計をしてください。" \
        "APIクライアント設計"
    
    # Step 3: Filesystem - クライアント実装
    run_mcp_command \
        "設計に基づいてAPI「$api_name」のクライアントコードを実装してください。再利用可能で保守性の高いコードにしてください。" \
        "APIクライアント実装"
    
    # Step 4: SQLite - レスポンス保存・キャッシュ
    run_mcp_command \
        "API「$api_name」のレスポンスを保存・キャッシュするためのデータベーススキーマを作成し、キャッシュ機能を実装してください。" \
        "レスポンス保存・キャッシュ機能"
    
    # Step 5: テスト・検証
    run_mcp_command \
        "API「$api_name」クライアントの動作を検証してください。正常系、異常系、エッジケースを含む包括的なテストを実行してください。" \
        "APIクライアントテスト"
    
    print_success "APIクライアント開発ワークフロー完了: $api_name"
}

# メイン実行
main() {
    local workflow="$1"
    shift
    
    case "$workflow" in
        new-feature)
            local feature_name=""
            local feature_type="general"
            local requirements=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --name)
                        feature_name="$2"
                        shift 2
                        ;;
                    --type)
                        feature_type="$2"
                        shift 2
                        ;;
                    --requirements)
                        requirements="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$feature_name" ]]; then
                print_error "機能名が必要です (--name)"
                exit 1
            fi
            
            new_feature_workflow "$feature_name" "$feature_type" "$requirements"
            ;;
            
        debug-issue)
            local error_description=""
            local context=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --error)
                        error_description="$2"
                        shift 2
                        ;;
                    --context)
                        context="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$error_description" ]]; then
                print_error "エラー内容が必要です (--error)"
                exit 1
            fi
            
            debug_issue_workflow "$error_description" "$context"
            ;;
            
        data-analysis)
            local data_source=""
            local analysis_goal=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --source)
                        data_source="$2"
                        shift 2
                        ;;
                    --goal)
                        analysis_goal="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$data_source" ]]; then
                print_error "データソースが必要です (--source)"
                exit 1
            fi
            
            if [[ -z "$analysis_goal" ]]; then
                analysis_goal="一般的なデータ分析"
            fi
            
            data_analysis_workflow "$data_source" "$analysis_goal"
            ;;
            
        deploy-prep)
            local environment=""
            local application=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --env)
                        environment="$2"
                        shift 2
                        ;;
                    --app)
                        application="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$environment" ]]; then
                print_error "環境が必要です (--env)"
                exit 1
            fi
            
            if [[ -z "$application" ]]; then
                application="current-project"
            fi
            
            deploy_prep_workflow "$environment" "$application"
            ;;
            
        test-suite)
            local test_scope=""
            local test_type="all"
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --scope)
                        test_scope="$2"
                        shift 2
                        ;;
                    --type)
                        test_type="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$test_scope" ]]; then
                test_scope="全体"
            fi
            
            test_suite_workflow "$test_scope" "$test_type"
            ;;
            
        api-integration)
            local api_name=""
            local api_url=""
            local auth_type="API_KEY"
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --name)
                        api_name="$2"
                        shift 2
                        ;;
                    --url)
                        api_url="$2"
                        shift 2
                        ;;
                    --auth)
                        auth_type="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$api_name" ]]; then
                print_error "API名が必要です (--name)"
                exit 1
            fi
            
            if [[ -z "$api_url" ]]; then
                print_error "API URLが必要です (--url)"
                exit 1
            fi
            
            api_integration_workflow "$api_name" "$api_url" "$auth_type"
            ;;
            
        ""|--help|-h)
            usage
            ;;
            
        *)
            print_error "不明なワークフロー: $workflow"
            usage
            exit 1
            ;;
    esac
}

# スクリプト実行
main "$@"