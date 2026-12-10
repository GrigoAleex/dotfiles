-- IntelliJ-style shortcuts (on top of LazyVim's <leader> keymaps; press <space> to see them all)
local map = vim.keymap.set

-- Editing / navigation
map({ "n", "v" }, "<A-CR>", vim.lsp.buf.code_action, { desc = "Show intention actions (Alt+Enter)" })
map("n", "<S-F6>", vim.lsp.buf.rename, { desc = "Rename (Shift+F6)" })
map("n", "<F18>", vim.lsp.buf.rename, { desc = "Rename (Shift+F6)" }) -- some terminals send F18 for S-F6
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<C-b>", vim.lsp.buf.definition, { desc = "Go to declaration (Ctrl+B)" })
map("n", "<C-A-b>", vim.lsp.buf.implementation, { desc = "Go to implementation (Ctrl+Alt+B)" })
map("n", "<A-F7>", function() Snacks.picker.lsp_references() end, { desc = "Find usages (Alt+F7)" })
map("n", "<C-A-o>", function()
  if vim.bo.filetype == "java" then require("jdtls").organize_imports() end
end, { desc = "Optimize imports (Ctrl+Alt+O)" })
map({ "n", "v" }, "<C-A-l>", function() LazyVim.format({ force = true }) end, { desc = "Reformat code (Ctrl+Alt+L)" })
map({ "n", "v" }, "<A-Insert>", function()
  vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
end, { desc = "Generate… (Alt+Insert)" })
map("n", "<C-e>", function() Snacks.picker.recent() end, { desc = "Recent files (Ctrl+E)" })
map("n", "<C-n>", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Go to class/symbol (Ctrl+N)" })
map("n", "<C-F12>", function() Snacks.picker.lsp_symbols() end, { desc = "File structure (Ctrl+F12)" })
map("n", "<A-1>", "<cmd>Neotree toggle reveal<cr>", { desc = "Project tool window (Alt+1)" })
map("n", "<A-6>", function() Snacks.picker.diagnostics() end, { desc = "Problems (Alt+6)" })
map({ "n", "t" }, "<A-F12>", function() Snacks.terminal() end, { desc = "Terminal (Alt+F12)" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Comment line (Ctrl+/)" })
map("v", "<C-/>", "gc", { remap = true, desc = "Comment selection (Ctrl+/)" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Comment line" })
map("v", "<C-_>", "gc", { remap = true, desc = "Comment selection" })
map("n", "<A-S-Up>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("n", "<A-S-Down>", "<cmd>m .+1<cr>==", { desc = "Move line down" })

-- Debugger (IntelliJ keys)
map("n", "<C-F8>", function() require("dap").toggle_breakpoint() end, { desc = "Toggle breakpoint (Ctrl+F8)" })
map("n", "<F32>", function() require("dap").toggle_breakpoint() end, { desc = "Toggle breakpoint" }) -- C-F8 in some terminals
map("n", "<F9>", function() require("dap").continue() end, { desc = "Resume / start debug (F9)" })
map("n", "<F8>", function() require("dap").step_over() end, { desc = "Step over (F8)" })
map("n", "<F7>", function() require("dap").step_into() end, { desc = "Step into (F7)" })
map("n", "<S-F8>", function() require("dap").step_out() end, { desc = "Step out (Shift+F8)" })
map("n", "<F20>", function() require("dap").step_out() end, { desc = "Step out" })
map("n", "<C-F2>", function() require("dap").terminate() end, { desc = "Stop (Ctrl+F2)" })

-- Build & run (Maven / Gradle, wrapper-aware) — <leader>j group
local function build_cmd(task)
  local root = LazyVim.root()
  local has = function(f) return vim.uv.fs_stat(root .. "/" .. f) ~= nil end
  local cmds
  if has("pom.xml") then
    local mvn = has("mvnw") and "./mvnw" or "mvn"
    cmds = { run = mvn .. " spring-boot:run", build = mvn .. " clean package", test = mvn .. " test",
             install = mvn .. " clean install -DskipTests" }
  elseif has("build.gradle") or has("build.gradle.kts") then
    local g = has("gradlew") and "./gradlew" or "gradle"
    cmds = { run = g .. " bootRun", build = g .. " build", test = g .. " test", install = g .. " build -x test" }
  else
    vim.notify("No pom.xml / build.gradle in " .. root, vim.log.levels.WARN)
    return
  end
  Snacks.terminal(cmds[task], { cwd = root, interactive = true, win = { position = "bottom" } })
end
map("n", "<leader>jr", function() build_cmd("run") end, { desc = "Spring Boot: run app" })
map("n", "<S-F10>", function() build_cmd("run") end, { desc = "Run Spring Boot app (Shift+F10)" })
map("n", "<F22>", function() build_cmd("run") end, { desc = "Run Spring Boot app" })
map("n", "<leader>jb", function() build_cmd("build") end, { desc = "Build (package)" })
map("n", "<C-F9>", function() build_cmd("build") end, { desc = "Build project (Ctrl+F9)" })
map("n", "<leader>ji", function() build_cmd("install") end, { desc = "Install (skip tests)" })
map("n", "<leader>jt", function() build_cmd("test") end, { desc = "Run all tests (build tool)" })
map("n", "<leader>jd", function() require("dap").continue() end, { desc = "Debug main class" })
map("n", "<leader>je", function() require("config.endpoints").pick() end, { desc = "List endpoints (Spring MVC / Jersey)" })
map("n", "<leader>ju", function()
  if vim.bo.filetype == "java" then require("jdtls").update_projects_config() end
end, { desc = "Reload Maven/Gradle project" })
