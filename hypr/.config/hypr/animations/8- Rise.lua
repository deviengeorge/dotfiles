-- Fast vertical flow. Workspaces stack up and down, windows rise in.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("expo", { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("accel", { type = "bezier", points = { {0.3, 0}, {0.8, 0.15} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "expo", style = "slidefadevert 15%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.3, bezier = "accel", style = "popin 88%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "expo", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "expo" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.5, bezier = "expo", style = "slidevert" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "accel", style = "fade" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.3, bezier = "expo", style = "slidefadevert 25%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "expo", style = "slidefade 15%" })
