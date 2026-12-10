-- Start the Claude Code IDE server with nvim, so `claude` in another tmux pane can attach via /ide.
return {
  {
    "coder/claudecode.nvim",
    lazy = false,
    keys = {
      { "<leader>aa", function() require("config.claude_inline").ask() end, mode = { "n", "v" }, desc = "Ask Claude (inline)" },
      { "<leader>ay", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
    },
  },
}
