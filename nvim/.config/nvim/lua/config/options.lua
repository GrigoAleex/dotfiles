local opt = vim.opt
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.colorcolumn = "120"
opt.relativenumber = false -- IntelliJ-style absolute line numbers

-- Legacy repos: .editorconfig trim_trailing_whitespace would rewrite untouched lines on every save.
-- Only formatted (changed) lines get trimmed, by prettier-java.
require("editorconfig").properties.trim_trailing_whitespace = nil
