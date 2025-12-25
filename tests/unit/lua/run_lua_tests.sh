#!/bin/bash

# #setup
# Luaテスト実行スクリプト
# bustedが存在しない場合はluarocksでインストールし、テストを実行する

set -e

cd "$(dirname "$0")"

echo "=== Lua Unit Test Runner ==="

install_busted() {
    echo "Installing busted..."
    
    # #exec
    if luarocks install busted; then
        echo "✓ busted installed successfully"
    else
        echo "✗ Failed to install busted"
        exit 1
    fi
}

check_or_install_busted() {
    echo "Checking for busted..."
    
    # #setup - bustedの存在確認
    if command -v busted >/dev/null 2>&1; then
        echo "✓ busted found: $(busted --version)"
        return 0
    fi
    
    # bustedがパッケージとしてインストールされているかチェック
    if lua -e "require('busted')" 2>/dev/null; then
        echo "✓ busted library found"
        return 0
    fi
    
    # #exec - bustedが見つからない場合はインストール
    echo "busted not found, installing..."
    install_busted
}

run_tests() {
    echo "Running Lua tests..."
    
    # テストファイルを検索
    local test_files
    test_files=$(find . -name "test_*.lua" -type f)
    
    if [ -z "$test_files" ]; then
        echo "⚠ No test files found (test_*.lua)"
        return 0
    fi
    
    echo "Found test files:"
    echo "$test_files" | sed 's/^/  - /'
    echo
    
    # #exec - テスト実行
    local failed_tests=0
    
    busted test_*.lua
}

main() {
    echo "Starting Lua test execution..."
    echo
    
    check_or_install_busted
    echo
    
    run_tests
}

# スクリプトが直接実行された場合のみmainを呼び出す
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi