-- Java uses 4-space indentation
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "java", "xml", "groovy", "kotlin" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
  end,
})
