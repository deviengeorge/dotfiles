-- Light, airy lift-in. Windows rise slightly while fading, workspaces drift with a wide fade.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("quint", { type = "bezier", points = { {0.22, 1}, {0.3, 1} } })
hl.curve("quintIn", { type = "bezier", points = { {0.64, 0}, {0.78, 0} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.1, bezier = "quint", style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.1, bezier = "quintIn", style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.1, bezier = "quint", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.8, bezier = "quint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.8, bezier = "quint", style = "popin 94%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.1, bezier = "quintIn", style = "popin 94%" })
hl.animation({ leaf = "border", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "quint", style = "slidefade 25%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.1, bezier = "quint", style = "slidefadevert 15%" })
