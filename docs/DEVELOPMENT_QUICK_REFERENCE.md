# MCP統合開発環境 クイックリファレンス

このリファレンスでは、MCP統合開発環境を使った効率的な開発フローをクイックに実行できるコマンドとパターンを提供します。

## 🚀 今すぐ開発を始める

### 新機能開発を即座に開始
```bash
# 機能アイデアから1分で開発開始
./scripts/mcp-efficiency-toolkit.sh quick-start --idea "ユーザー認証機能" --type web

# またはワークフローオーケストレーターで段階的に
./scripts/mcp-workflow-orchestrator.sh new-feature --name user-auth --type web --requirements "JWT認証、OAuth連携"
```

### 問題が発生した時の即座対応
```bash
# クイックデバッグ（5分以内の応急処置）
./scripts/mcp-efficiency-toolkit.sh quick-debug --error "API応答が遅い" --urgency high

# 詳細な問題調査
./scripts/mcp-debug-automation.sh investigate --issue "API timeout" --context "本番環境"
```

### データ分析を即座に実行
```bash
# データ分析ワークフロー
./scripts/mcp-workflow-orchestrator.sh data-analysis --source "競合サイト価格" --goal "価格戦略分析"
```

## 📋 日常的な開発コマンド

### 朝の開発開始ルーチン
```bash
# システム全体のヘルスチェック
./scripts/mcp-debug-automation.sh health-check

# 今日のタスクと過去の記録確認
echo "今日のタスクと昨日の進捗を確認し、開発計画を提案してください" | claude --mcp-debug
```

### コード品質管理
```bash
# コードレビュー実行
./scripts/mcp-efficiency-toolkit.sh code-review --target "src/components" --type comprehensive

# コード品質分析
./scripts/mcp-efficiency-toolkit.sh code-analysis --scope "全体" --depth deep
```

### デプロイ前の確認
```bash
# 包括的デプロイ前チェック
./scripts/mcp-efficiency-toolkit.sh deploy-check --environment production --app-name myapp

# デプロイ準備ワークフロー
./scripts/mcp-workflow-orchestrator.sh deploy-prep --env staging --app myapp
```

## 💡 効率的な開発パターン

### パターン1: アイデア→実装→デプロイ（最速ルート）
```bash
# Step 1: アイデアから即座に開発開始（5分）
./scripts/mcp-efficiency-toolkit.sh quick-start --idea "新機能X"

# Step 2: 実装中の問題解決（必要時）
./scripts/mcp-efficiency-toolkit.sh quick-debug --error "発生したエラー"

# Step 3: 品質チェック（10分）
./scripts/mcp-efficiency-toolkit.sh code-review --target "実装した機能"

# Step 4: デプロイ前確認（5分）
./scripts/mcp-efficiency-toolkit.sh deploy-check --environment staging
```

### パターン2: データ駆動開発
```bash
# Step 1: データ収集・分析
./scripts/mcp-workflow-orchestrator.sh data-analysis --source "ユーザー行動データ"

# Step 2: 洞察に基づく機能設計
echo "データ分析結果に基づいて新機能を提案してください" | claude --mcp-debug

# Step 3: 機能開発
./scripts/mcp-workflow-orchestrator.sh new-feature --name "data-driven-feature"
```

### パターン3: 問題解決駆動開発
```bash
# Step 1: 問題の詳細調査
./scripts/mcp-debug-automation.sh investigate --issue "具体的な問題"

# Step 2: 解決策の実装
echo "調査結果に基づいて解決策を実装してください" | claude --mcp-debug

# Step 3: 再発防止策の設計
echo "根本的な解決と再発防止策を設計してください" | claude --mcp-debug
```

## 🔧 専門領域別のクイックコマンド

### Web開発
```bash
# React/Next.js プロジェクト開始
./scripts/mcp-workflow-orchestrator.sh new-feature --name frontend-feature --type web

# E2Eテスト自動化
echo "現在のWebアプリケーションのE2Eテストを作成し、自動実行してください" | claude --mcp-debug
```

### データエンジニアリング
```bash
# データパイプライン開発
echo "dbtを使用してデータ変換パイプラインを作成してください" | claude --mcp-debug

# AWSリソース管理
echo "データパイプライン用のAWSインフラを確認・最適化してください" | claude --mcp-debug
```

### API開発
```bash
# API統合開発
./scripts/mcp-workflow-orchestrator.sh api-integration --name "external-api" --url "https://api.example.com"

# API テスト自動化
echo "APIエンドポイントの包括的なテストを作成・実行してください" | claude --mcp-debug
```

## 📊 監視・メンテナンス

### 定期的なヘルスチェック
```bash
# 週次ヘルスチェック（毎週月曜日に実行推奨）
./scripts/mcp-debug-automation.sh auto-diagnose

# パフォーマンス分析（毎月実行推奨）
./scripts/mcp-debug-automation.sh performance --focus database
```

### セキュリティ確認
```bash
# 基本セキュリティスキャン（毎週実行推奨）
./scripts/mcp-debug-automation.sh security-scan --type basic

# 包括的セキュリティ監査（毎月実行推奨）
./scripts/mcp-debug-automation.sh security-scan --type comprehensive
```

## 🎯 目的別のワンライナー

### 新機能開発開始
```bash
echo "新機能『[機能名]』を開発します。要件: [要件]。段階的な実装計画を立て、コード骨格を作成し、テストケースを提案してください。" | claude --mcp-debug
```

### バグ調査・修正
```bash
echo "エラー『[エラー内容]』が発生しています。原因を分析し、解決策を実装し、再発防止策を提案してください。" | claude --mcp-debug
```

### パフォーマンス改善
```bash
echo "『[コンポーネント名]』のパフォーマンスを改善してください。ボトルネックを特定し、最適化を実装してください。" | claude --mcp-debug
```

### データ分析実行
```bash
echo "データ『[データソース]』を分析し、『[分析目的]』に関する洞察を抽出してください。結果をデータベースに保存し、アクション提案を作成してください。" | claude --mcp-debug
```

### コードレビュー実行
```bash
echo "『[対象コード]』のコードレビューを実行してください。品質、セキュリティ、パフォーマンスの観点から分析し、改善提案を優先順位付けしてください。" | claude --mcp-debug
```

## 🔄 統合ワークフロー例

### 完全な機能開発サイクル
```bash
# 1. 機能開始
./scripts/mcp-efficiency-toolkit.sh quick-start --idea "ユーザーダッシュボード"

# 2. 開発中の品質チェック
./scripts/mcp-efficiency-toolkit.sh code-review --target "dashboard-component"

# 3. テスト実行
./scripts/mcp-workflow-orchestrator.sh test-suite --scope "dashboard" --type e2e

# 4. デプロイ前確認
./scripts/mcp-efficiency-toolkit.sh deploy-check --environment production

# 5. デプロイ・監視
./scripts/mcp-efficiency-toolkit.sh health-monitor --interval "5分"
```

### 緊急問題対応フロー
```bash
# 1. 即座の状況確認
./scripts/mcp-efficiency-toolkit.sh quick-debug --error "サービス停止" --urgency critical

# 2. 詳細調査
./scripts/mcp-debug-automation.sh investigate --issue "サービス停止" --severity critical

# 3. 修復・復旧
echo "調査結果に基づいて緊急修復を実行してください" | claude --mcp-debug

# 4. 事後分析
echo "インシデントの事後分析を実行し、再発防止策を策定してください" | claude --mcp-debug
```

## 📚 関連ドキュメント

- [詳細開発フローガイド](MCP_DEVELOPMENT_FLOW.md)
- [AI駆動開発パターン集](../templates/ai-driven-patterns.md)
- [トラブルシューティングガイド](TROUBLESHOOTING.md)
- [ベストプラクティス集](BEST_PRACTICES.md)

## 💫 効率化のコツ

### 1. Memory MCPを積極活用
```bash
# 開発ナレッジの蓄積
echo "今日の開発で学んだことと明日のタスクを記録してください" | claude --mcp-debug

# 過去の知見活用
echo "類似の問題の解決策を過去の記録から検索してください" | claude --mcp-debug
```

### 2. Sequential Thinking MCPで複雑な問題を分解
```bash
# 複雑な機能の段階的実装
echo "複雑な機能Xを段階的に実装する計画を立ててください" | claude --mcp-debug

# 体系的な問題分析
echo "問題Yを体系的に分析し、解決手順を段階的に提案してください" | claude --mcp-debug
```

### 3. 各MCPサーバの特徴を活かす
- **Filesystem**: プロジェクト構造・コード作成
- **SQLite**: ローカルデータ管理・分析
- **AWS**: インフラ管理・監視
- **Puppeteer**: Web自動化・テスト
- **Memory**: 知識蓄積・履歴管理
- **Sequential Thinking**: 複雑な問題の段階的解決

---

**このクイックリファレンスを使って、MCP統合開発環境の力を最大限に活用してください！** 🚀✨