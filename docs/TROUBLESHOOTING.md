# MCP統合開発環境 トラブルシューティングガイド

このガイドでは、MCP統合開発環境でよく発生する問題とその解決方法を説明します。

## 🚨 Claude CLI `--mcp-debug` の問題

### 問題
```bash
claude --mcp-debug
# Error: Input must be provided either through stdin or as a prompt argument when using --print
```

### 原因
Claude CLI の `--mcp-debug` オプションは、**入力なしでは実行できません**。

### 解決方法

#### ✅ 正しい使用方法
```bash
# 方法1: パイプで入力を提供
echo "MCPサーバの状態を確認してください" | claude --mcp-debug

# 方法2: 引数としてプロンプトを提供
claude --mcp-debug "MCPサーバの接続状況を教えてください"

# 方法3: 対話的に使用
claude --mcp-debug
# (この後プロンプトを入力)
```

#### 🔧 デバッグ支援スクリプトの使用
```bash
# 包括的な環境確認
./scripts/debug-mcp.sh check-env

# MCP設定の確認
./scripts/debug-mcp.sh check-config

# Claude CLI デバッグの実行
./scripts/debug-mcp.sh claude-debug "MCPサーバの状態を確認してください"
```

## 🔧 よくある問題と解決方法

### 1. uvx コマンドが見つからない

#### 問題
```bash
command not found: uvx
```

#### 解決方法
```bash
# uvのインストール
curl -LsSf https://astral.sh/uv/install.sh | sh

# PATHに追加
export PATH="$HOME/.local/bin:$PATH"

# .zshrc または .bashrc に追加
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 2. Claude Desktop設定ディレクトリが存在しない

#### 問題
```bash
ls: /Users/xxx/Library/Application Support/Claude/: No such file or directory
```

#### 解決方法
```bash
# macOS
mkdir -p ~/Library/Application\ Support/Claude/

# Linux
mkdir -p ~/.config/Claude/

# 設定ファイルをコピー
cp .mcp/claude_desktop_config.json ~/Library/Application\ Support/Claude/
```

### 3. MCPサーバが認識されない

#### 問題
Claude Desktop でMCPサーバが利用できない

#### 解決方法
```bash
# 1. 設定ファイルの構文確認
cat ~/Library/Application\ Support/Claude/claude_desktop_config.json | jq .

# 2. MCPサーバのインストール確認
uv tool list | grep mcp-server

# 3. 必要なサーバのインストール
uvx install mcp-server-filesystem
uvx install mcp-server-sqlite

# 4. Claude Desktop再起動
# アプリケーションを完全に終了してから再起動
```

### 4. 環境変数が読み込まれない

#### 問題
MCPサーバで認証エラーや接続エラーが発生

#### 解決方法
```bash
# 1. 環境変数ファイルの存在確認
ls -la .mcp/.env

# 2. ファイルパスの確認
# claude_desktop_config.json 内のパスが正しいかチェック

# 3. 環境変数の内容確認
cat .mcp/.env | grep -v '^#' | grep -v '^$'

# 4. ファイル権限の確認
chmod 600 .mcp/.env
```

### 5. JSON構文エラー

#### 問題
```bash
JSON parse error in claude_desktop_config.json
```

#### 解決方法
```bash
# JSON構文の確認
jq . ~/Library/Application\ Support/Claude/claude_desktop_config.json

# 一般的な構文エラー:
# - 末尾のカンマ
# - 引用符の不一致
# - 括弧の不一致

# バックアップからの復元
cp ~/Library/Application\ Support/Claude/claude_desktop_config.json.backup ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

### 6. Node.js依存のMCPサーバが動作しない

#### 問題
Puppeteer MCPサーバでエラーが発生

#### 解決方法
```bash
# Node.jsのインストール確認
node --version

# Node.jsのインストール（未インストールの場合）
# nvm経由でのインストール
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install --lts
nvm use --lts

# または Homebrew経由
brew install node
```

### 7. PostgreSQL接続エラー

#### 問題
PostgreSQL MCPサーバで接続エラー

#### 解決方法
```bash
# PostgreSQLの起動確認
brew services list | grep postgresql

# PostgreSQLの起動
brew services start postgresql

# 接続テスト
psql -h localhost -U $(whoami) -d postgres

# 環境変数の確認
echo $POSTGRES_CONNECTION_STRING
```

### 8. AWS認証エラー

#### 問題
AWS MCPサーバで認証エラー

#### 解決方法
```bash
# AWS CLIの設定確認
aws configure list

# 認証情報の設定
aws configure

# 認証テスト
aws sts get-caller-identity

# プロファイルの確認
echo $AWS_PROFILE
```

## 🔍 診断コマンド集

### 環境全体の確認
```bash
# 包括的な環境確認
./scripts/debug-mcp.sh check-env

# MCP設定の詳細確認
./scripts/debug-mcp.sh check-config

# MCPサーバの動作テスト
./scripts/debug-mcp.sh test-servers
```

### 個別コンポーネントの確認
```bash
# uvx の確認
uvx --version
uv tool list

# Claude CLI の確認
claude --version

# 設定ファイルの確認
cat ~/Library/Application\ Support/Claude/claude_desktop_config.json | jq .

# 環境変数の確認
cat .mcp/.env | grep -v '^#'
```

### ログの確認
```bash
# Claude Desktop ログ
./scripts/debug-mcp.sh logs

# または手動で確認
tail -f ~/Library/Logs/Claude/mcp*.log

# システムログ（macOS）
log show --predicate 'process == "Claude"' --last 1h
```

## 🛠️ 段階的トラブルシューティング

### ステップ1: 基本環境の確認
```bash
# 1. 必要なコマンドがインストールされているか
which uvx claude jq

# 2. PATHが正しく設定されているか
echo $PATH | grep -o '[^:]*\.local/bin[^:]*'

# 3. 設定ディレクトリが存在するか
ls -la ~/Library/Application\ Support/Claude/
```

### ステップ2: 設定ファイルの検証
```bash
# 1. JSON構文の確認
jq . ~/Library/Application\ Support/Claude/claude_desktop_config.json

# 2. ファイルパスの確認
# 設定内のパスが実際に存在するかチェック

# 3. 環境変数ファイルの確認
test -f .mcp/.env && echo "環境変数ファイル存在" || echo "環境変数ファイル不存在"
```

### ステップ3: MCPサーバの確認
```bash
# 1. インストール状況の確認
uv tool list | grep mcp

# 2. 基本的なサーバのテスト
uvx run mcp-server-filesystem --help

# 3. 設定されたサーバの動作確認
./scripts/debug-mcp.sh test-servers
```

### ステップ4: Claude CLI の確認
```bash
# 1. 基本的な動作確認
echo "こんにちは" | claude

# 2. MCP付きでの動作確認
echo "MCPサーバは利用可能ですか？" | claude --mcp-debug

# 3. 詳細なデバッグ
./scripts/debug-mcp.sh claude-debug "詳細な診断を実行してください"
```

## 🚑 緊急時の修復手順

### 完全なリセットが必要な場合
```bash
# 1. バックアップの作成
cp -r ~/Library/Application\ Support/Claude/ ~/Library/Application\ Support/Claude.backup

# 2. 設定のクリア
rm -rf ~/Library/Application\ Support/Claude/

# 3. 一般的な問題の修正
./scripts/debug-mcp.sh fix-common

# 4. 設定の再作成
./.mcp-template/generators/setup-global-mcp.sh

# 5. Claude Desktop再起動
```

### 設定の段階的復旧
```bash
# 1. 最小構成から開始
echo '{"mcpServers": {}}' > ~/Library/Application\ Support/Claude/claude_desktop_config.json

# 2. 基本的なサーバから追加
echo '{"mcpServers": {"filesystem": {"command": "uvx", "args": ["mcp-server-filesystem", "'$(pwd)'"]}}}' > ~/Library/Application\ Support/Claude/claude_desktop_config.json

# 3. 動作確認後、追加のサーバを設定
```

## 📞 サポートリソース

### 内部リソース
- [詳細セットアップガイド](SETUP_GUIDE.md)
- [ベストプラクティス集](BEST_PRACTICES.md)
- [マルチプロジェクト活用ガイド](MULTI_PROJECT_GUIDE.md)

### 外部リソース
- [MCP公式ドキュメント](https://modelcontextprotocol.io/)
- [Claude Desktop MCP](https://docs.anthropic.com/en/docs/claude-code/mcp)
- [MCPサーバ一覧](https://github.com/modelcontextprotocol/servers)

### ログの提出方法
問題が解決しない場合は、以下の情報と共に報告してください：

```bash
# 環境情報の収集
./scripts/debug-mcp.sh check-env > debug-info.txt
./scripts/debug-mcp.sh check-config >> debug-info.txt
./scripts/debug-mcp.sh test-servers >> debug-info.txt

# ログの収集
./scripts/debug-mcp.sh logs >> debug-info.txt

# 設定ファイルの収集（機密情報を除く）
cat ~/Library/Application\ Support/Claude/claude_desktop_config.json >> debug-info.txt
```

---

**問題が解決しない場合は、お気軽にお問い合わせください！** 🆘