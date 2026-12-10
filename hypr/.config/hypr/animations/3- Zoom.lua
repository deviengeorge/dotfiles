-- GNOME-style grow and fade. Windows grow from their centre line.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("easeOut", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.curve("easeIn", { type = "bezier", points = { {0.64, 0}, {0.78, 0} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "easeOut", style = "gnomed" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "easeIn", style = "gnomed" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "easeOut", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.5, bezier = "easeOut" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 3.5, bezier = "easeOut", style = "popin 92%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.5, bezier = "easeIn", style = "popin 92%" })
hl.animation({ leaf = "border", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4.5, bezier = "easeOut", style = "fade" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "easeOut", style = "fade" })
