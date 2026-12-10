-- Windows fly up from the bottom edge. Close drops them down, workspaces whip across with a slight overshoot.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("quint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.curve("whip", { type = "bezier", points = { {0.2, 1.15}, {0.4, 1} } })
hl.curve("accel", { type = "bezier", points = { {0.55, 0}, {1, 0.45} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "quint", style = "slide bottom" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.3, bezier = "accel", style = "slide bottom" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.8, bezier = "whip", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.3, bezier = "quint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.5, bezier = "quint", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "accel", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "whip", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.8, bezier = "quint", style = "slidevert" })
