# json-sail

fluent-bitを用いて特定のフォルダ以下のデータをjson-data-forgeへ送信するためのリポジトリです。

## 概要

このプロジェクトは、fluent-bitを利用してJSONログファイルを監視し、json-data-forgeサーバーに自動送信する機能を提供します。

## セットアップ

### 事前準備

1. **環境設定ファイルの作成**
   
   `.env`ファイルを作成し、以下の設定を記載してください。

   ```bash
   LOG_ORIGIN=json-sail-sample     # correlation_idの値
   HOST=host.docker.internal       # json-data-forgeのhost
   PORT=9100                       # json-data-forgeのport  
   URI=/save/batch                 # json-data-forgeのエンドポイントのパス
   FLB_PROFILE=claude-code         # conf以下の設定ファイルのパス
   PROJECT_NAME=*                  # claude codeの送信したいプロジェクトの名前.`*`で全てのプロジェクトのログ送信
   ```

2. **Dockerイメージのビルド**
   
   以下のコマンドでDockerイメージを作成します。

   ```bash
   ./build.sh
   ```

### アプリケーションの起動

`./run.sh`スクリプトを使用してjson-sailコンテナを起動します。

```bash
# 使用方法
./run_container.sh <環境変数ファイル> <ログ保存先> <fluent-bit状態DB保存先>

# 実行例
./run_container.sh .env ./logs ./state
```

**パラメータ説明:**
- `<環境変数ファイル>`: 事前準備で作成した.envファイル
- `<ログ保存先>`: 監視対象のログファイルを格納するフォルダ
- `<fluent-bit状態DB保存先>`: fluent-bitの状態管理用DBの保存先

> **Note:** ログの保存先やDBの保存先は、ボリューム名で指定することでDockerボリュームを利用することもできます。

### ログ送信の動作確認

指定したフォルダにJSONLファイルが書き込まれると、自動的にjson-data-forgeへログが送信されます。

```bash
# サンプルログの確認
$ cat data/sample.jsonl
{"request":{"timestamp":1755091715.008,...

# テストログの送信
$ head -n 1 data/sample.jsonl >> logs/test.jsonl

# 送信結果の表示例
[{"date":1755091716.572,"json_str":"{\"response\":{...
[2025/08/27 13:37:21] [ info] [output:http:http.1] host.docker.internal:9100, HTTP status=200
{"status":"ok","inserted":1,"failed":0,"first_error":""}
```

## 開発環境

### 開発セットアップ

- devcontainerを使用して開発を行います
- コンテナ内でfluent-bitを直接起動する場合は以下のようにconfファイルを直接指定して起動してください

```bash
/fluent-bit/bin/fluent-bit -c conf/claude-trace/claude-trace.conf
```

### 設定ファイルの追加

新しいfluent-bit設定ファイルを追加する場合：

1. `conf/`ディレクトリ以下に新しいフォルダを作成
2. フォルダ名と`.conf`ファイル名を同じにする
3. パス構造を統一する

**例: claude-trace設定の場合**

```bash
$ ls conf/claude-trace/claude-trace.conf
conf/claude-trace/claude-trace.conf    # パスと設定ファイル名を統一
```

この構造により、設定ファイルの管理と読み込みが容易になります。

この設定ファイルを上記の`.env`の`FLB_PROFILE`で指定します