-- テスト対象のスクリプトを読み込む
dofile('/workspace/conf/claude-trace/ct_log_filter.lua')

describe("ct_log_filter", function()
    describe("FilterToJsonStr()", function()
        it("should process valid request and response", function()
            -- setup
            local tag = "ct.trace"
            local timestamp = 1234567890
            local record = {
                request = {
                    body = {message = "test request", metadata = {user_id = "user123"}},
                    headers = "some headers"
                },
                response = {
                    body = {result = "test response", metadata = {user_id = "user123"}},
                    status = 200
                }
            }
            
            -- exec
            local code, new_timestamp, new_record = FilterToJsonStr(tag, timestamp, record)
            
            -- verify
            assert.are.equal(1, code)
            assert.are.equal(timestamp, new_timestamp)
            assert.is_not_nil(new_record.json_str)
            
            -- JSON文字列をパースして内容を確認
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)
            
            assert.is_not_nil(parsed.request.body)
            assert.is_not_nil(parsed.response.body)
            assert.are.equal("test request", parsed.request.body.message)
            assert.are.equal("test response", parsed.response.body.result)
            
            -- metadataが削除されていることを確認
            assert.is_nil(parsed.request.body.metadata)
            assert.is_nil(parsed.response.body.metadata)
            
            -- KEEP配列で指定されていないフィールドが除外されていることを確認
            assert.is_nil(parsed.request.headers)
            assert.is_nil(parsed.response.status)
        end)
        
        it("should drop record when request is missing", function()
            -- setup
            local tag = "ct.trace"
            local timestamp = 1234567890
            local record = {
                response = {
                    body = {result = "test response"}
                }
            }
            
            -- exec
            local code = FilterToJsonStr(tag, timestamp, record)
            
            -- verify
            assert.are.equal(-1, code)
        end)
        
        it("should drop record when response is missing", function()
            -- setup
            local tag = "ct.trace"
            local timestamp = 1234567890
            local record = {
                request = {
                    body = {message = "test request"}
                }
            }
            
            -- exec
            local code = FilterToJsonStr(tag, timestamp, record)
            
            -- verify
            assert.are.equal(-1, code)
        end)
        
        it("should drop record when both request and response are missing", function()
            -- setup
            local tag = "ct.trace"
            local timestamp = 1234567890
            local record = {
                other_field = "some value"
            }
            
            -- exec
            local code = FilterToJsonStr(tag, timestamp, record)
            
            -- verify
            assert.are.equal(-1, code)
        end)
        
        it("should handle non-table body fields", function()
            -- setup
            local tag = "ct.trace"
            local timestamp = 1234567890
            local record = {
                request = {
                    body = "string body"
                },
                response = {
                    body = "string response"
                }
            }
            
            -- exec
            local code, new_timestamp, new_record = FilterToJsonStr(tag, timestamp, record)
            
            -- verify
            assert.are.equal(1, code)
            assert.are.equal(timestamp, new_timestamp)
            assert.is_not_nil(new_record.json_str)
            
            local cjson = require("cjson")
            local parsed = cjson.decode(new_record.json_str)
            
            assert.are.equal("string body", parsed.request.body)
            assert.are.equal("string response", parsed.response.body)
        end)
    end)
end)