return {
  "NeogitOrg/neogit",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "sindrets/diffview.nvim",
    "nvim-telescope/telescope.nvim",
  },
  cmd = "Neogit",
  keys = {
    { "<leader>gg", "<cmd>Neogit<cr>", desc = "Neogit" },
    { "<leader>gl", "<cmd>Neogit log<cr>", desc = "Neogit Log (commit diffs)" },
  },
  opts = {
    integrations = { diffview = true },
  },
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "NeogitCommitView",
      callback = function(args)
        vim.keymap.set("n", "gd", function()
          vim.fn.search([[^\%(modified\|renamed\|new file\|deleted file\|copied\) ]], "w")
        end, { buffer = args.buf, desc = "Jump to first file diff" })
      end,
    })
  end,
}
