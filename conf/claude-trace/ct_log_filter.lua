local cjson = require("cjson")
local KEEP_REQUEST = {"body"}
local KEEP_RESPONSE = {"body"}

local function pick(record, keep)
    local new = {}
    if type(record) ~= "table" then return new end

    for _, key in ipairs(keep) do
        if record[key] ~= nil then
            new[key] = record[key]
        end
    end

    return new
end

function FilterToJsonStr(tag, timestamp, record)
    local request = record["request"]
    local response = record["response"]
    -- request, responesのキーがなければログをdropする
    if request == nil or response == nil then
        return -1
    end

    local new = {
        request = pick(request, KEEP_REQUEST),
        response = pick(response, KEEP_RESPONSE)
    }

    -- metadataには user_idが含まれているため削除
    if type(new.request.body)  == "table" then new.request.body.metadata  = nil end
    if type(new.response.body) == "table" then new.response.body.metadata = nil end

    return 1, timestamp, {json_str = cjson.encode(new)}
end
