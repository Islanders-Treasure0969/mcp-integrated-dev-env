#!/bin/bash

# MCP統合デバッグ・トラブルシューティング自動化システム
# 問題の自動検出、分析、解決案提示を行う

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

# ログファイル設定
LOG_DIR="/Users/iwashita/開発/ai_agent/dev-project/logs"
DEBUG_LOG="$LOG_DIR/debug-$(date +%Y%m%d).log"

# ログディレクトリ作成
mkdir -p "$LOG_DIR"

# 使用方法
usage() {
    echo "MCP統合デバッグ・トラブルシューティング自動化システム"
    echo ""
    echo "使用方法: $0 [コマンド] [オプション]"
    echo ""
    echo "コマンド:"
    echo "  auto-diagnose   システム全体の自動診断"
    echo "  investigate     特定の問題を調査"
    echo "  health-check    ヘルスチェック実行"
    echo "  log-analysis    ログ分析"
    echo "  performance     パフォーマンス分析"
    echo "  security-scan   セキュリティスキャン"
    echo "  fix-common      一般的な問題の自動修正"
    echo ""
    echo "例:"
    echo "  $0 auto-diagnose"
    echo "  $0 investigate --issue \"API timeout\""
    echo "  $0 health-check --component database"
}

# MCP CLI実行ヘルパー（ログ記録付き）
run_mcp_debug() {
    local prompt="$1"
    local description="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    print_info "$description"
    echo "[$timestamp] $description" >> "$DEBUG_LOG"
    echo "[$timestamp] Prompt: $prompt" >> "$DEBUG_LOG"
    
    local result=$(echo "$prompt" | claude --mcp-debug 2>&1)
    echo "$result"
    echo "[$timestamp] Result: $result" >> "$DEBUG_LOG"
    echo "[$timestamp] ---" >> "$DEBUG_LOG"
    echo ""
}

# システム全体の自動診断
auto_diagnose() {
    print_header "MCP統合システム自動診断"
    
    # 1. 環境確認
    run_mcp_debug \
        "現在のMCP開発環境の全体的な状況を診断してください。各MCPサーバの稼働状況、システムリソース、設定ファイルの整合性を確認してください。" \
        "環境全体の診断"
    
    # 2. ファイルシステム確認
    run_mcp_debug \
        "プロジェクト内のファイル構造に問題がないか確認してください。重要なファイルの欠落、権限問題、破損ファイルがないかチェックしてください。" \
        "ファイルシステム診断"
    
    # 3. データベース確認
    run_mcp_debug \
        "SQLiteデータベースの整合性を確認してください。テーブル構造、データの整合性、インデックスの状態をチェックしてください。" \
        "データベース診断"
    
    # 4. ネットワーク・AWS確認
    run_mcp_debug \
        "AWS接続状況とネットワークの問題を診断してください。認証情報、リージョン設定、アクセス権限に問題がないか確認してください。" \
        "ネットワーク・AWS診断"
    
    # 5. パフォーマンス確認
    run_mcp_debug \
        "システムパフォーマンスに問題がないか確認してください。応答時間、メモリ使用量、CPU使用率に異常がないかチェックしてください。" \
        "パフォーマンス診断"
    
    # 6. 診断結果のまとめ
    run_mcp_debug \
        "上記の診断結果をまとめて、発見された問題の優先順位と推奨される修正アクションを提示してください。結果を「auto-diagnose-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "診断結果のまとめと記録"
    
    print_success "自動診断完了。詳細ログ: $DEBUG_LOG"
}

# 特定問題の調査
investigate_issue() {
    local issue="$1"
    local context="$2"
    local severity="$3"
    
    print_header "問題調査: $issue"
    
    # 1. 過去の類似問題検索
    run_mcp_debug \
        "問題「$issue」について、過去に記録された類似の問題と解決策を検索してください。パターンマッチングと解決手順を提示してください。" \
        "過去の類似問題検索"
    
    # 2. 体系的原因分析
    run_mcp_debug \
        "問題「$issue」を体系的に分析してください。コンテキスト: $context。可能性のある原因を分類し（インフラ、コード、設定、データ）、調査手順を段階的に提案してください。" \
        "体系的原因分析"
    
    # 3. ログ・ファイル調査
    run_mcp_debug \
        "問題「$issue」に関連するログファイル、設定ファイル、エラーファイルを調査してください。異常なパターンやエラーメッセージを特定してください。" \
        "ログ・ファイル調査"
    
    # 4. システム状態確認
    if [[ "$severity" == "critical" ]]; then
        run_mcp_debug \
            "クリティカルな問題「$issue」のため、システム全体の状態を緊急確認してください。サービス停止、データ損失のリスクを評価してください。" \
            "緊急システム状態確認"
    else
        run_mcp_debug \
            "問題「$issue」が他のシステムコンポーネントに与える影響を評価してください。連鎖的な問題の可能性を調査してください。" \
            "システム影響評価"
    fi
    
    # 5. 解決策提案
    run_mcp_debug \
        "調査結果に基づいて、問題「$issue」の解決策を提案してください。即座の対処法、根本的解決法、予防策を含めてください。解決策を「investigate-$(echo $issue | tr ' ' '-')-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "解決策提案と記録"
    
    print_success "問題調査完了: $issue"
}

# ヘルスチェック
health_check() {
    local component="$1"
    
    print_header "ヘルスチェック: ${component:-全体}"
    
    if [[ -z "$component" || "$component" == "all" ]]; then
        # 全体ヘルスチェック
        run_mcp_debug \
            "MCP統合開発環境の全コンポーネントのヘルスチェックを実行してください。各MCPサーバ、データベース、AWS接続、ファイルシステムの状態を確認してください。" \
            "全体ヘルスチェック"
    else
        # 特定コンポーネントのヘルスチェック
        run_mcp_debug \
            "「$component」コンポーネントの詳細ヘルスチェックを実行してください。設定、接続、パフォーマンス、エラー率を確認してください。" \
            "$component ヘルスチェック"
    fi
    
    # ヘルスチェック結果の記録
    run_mcp_debug \
        "ヘルスチェック結果をまとめて、各コンポーネントの健全性スコアと推奨アクションを提示してください。結果を「health-check-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "ヘルスチェック結果記録"
    
    print_success "ヘルスチェック完了"
}

# ログ分析
log_analysis() {
    local time_range="$1"
    local log_level="$2"
    
    print_header "ログ分析"
    
    # 1. エラーパターン分析
    run_mcp_debug \
        "過去${time_range:-24時間}のログを分析してください。エラーパターン、頻発する警告、異常なアクセスパターンを特定してください。ログレベル: ${log_level:-ALL}" \
        "エラーパターン分析"
    
    # 2. パフォーマンス傾向分析
    run_mcp_debug \
        "ログからパフォーマンス関連の情報を抽出してください。応答時間の変化、スループットの傾向、リソース使用量のパターンを分析してください。" \
        "パフォーマンス傾向分析"
    
    # 3. セキュリティイベント分析
    run_mcp_debug \
        "セキュリティ関連のログイベントを分析してください。不審なアクセス、認証失敗、権限エラーのパターンを特定してください。" \
        "セキュリティイベント分析"
    
    # 4. 分析結果まとめ
    run_mcp_debug \
        "ログ分析結果をまとめて、発見された問題、推奨される対策、監視すべきメトリクスを提示してください。結果を「log-analysis-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "ログ分析結果まとめ"
    
    print_success "ログ分析完了"
}

# パフォーマンス分析
performance_analysis() {
    local focus_area="$1"
    
    print_header "パフォーマンス分析: ${focus_area:-全体}"
    
    # 1. システムリソース分析
    run_mcp_debug \
        "現在のシステムリソース使用状況を分析してください。CPU、メモリ、ディスク、ネットワークの使用率とボトルネックを特定してください。" \
        "システムリソース分析"
    
    # 2. データベースパフォーマンス
    run_mcp_debug \
        "SQLiteデータベースのパフォーマンスを分析してください。スロークエリ、インデックス効率、テーブルサイズを確認してください。" \
        "データベースパフォーマンス分析"
    
    # 3. ネットワーク・API分析
    run_mcp_debug \
        "ネットワーク通信とAPI呼び出しのパフォーマンスを分析してください。レイテンシ、スループット、エラー率を確認してください。" \
        "ネットワーク・API分析"
    
    if [[ "$focus_area" == "aws" ]]; then
        # AWS特化分析
        run_mcp_debug \
            "AWSリソースのパフォーマンスを詳細分析してください。CloudWatchメトリクス、コスト効率、スケーリング状況を確認してください。" \
            "AWS特化パフォーマンス分析"
    fi
    
    # 4. 最適化提案
    run_mcp_debug \
        "パフォーマンス分析結果に基づいて、具体的な最適化提案を作成してください。優先順位、期待効果、実装方法を含めてください。結果を「performance-analysis-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "最適化提案作成"
    
    print_success "パフォーマンス分析完了"
}

# セキュリティスキャン
security_scan() {
    local scan_type="$1"
    
    print_header "セキュリティスキャン: ${scan_type:-基本}"
    
    # 1. 設定セキュリティ確認
    run_mcp_debug \
        "システム設定のセキュリティを確認してください。認証情報の露出、権限設定、暗号化設定に問題がないかチェックしてください。" \
        "設定セキュリティ確認"
    
    # 2. ファイル権限確認
    run_mcp_debug \
        "重要なファイルとディレクトリの権限設定を確認してください。機密ファイルへの不適切なアクセス権限がないかチェックしてください。" \
        "ファイル権限確認"
    
    # 3. 依存関係脆弱性確認
    run_mcp_debug \
        "プロジェクトの依存関係に既知の脆弱性がないか確認してください。outdatedなパッケージや危険なバージョンを特定してください。" \
        "依存関係脆弱性確認"
    
    if [[ "$scan_type" == "comprehensive" ]]; then
        # 包括的セキュリティスキャン
        run_mcp_debug \
            "包括的なセキュリティスキャンを実行してください。コード静的解析、SQL インジェクション、XSS脆弱性、CSRF対策を確認してください。" \
            "包括的セキュリティスキャン"
    fi
    
    # 4. セキュリティレポート
    run_mcp_debug \
        "セキュリティスキャン結果をまとめて、リスクレベル別の脆弱性リスト、修正優先度、対策案を作成してください。結果を「security-scan-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "セキュリティレポート作成"
    
    print_success "セキュリティスキャン完了"
}

# 一般的問題の自動修正
fix_common_issues() {
    print_header "一般的問題の自動修正"
    
    # 1. 設定ファイル修正
    run_mcp_debug \
        "一般的な設定ファイルの問題を自動検出・修正してください。権限、フォーマット、パスの問題を確認し、安全に修正してください。" \
        "設定ファイル自動修正"
    
    # 2. データベース最適化
    run_mcp_debug \
        "SQLiteデータベースの一般的な問題を修正してください。インデックスの再構築、不要データのクリーンアップ、整合性チェックを実行してください。" \
        "データベース自動最適化"
    
    # 3. キャッシュクリア
    run_mcp_debug \
        "システムキャッシュとテンポラリファイルをクリアしてください。古いログファイル、一時ファイル、不要なキャッシュを安全に削除してください。" \
        "キャッシュクリア"
    
    # 4. 権限修正
    run_mcp_debug \
        "ファイルとディレクトリの権限を適切に設定してください。実行権限、読み取り権限、書き込み権限を正しく設定してください。" \
        "権限自動修正"
    
    # 5. 修正結果報告
    run_mcp_debug \
        "自動修正の結果をまとめて、修正された問題、残存する問題、手動対応が必要な項目を報告してください。結果を「auto-fix-$(date +%Y%m%d-%H%M)」として記録してください。" \
        "修正結果報告"
    
    print_success "一般的問題の自動修正完了"
}

# 問題レベル判定
assess_issue_severity() {
    local issue="$1"
    
    # キーワードベースの重要度判定
    if echo "$issue" | grep -iE "(critical|emergency|down|failure|crash|data loss)" > /dev/null; then
        echo "critical"
    elif echo "$issue" | grep -iE "(error|bug|broken|timeout|slow)" > /dev/null; then
        echo "high"
    elif echo "$issue" | grep -iE "(warning|performance|optimization)" > /dev/null; then
        echo "medium"
    else
        echo "low"
    fi
}

# メイン実行
main() {
    local command="$1"
    shift
    
    case "$command" in
        auto-diagnose)
            auto_diagnose
            ;;
            
        investigate)
            local issue=""
            local context=""
            local severity=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --issue)
                        issue="$2"
                        shift 2
                        ;;
                    --context)
                        context="$2"
                        shift 2
                        ;;
                    --severity)
                        severity="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            if [[ -z "$issue" ]]; then
                print_error "問題内容が必要です (--issue)"
                exit 1
            fi
            
            if [[ -z "$severity" ]]; then
                severity=$(assess_issue_severity "$issue")
            fi
            
            investigate_issue "$issue" "$context" "$severity"
            ;;
            
        health-check)
            local component=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --component)
                        component="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            health_check "$component"
            ;;
            
        log-analysis)
            local time_range=""
            local log_level=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --time-range)
                        time_range="$2"
                        shift 2
                        ;;
                    --log-level)
                        log_level="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            log_analysis "$time_range" "$log_level"
            ;;
            
        performance)
            local focus_area=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --focus)
                        focus_area="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            performance_analysis "$focus_area"
            ;;
            
        security-scan)
            local scan_type="basic"
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --type)
                        scan_type="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        usage
                        exit 1
                        ;;
                esac
            done
            
            security_scan "$scan_type"
            ;;
            
        fix-common)
            fix_common_issues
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