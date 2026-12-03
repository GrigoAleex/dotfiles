-- Note-taking: Obsidian-style vault in ~/Notes + markdown live preview.
-- Everything lives under <leader>o (press <space>o to see the menu).
local vault = vim.fn.expand("~/Notes")

return {
  { "folke/which-key.nvim", opts = { spec = { { "<leader>o", group = "notes" } } } },

  -- Vault management: wiki-links [[...]], daily notes, backlinks, tags, templates
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    cmd = "Obsidian",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>on", "<cmd>Obsidian new<cr>", desc = "New note" },
      { "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Open note" },
      { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search notes (grep)" },
      { "<leader>od", "<cmd>Obsidian today<cr>", desc = "Today's daily note" },
      { "<leader>oy", "<cmd>Obsidian yesterday<cr>", desc = "Yesterday's daily note" },
      { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
      { "<leader>ol", "<cmd>Obsidian links<cr>", desc = "Links in note" },
      { "<leader>og", "<cmd>Obsidian tags<cr>", desc = "Tags" },
      { "<leader>ot", "<cmd>Obsidian template<cr>", desc = "Insert template" },
      { "<leader>oc", "<cmd>Obsidian toggle_checkbox<cr>", desc = "Toggle checkbox" },
      { "<leader>oe", function() vim.cmd.edit(vault) end, desc = "Browse vault" },
    },
    opts = {
      legacy_commands = false,
      workspaces = { { name = "notes", path = vault } },
      notes_subdir = "inbox",
      new_notes_location = "notes_subdir",
      daily_notes = { folder = "daily", date_format = "%Y-%m-%d", template = "daily.md" },
      templates = { folder = "templates", date_format = "%Y-%m-%d", time_format = "%H:%M" },
      picker = { name = "snacks.picker" },
      -- readable filenames: "My Idea" -> my-idea.md (falls back to a timestamp)
      note_id_func = function(title)
        if title and title ~= "" then
          return (title:gsub("%s+", "-"):gsub("[^%w%-]", ""):lower())
        end
        return tostring(os.date("%Y%m%d%H%M"))
      end,
      ui = { enable = false }, -- render-markdown.nvim handles in-buffer rendering
    },
  },

  -- Live preview in the browser, scrolls in sync with the cursor
  {
    "iamcco/markdown-preview.nvim",
    keys = {
      { "<leader>op", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Live preview (browser)" },
    },
    init = function()
      vim.g.mkdp_auto_close = 1 -- close the tab when leaving the buffer
      vim.g.mkdp_refresh_slow = 0 -- update while typing, not only on save
      vim.g.mkdp_theme = "dark"
    end,
  },

  -- Pretty rendering right inside the editor (headings, checkboxes, tables, code)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    keys = {
      { "<leader>or", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle in-editor render" },
    },
    opts = {
      checkbox = { enabled = true },
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
    },
  },
}
