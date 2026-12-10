-- Smooth sideways slides. Windows slide from their edge, workspaces glide with a soft settle.
hl.config({
    animations = {
        enabled = true,
    },
})
hl.curve("glide", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.02} } })
hl.curve("glideOut", { type = "bezier", points = { {0.4, 0}, {0.6, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.2, bezier = "glide", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.3, bezier = "glideOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.2, bezier = "glide", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.6, bezier = "glide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.6, bezier = "glide", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2, bezier = "glideOut", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "linear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.6, bezier = "glide", style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.2, bezier = "glide", style = "slidevert" })
