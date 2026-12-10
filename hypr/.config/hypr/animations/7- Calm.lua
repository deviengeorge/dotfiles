-- Slow, soft fades. Good for presenting or focus.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("quart", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 7, bezier = "quart", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "quart", style = "popin 95%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 7, bezier = "quart", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "quart" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 6, bezier = "quart", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 5, bezier = "quart", style = "fade" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" })  -- was 120 in hyprlang; Lua rejects speed > 100 (would drop the whole animation)
hl.animation({ leaf = "workspaces", enabled = true, speed = 8, bezier = "quart", style = "slidefade 8%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 7, bezier = "quart", style = "slidevert" })
