-- <leader>aa: ask headless `claude -p` for a small task on the cursor line or visual selection.
-- Edits land on disk and the buffer reloads; answers (explain, why...) open in a float.
local M = {}

local TOOLS = "Read,Edit,MultiEdit,Write,Glob,Grep"
local SYSTEM = "You are called from Neovim for one small, focused task at the given code location. "
  .. "If the instruction asks for a change (rename, move, extract, fix...), edit the files directly, "
  .. "update every reference, and reply with one short line saying what changed. "
  .. "If it asks a question (explain, why, what), edit nothing and answer concisely in Markdown."
local SPINNER = { "·", "✢", "✳", "✶", "✻", "✽", "✻", "✶", "✳", "✢" }
local VERBS = { "Thinking", "Pondering", "Clauding", "Cogitating", "Noodling", "Brewing" }
local NS = vim.api.nvim_create_namespace("claude_inline")
local NOTIFY_ID = "claude_inline"

local function capture()
  local mode = vim.fn.mode()
  local s, e = vim.fn.line("."), vim.fn.line(".")
  if mode:match("[vV\22]") then
    s = vim.fn.line("v")
    if s > e then s, e = e, s end
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  end
  return {
    buf = vim.api.nvim_get_current_buf(),
    file = vim.fn.expand("%:."),
    ft = vim.bo.filetype,
    s = s,
    e = e,
    word = vim.fn.expand("<cword>"),
    text = table.concat(vim.api.nvim_buf_get_lines(0, s - 1, e, false), "\n"),
  }
end

local function build_prompt(ctx, instruction)
  return table.concat({
    ("File: %s"):format(ctx.file),
    ("Lines %d-%d:"):format(ctx.s, ctx.e),
    "```" .. ctx.ft,
    ctx.text,
    "```",
    ("Symbol under cursor: %s"):format(ctx.word),
    "",
    "Instruction: " .. instruction,
  }, "\n")
end

local function show(text)
  Snacks.win({
    text = text,
    ft = "markdown",
    width = 0.6,
    height = 0.5,
    border = "rounded",
    title = " Claude ",
    wo = { wrap = true, linebreak = true },
    keys = { q = "close", ["<Esc>"] = "close" },
  })
end

local function elapsed(job)
  return math.floor((vim.uv.now() - job.started) / 1000)
end

local function notify(msg, level, timeout)
  Snacks.notifier.notify(msg, level, { id = NOTIFY_ID, title = "Claude", timeout = timeout })
end

local function tool_status(name, input)
  local file = input.file_path and vim.fn.fnamemodify(input.file_path, ":t") or ""
  local labels = {
    Read = "Reading " .. file,
    Edit = "Editing " .. file,
    MultiEdit = "Editing " .. file,
    Write = "Writing " .. file,
    Grep = "Searching " .. (input.pattern or ""),
    Glob = "Finding " .. (input.pattern or ""),
  }
  return labels[name] or name
end

local function on_event(job, event)
  if event.type == "assistant" then
    for _, block in ipairs(event.message and event.message.content or {}) do
      if block.type == "thinking" then
        job.status = "Thinking…"
      elseif block.type == "text" then
        job.status = "Writing answer…"
      elseif block.type == "tool_use" then
        job.status = tool_status(block.name, block.input or {})
      end
    end
  elseif event.type == "user" then
    job.status = VERBS[math.random(#VERBS)] .. "…"
  elseif event.type == "result" then
    job.result, job.is_error = event.result, event.is_error
  end
end

local function start_indicator(ctx, instruction, job)
  local frame, timer = 0, vim.uv.new_timer()
  timer:start(0, 120, vim.schedule_wrap(function()
    if not vim.api.nvim_buf_is_valid(ctx.buf) then return end
    frame = frame % #SPINNER + 1
    local line = ("%s %s (%ds)"):format(SPINNER[frame], job.status, elapsed(job))
    pcall(vim.api.nvim_buf_set_extmark, ctx.buf, NS, ctx.s - 1, 0, {
      id = 1,
      virt_text = { { "  " .. line, "DiagnosticVirtualTextInfo" } },
      virt_text_pos = "eol",
      end_row = ctx.e - 1,
      sign_text = "✻",
      sign_hl_group = "DiagnosticInfo",
    })
    notify(line .. "\n" .. instruction, vim.log.levels.INFO, false)
  end))
  return timer
end

local function stop_indicator(ctx, timer)
  timer:stop()
  timer:close()
  if vim.api.nvim_buf_is_valid(ctx.buf) then vim.api.nvim_buf_clear_namespace(ctx.buf, NS, 0, -1) end
end

local function run(ctx, instruction)
  if vim.bo[ctx.buf].modified and vim.bo[ctx.buf].buftype == "" then
    vim.api.nvim_buf_call(ctx.buf, function() vim.cmd("silent write") end)
  end
  local job = { status = VERBS[math.random(#VERBS)] .. "…", started = vim.uv.now() }
  local timer = start_indicator(ctx, instruction, job)
  local pending = ""
  vim.system({
    "claude", "-p",
    "--output-format", "stream-json", "--verbose",
    "--permission-mode", "acceptEdits",
    "--allowedTools", TOOLS,
    "--append-system-prompt", SYSTEM,
    build_prompt(ctx, instruction),
  }, {
    cwd = LazyVim.root(),
    text = true,
    stdout = function(_, data)
      pending = pending .. (data or "")
      for line in pending:gmatch("([^\n]*)\n") do
        local ok, event = pcall(vim.json.decode, line)
        if ok and type(event) == "table" then on_event(job, event) end
      end
      pending = pending:match("[^\n]*$")
    end,
  }, vim.schedule_wrap(function(res)
    stop_indicator(ctx, timer)
    vim.cmd("checktime")
    local secs = elapsed(job)
    if res.code ~= 0 or job.is_error or not job.result then
      local err = job.result or vim.trim(res.stderr or "")
      notify(("✗ Failed after %ds\n%s"):format(secs, err), vim.log.levels.ERROR, 5000)
      return
    end
    notify(("✓ Done in %ds"):format(secs), vim.log.levels.INFO, 2000)
    show(vim.trim(job.result))
  end))
end

function M.ask()
  local ctx = capture()
  vim.ui.input({ prompt = "Claude: " }, function(instruction)
    if instruction and vim.trim(instruction) ~= "" then run(ctx, instruction) end
  end)
end

return M
