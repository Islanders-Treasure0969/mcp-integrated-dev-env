#!/bin/bash

# GitHub統合ワークフロー管理スクリプト
# Issue管理、ブランチ作成、PR管理を自動化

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
    echo "GitHub統合ワークフロー管理スクリプト"
    echo ""
    echo "使用方法: $0 [コマンド] [オプション]"
    echo ""
    echo "📋 Issue管理:"
    echo "  analyze-issues      Issue一覧の分析・分類"
    echo "  issue-to-task       Issue → 開発タスク変換"
    echo "  create-issue        新Issue作成"
    echo ""
    echo "🌿 ブランチ管理:"
    echo "  create-branch       トピックブランチ作成"
    echo "  start-work          Issue開発開始"
    echo "  switch-branch       ブランチ切り替え"
    echo ""
    echo "💻 開発フロー:"
    echo "  auto-commit         インテリジェントコミット"
    echo "  finish-work         開発完了・PR準備"
    echo ""
    echo "🔀 PR管理:"
    echo "  create-pr           PR作成"
    echo "  handle-reviews      レビュー対応"
    echo "  check-ci            CI状況確認"
    echo ""
    echo "例:"
    echo "  $0 analyze-issues"
    echo "  $0 start-work --issue 123"
    echo "  $0 create-pr --auto-description"
}

# GitHub認証確認
check_github_auth() {
    if ! gh auth status &>/dev/null; then
        print_error "GitHub認証が必要です"
        print_info "以下のコマンドで認証してください: gh auth login"
        exit 1
    fi
}

# MCP CLI実行ヘルパー
run_mcp() {
    local prompt="$1"
    local description="$2"
    
    print_info "$description"
    echo "$prompt" | claude --mcp-debug
    echo ""
}

# Issue分析・分類
analyze_issues() {
    print_header "GitHub Issue分析・分類"
    
    check_github_auth
    
    # GitHub CLIでIssue一覧取得
    print_info "GitHub Issueを取得中..."
    local issues=$(gh issue list --json number,title,state,labels,assignees,createdAt --limit 50)
    
    if [[ "$issues" == "[]" ]]; then
        print_warning "Issueが見つかりません"
        return 0
    fi
    
    # MCP経由でIssue分析
    run_mcp \
        "以下のGitHub Issueを分析・分類してください。優先度、カテゴリ（バグ・機能・改善等）、工数見積もり、担当推奨を提案してください: $issues" \
        "Issue自動分析・分類"
    
    # 分析結果の記録
    run_mcp \
        "Issue分析結果を「issue-analysis-$(date +%Y%m%d)」として記録してください。今後の開発計画も含めて保存してください。" \
        "分析結果の記録"
    
    print_success "Issue分析完了"
}

# Issue → 開発タスク変換
issue_to_task() {
    local issue_number="$1"
    
    if [[ -z "$issue_number" ]]; then
        print_error "Issue番号が必要です (--issue)"
        exit 1
    fi
    
    print_header "Issue → 開発タスク変換: #$issue_number"
    
    check_github_auth
    
    # Issue詳細取得
    print_info "Issue #$issue_number の詳細を取得中..."
    local issue_data=$(gh issue view $issue_number --json title,body,labels,assignees,state)
    
    # 開発タスクへの変換
    run_mcp \
        "以下のGitHub Issue #$issue_number を開発タスクに変換してください。実装計画、技術選択、テスト戦略、工数見積もりを含む詳細な開発計画を作成してください: $issue_data" \
        "Issue → 開発タスク変換"
    
    # 開発準備
    run_mcp \
        "Issue #$issue_number の開発に必要なファイル構造、依存関係、環境設定を準備してください。開発開始に必要な全ての準備を整えてください。" \
        "開発環境準備"
    
    print_success "開発タスク変換完了"
}

# トピックブランチ作成
create_branch() {
    local issue_number="$1"
    local branch_type="$2"
    local custom_name="$3"
    
    print_header "トピックブランチ作成"
    
    local branch_name=""
    
    if [[ -n "$issue_number" ]]; then
        # Issue番号からブランチ名生成
        local issue_title=$(gh issue view $issue_number --json title --template '{{.title}}' | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-\|-$//g')
        branch_name="${branch_type:-feature}/$issue_number-${issue_title:0:30}"
    elif [[ -n "$custom_name" ]]; then
        branch_name="${branch_type:-feature}/$custom_name"
    else
        print_error "Issue番号またはカスタム名が必要です"
        exit 1
    fi
    
    print_info "ブランチ作成: $branch_name"
    
    # ブランチ作成・切り替え
    git checkout -b "$branch_name"
    
    # ブランチをリモートに推し上げ
    git push -u origin "$branch_name"
    
    print_success "ブランチ作成完了: $branch_name"
    
    # Issue番号がある場合、Issue更新
    if [[ -n "$issue_number" ]]; then
        print_info "Issue #$issue_number に開発開始をコメント"
        gh issue comment $issue_number --body "🚀 開発開始

ブランチ: \`$branch_name\`
開発者: $(git config user.name)
開始日時: $(date)

開発内容の実装を開始します。"
    fi
}

# 開発作業開始
start_work() {
    local issue_number="$1"
    local branch_type="$2"
    
    if [[ -z "$issue_number" ]]; then
        print_error "Issue番号が必要です (--issue)"
        exit 1
    fi
    
    print_header "開発作業開始: Issue #$issue_number"
    
    # Issue → タスク変換
    issue_to_task "$issue_number"
    
    # ブランチ作成
    create_branch "$issue_number" "$branch_type"
    
    # 開発セットアップ
    run_mcp \
        "Issue #$issue_number の開発を開始します。開発環境のセットアップ、必要なファイルの作成、初期実装の骨格を準備してください。" \
        "開発開始セットアップ"
    
    print_success "開発作業開始完了"
    print_info "開発を進めてください。完了したら: $0 finish-work"
}

# インテリジェントコミット
auto_commit() {
    local message_style="$1"
    local scope="$2"
    
    print_header "インテリジェントコミット"
    
    # 変更内容確認
    if [[ -z "$(git status --porcelain)" ]]; then
        print_warning "コミットする変更がありません"
        return 0
    fi
    
    # 変更内容分析
    run_mcp \
        "現在のGit変更内容を分析して、適切なコミットメッセージを生成してください。スタイル: ${message_style:-conventional}、スコープ: ${scope:-auto}。変更の影響範囲、種類、説明を含む高品質なコミットメッセージを作成してください。" \
        "コミットメッセージ自動生成"
    
    # ステージング
    git add .
    
    print_info "変更をステージングしました"
    print_warning "生成されたコミットメッセージを確認し、必要に応じて修正してから手動でコミットしてください"
    print_info "例: git commit -m \"feat: [機能名] 実装\""
}

# 開発完了・PR準備
finish_work() {
    local auto_pr="$1"
    
    print_header "開発完了・PR準備"
    
    # 最終コミット確認
    if [[ -n "$(git status --porcelain)" ]]; then
        print_warning "コミットされていない変更があります"
        auto_commit "conventional" "auto"
    fi
    
    # ブランチプッシュ
    local current_branch=$(git branch --show-current)
    git push origin "$current_branch"
    
    # PR作成準備
    if [[ "$auto_pr" == "--auto-pr" ]]; then
        create_pr "--auto-description"
    else
        print_info "PR作成: $0 create-pr --auto-description"
    fi
    
    print_success "開発完了処理完了"
}

# PR作成
create_pr() {
    local auto_description="$1"
    
    print_header "PR作成"
    
    local current_branch=$(git branch --show-current)
    
    # PR説明文生成
    if [[ "$auto_description" == "--auto-description" ]]; then
        run_mcp \
            "現在のブランチ「$current_branch」の変更内容に基づいて、高品質なPR説明文を生成してください。変更概要、実装詳細、テスト内容、レビューポイントを含む包括的な説明を作成してください。" \
            "PR説明文自動生成"
        
        print_info "生成されたPR説明文を確認し、以下のコマンドでPRを作成してください:"
        print_info "gh pr create --title \"[タイトル]\" --body \"[説明文]\""
    else
        print_info "PR作成:"
        print_info "gh pr create --title \"[タイトル]\" --body \"[説明文]\""
    fi
}

# レビュー対応
handle_reviews() {
    local pr_number="$1"
    local auto_fix="$2"
    
    print_header "PR レビュー対応"
    
    if [[ -z "$pr_number" ]]; then
        # 現在のブランチのPR番号を取得
        pr_number=$(gh pr view --json number --template '{{.number}}' 2>/dev/null || echo "")
    fi
    
    if [[ -z "$pr_number" ]]; then
        print_error "PR番号が必要です"
        exit 1
    fi
    
    # レビューコメント取得
    print_info "PR #$pr_number のレビューコメントを取得中..."
    local reviews=$(gh pr view $pr_number --json reviews)
    
    # レビュー分析・対応策提案
    run_mcp \
        "以下のPR #$pr_number レビューコメントを分析し、対応策を提案してください: $reviews。各コメントへの具体的な修正方法、優先順位、実装手順を提示してください。" \
        "レビュー分析・対応策提案"
    
    if [[ "$auto_fix" == "--auto-fix" ]]; then
        run_mcp \
            "提案された対応策に基づいて、修正を実装してください。軽微な修正から順次実行し、複雑な変更については詳細な実装計画を立ててください。" \
            "レビュー指摘事項の自動修正"
    fi
    
    print_success "レビュー対応完了"
}

# CI状況確認
check_ci() {
    local pr_number="$1"
    
    print_header "CI状況確認"
    
    if [[ -z "$pr_number" ]]; then
        pr_number=$(gh pr view --json number --template '{{.number}}' 2>/dev/null || echo "")
    fi
    
    if [[ -z "$pr_number" ]]; then
        print_error "PR番号が必要です"
        exit 1
    fi
    
    # CI/CD状況取得
    print_info "PR #$pr_number のCI/CD状況を確認中..."
    local checks=$(gh pr view $pr_number --json statusCheckRollup)
    
    # CI分析・修正提案
    run_mcp \
        "以下のPR #$pr_number CI/CD結果を分析し、失敗している場合は修正方法を提案してください: $checks。エラーの原因分析と具体的な解決手順を提示してください。" \
        "CI/CD結果分析・修正提案"
    
    print_success "CI状況確認完了"
}

# 新Issue作成
create_issue() {
    local title="$1"
    local description="$2"
    local labels="$3"
    
    print_header "新Issue作成"
    
    if [[ -z "$title" ]]; then
        print_error "Issue タイトルが必要です (--title)"
        exit 1
    fi
    
    # Issue説明文の改善・拡充
    if [[ -n "$description" ]]; then
        run_mcp \
            "以下のIssue情報を改善・拡充してください。タイトル: $title、説明: $description。明確な要件、受け入れ条件、実装ヒントを含む高品質なIssue説明文を作成してください。" \
            "Issue説明文の改善・拡充"
    fi
    
    print_info "改善されたIssue内容で以下のコマンドを実行してください:"
    print_info "gh issue create --title \"$title\" --body \"[改善された説明文]\" ${labels:+--label \"$labels\"}"
}

# メイン実行
main() {
    local command="$1"
    shift
    
    case "$command" in
        analyze-issues)
            analyze_issues
            ;;
            
        issue-to-task)
            local issue_number=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --issue)
                        issue_number="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            issue_to_task "$issue_number"
            ;;
            
        create-branch)
            local issue_number=""
            local branch_type="feature"
            local custom_name=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --issue)
                        issue_number="$2"
                        shift 2
                        ;;
                    --type)
                        branch_type="$2"
                        shift 2
                        ;;
                    --name)
                        custom_name="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            create_branch "$issue_number" "$branch_type" "$custom_name"
            ;;
            
        start-work)
            local issue_number=""
            local branch_type="feature"
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --issue)
                        issue_number="$2"
                        shift 2
                        ;;
                    --type)
                        branch_type="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            start_work "$issue_number" "$branch_type"
            ;;
            
        auto-commit)
            local message_style="conventional"
            local scope="auto"
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --style)
                        message_style="$2"
                        shift 2
                        ;;
                    --scope)
                        scope="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            auto_commit "$message_style" "$scope"
            ;;
            
        finish-work)
            local auto_pr=""
            
            if [[ "$1" == "--auto-pr" ]]; then
                auto_pr="--auto-pr"
            fi
            
            finish_work "$auto_pr"
            ;;
            
        create-pr)
            local auto_description=""
            
            if [[ "$1" == "--auto-description" ]]; then
                auto_description="--auto-description"
            fi
            
            create_pr "$auto_description"
            ;;
            
        handle-reviews)
            local pr_number=""
            local auto_fix=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --pr)
                        pr_number="$2"
                        shift 2
                        ;;
                    --auto-fix)
                        auto_fix="--auto-fix"
                        shift
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            handle_reviews "$pr_number" "$auto_fix"
            ;;
            
        check-ci)
            local pr_number=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --pr)
                        pr_number="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            check_ci "$pr_number"
            ;;
            
        create-issue)
            local title=""
            local description=""
            local labels=""
            
            while [[ $# -gt 0 ]]; do
                case $1 in
                    --title)
                        title="$2"
                        shift 2
                        ;;
                    --description)
                        description="$2"
                        shift 2
                        ;;
                    --labels)
                        labels="$2"
                        shift 2
                        ;;
                    *)
                        print_error "不明なオプション: $1"
                        exit 1
                        ;;
                esac
            done
            
            create_issue "$title" "$description" "$labels"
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