-- lib/hyprlang.lua
-- Tiny read-only bridge for the few files that OTHER tools still write in hyprlang syntax.
-- The Lua config API has no `source` for hyprlang files, so we parse the two shapes we need:
--
--   vars(path)      `$name = value` lines        (wallust/wallust-hyprland.conf)
--   monitors(path)  `monitor = name,mode,...`    (monitors.conf: nwg-displays / set-monitor.sh,
--                                                 UserConfigs/LaptopDisplay.conf: kbd-font-watch.sh)
--
-- Missing files are skipped silently (hyprlang `source` of a missing file was an error; here the
-- rest of the config keeps loading). Files read with io.open are NOT watched for auto-reload; the
-- tools that write them already run `hyprctl reload` (or the user does).

local M = {}

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- hyprlang comments: '#' starts a comment, '##' is a literal '#'
local function strip_comment(line)
    local out, i = {}, 1
    while i <= #line do
        local c = line:sub(i, i)
        if c == "#" then
            if line:sub(i + 1, i + 1) == "#" then
                out[#out + 1] = "#"
                i = i + 2
            else
                break
            end
        else
            out[#out + 1] = c
            i = i + 1
        end
    end
    return trim(table.concat(out))
end

local function each_line(path)
    local f = io.open(path, "r")
    if not f then
        return function() return nil end
    end
    local content = f:read("a")
    f:close()
    return content:gmatch("[^\n]*")
end

local function expand(value, vars)
    return (value:gsub("%$([%w_]+)", function(n) return vars[n] or os.getenv(n) end))
end

--- Parse `$name = value` lines. Returns { name = value }.
function M.vars(path)
    local vars = {}
    for raw in each_line(path) do
        local line = strip_comment(raw)
        local name, value = line:match("^%$([%w_]+)%s*=%s*(.-)$")
        if name then
            vars[name] = expand(value, vars)
        end
    end
    return vars
end

-- hyprlang monitor extra args -> hl.monitor field names (same names, numbers where numeric)
local NUMERIC = {
    bitdepth = true, vrr = true, transform = true, sdrbrightness = true, sdrsaturation = true,
    sdr_min_luminance = true, sdr_max_luminance = true, min_luminance = true, max_luminance = true,
    max_avg_luminance = true, supports_wide_color = true, supports_hdr = true,
}

--- Turn one hyprlang `monitor = ...` value into an hl.monitor spec (or nil + error).
function M.monitor_spec(value)
    local f = {}
    for part in (value .. ","):gmatch("(.-),") do
        f[#f + 1] = trim(part)
    end
    local spec = { output = f[1] or "" }
    if f[2] == "disable" or f[2] == "disabled" then
        spec.disabled = true
        return spec
    end
    if f[2] == "addreserved" then
        return nil, "monitor " .. spec.output .. ": 'addreserved' is not supported by this bridge"
    end
    spec.mode = f[2]
    spec.position = f[3]
    if f[4] then
        spec.scale = tonumber(f[4]) or f[4]
    end
    local i = 5
    while f[i] do
        local key, val = f[i], f[i + 1]
        if val == nil then
            return nil, "monitor " .. spec.output .. ": dangling argument '" .. key .. "'"
        end
        spec[key] = NUMERIC[key] and (tonumber(val) or val) or val
        i = i + 2
    end
    return spec
end

--- Apply every active `monitor = ...` line of a hyprlang file via hl.monitor. Returns count.
function M.monitors(path)
    local n = 0
    for raw in each_line(path) do
        local line = strip_comment(raw)
        local value = line:match("^monitor%s*=%s*(.-)$")
        if value then
            local spec, err = M.monitor_spec(value)
            if spec then
                hl.monitor(spec)
                n = n + 1
            else
                hl.notification.create({ text = "hyprlang bridge: " .. err, timeout = 8000 })
            end
        end
    end
    return n
end

return M
