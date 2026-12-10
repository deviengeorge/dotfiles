-- Smooth and elegant. Windows unfold from the centre, workspaces sweep with an even ease.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("sineInOut", { type = "bezier", points = { {0.37, 0}, {0.63, 1} } })
hl.curve("cubicOut", { type = "bezier", points = { {0.33, 1}, {0.4, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "cubicOut", style = "gnomed" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.1, bezier = "sineInOut", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "sineInOut", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.7, bezier = "sineInOut" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.4, bezier = "cubicOut", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.8, bezier = "sineInOut", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.6, bezier = "sineInOut", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "cubicOut", style = "slidevert" })
