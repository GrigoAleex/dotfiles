-- Java formatting with prettier-plugin-java (installed in ~/.local/share/prettier-java).
-- Save and Ctrl+Alt+L touch only lines changed against git HEAD; <leader>jf formats the whole file.
local script = vim.fn.expand("~/.local/share/prettier-java/java-fmt-changed.py")

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { java = { "prettier_java_changed" } },
      formatters = {
        prettier_java_changed = { command = "python3", args = { "-I", script, "--path", "$FILENAME" }, stdin = true },
        prettier_java_all = { command = "python3", args = { "-I", script, "--all", "--path", "$FILENAME" }, stdin = true },
      },
    },
    keys = {
      {
        "<leader>jf",
        function() require("conform").format({ formatters = { "prettier_java_all" } }) end,
        ft = "java",
        desc = "Format whole file (prettier-java)",
      },
    },
  },
}
