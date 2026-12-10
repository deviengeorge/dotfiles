return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      sources = {
        explorer = {
          win = {
            list = {
              keys = {
                -- Peek: open highlighted file in the main window (full window),
                -- then bounce focus back to the explorer. Move j/k + <C-p> again
                -- to swap the previewed file. Note: it's the real buffer (editable),
                -- not a locked read-only preview.
                ["<c-p>"] = function(picker, item)
                  Snacks.picker.actions.jump(picker, item)
                  vim.schedule(function()
                    picker:focus("list", { show = true })
                  end)
                end,
              },
            },
          },
        },
      },
    },
  },
  keys = {
    -- Focus the explorer: open it if closed, focus it if already visible.
    -- Never closes it (unlike <leader>e which toggles).
    {
      "<leader>E",
      function()
        local explorer = Snacks.picker.get({ source = "explorer" })[1]
        if explorer then
          explorer:focus("list", { show = true })
        else
          Snacks.explorer()
        end
      end,
      desc = "Focus Explorer (no toggle)",
    },
  },
}
