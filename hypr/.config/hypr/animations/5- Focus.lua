-- Barely-there motion. Quick fades and tiny scales that never pull your eye.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("out", { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.2, bezier = "out", style = "popin 97%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.8, bezier = "out", style = "popin 97%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.5, bezier = "out", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.2, bezier = "out" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2, bezier = "out", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.6, bezier = "out", style = "fade" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.8, bezier = "out", style = "slidefade 5%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "out", style = "fade" })
