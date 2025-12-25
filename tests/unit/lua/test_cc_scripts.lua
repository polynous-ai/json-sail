-- テスト対象のスクリプトを読み込む
dofile('/workspace/conf/claude-code/cc_scripts.lua')

describe("cc_scripts", function()
    describe("ToJsonStr()", function()
        it("should process valid record without source", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                level = "info"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            assert.are.equal(1, code)
            assert.are.equal(timestamp, new_timestamp)
            assert.is_not_nil(new_record.json_str)

            -- JSON文字列をパースして内容を確認
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("test message", parsed.message)
            assert.are.equal("info", parsed.level)
            assert.is_nil(parsed.jsonsail_filename)
        end)

        it("should extract filename from source and remove source key", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "/path/to/12345678-1234-5678-9abc-123456789abc.jsonl"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            assert.are.equal(1, code)
            assert.are.equal(timestamp, new_timestamp)
            assert.is_not_nil(new_record.json_str)

            -- JSON文字列をパースして内容を確認
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("test message", parsed.message)
            assert.are.equal("12345678-1234-5678-9abc-123456789abc", parsed.jsonsail_filename)
            assert.is_nil(parsed.source)
        end)

        it("should handle Windows path separators", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "C:\\path\\to\\uuid-test-file.jsonl"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("uuid-test-file", parsed.jsonsail_filename)
        end)

        it("should handle filename with multiple dots", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "/path/to/test-uuid.backup.jsonl"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("test-uuid", parsed.jsonsail_filename)
        end)

        it("should handle source without path", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "simple-uuid.jsonl"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("simple-uuid", parsed.jsonsail_filename)
        end)

        it("should handle source without extension", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "/path/to/no-extension-uuid"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.are.equal("no-extension-uuid", parsed.jsonsail_filename)
        end)

        it("should return -1 for non-table record", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = "not a table"

            -- exec
            local code = ToJsonStr(tag, timestamp, record)

            -- verify
            assert.are.equal(-1, code)
        end)

        it("should handle empty source value", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = ""
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.is_nil(parsed.source)
            assert.is_nil(parsed.jsonsail_filename)
        end)

        it("should handle source with only path separators", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "///"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.is_nil(parsed.source)
            assert.is_nil(parsed.jsonsail_filename)
        end)

        it("should handle source with only dots", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "/path/to/..."
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.is_nil(parsed.source)
            assert.is_nil(parsed.jsonsail_filename)
        end)

        it("should handle source starting with dot", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local record = {
                message = "test message",
                source = "/path/to/.hidden-uuid.jsonl"
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.is_nil(parsed.source)
            assert.are.equal("hidden-uuid", parsed.jsonsail_filename)
        end)

        it("should handle very long path", function()
            -- setup
            local tag = "cc.log"
            local timestamp = 1234567890
            local very_long_path = "/very/long/path/" .. string.rep("a", 1000) .. "/uuid-test.jsonl"
            local record = {
                message = "test message",
                source = very_long_path
            }

            -- exec
            local code, new_timestamp, new_record = ToJsonStr(tag, timestamp, record)

            -- verify
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)

            assert.is_nil(parsed.source)
            assert.are.equal("uuid-test", parsed.jsonsail_filename)
        end)
    end)
end)