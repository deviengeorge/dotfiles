-- Workspace to monitor mapping. nwg-displays may overwrite this file.

hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1", default = true })
for ws = 3, 9 do
    hl.workspace_rule({ workspace = tostring(ws), monitor = "HDMI-A-1" })
end
hl.workspace_rule({ workspace = "special", gaps_in = 8, gaps_out = 16 })
