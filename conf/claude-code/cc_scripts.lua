local cjson = require("cjson")

function ToJsonStr(tag, timestamp, record)
    if (type(record)) ~= "table" then
        return -1
    end

    local source_value = record["source"]
    if source_value ~= nil then
        record["source"] = nil

        local path = source_value:match("[^/\\]+$")
        if path then
            local filename = path:match("^%.([^%.]+)") or path:match("^([^%.]+)")
            if filename and filename ~= "" then
                record["jsonsail_filename"] = filename
            end
        end
    end

    return 1, timestamp, {json_str = cjson.encode(record)}
end
