return {
  { "folke/which-key.nvim", opts = { spec = { { "<leader>j", group = "java/spring" } } } },
  -- IntelliJ-like file tree on the left, auto-follow current file
  { "nvim-neo-tree/neo-tree.nvim", opts = { filesystem = { follow_current_file = { enabled = true } } } },
}
