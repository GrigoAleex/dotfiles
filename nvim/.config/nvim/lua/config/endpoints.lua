-- List HTTP endpoints of the current project: Spring MVC mappings from the Spring Boot
-- language server; when it reports none, JAX-RS (Jersey) @Path resources parsed from source.
local M = {}

local VERBS = { GET = true, POST = true, PUT = true, DELETE = true, PATCH = true, HEAD = true, OPTIONS = true }

local function java_files(root)
  local res = vim.system({ "git", "ls-files", "--cached", "--others", "--exclude-standard", "*.java" }, { cwd = root, text = true }):wait()
  if res.code == 0 then
    return vim.tbl_map(function(f) return root .. "/" .. f end, vim.split(res.stdout, "\n", { trimempty = true }))
  end
  return vim.fs.find(function(name) return name:match("%.java$") end, { path = root, type = "file", limit = math.huge })
end

local function join(...)
  local path = table.concat(vim.tbl_filter(function(p) return p and p ~= "" end, { ... }), "/")
  return "/" .. path:gsub("/+", "/"):gsub("^/", ""):gsub("/$", "")
end

local function is_method_signature(line)
  if line:match("^%s*@") or line:match("^%s*//") or line:match("^%s*%*") then return false end
  return line:match("^%s*public%s") or line:match("^%s*[%w_<>,%[%]%.]+%s+[%w_]+%s*%(")
end

local function jersey_items(root)
  local items = {}
  for _, file in ipairs(java_files(root)) do
    if not file:find("/test/", 1, true) then
      local lines = vim.fn.readfile(file)
      if table.concat(lines, "\n"):find("@Path", 1, true) then
        local class_path, in_class, verb, sub, ann_lnum = nil, false, nil, nil, nil
        local class_lnum, found = 1, 0
        for lnum, line in ipairs(lines) do
          local path = line:match('@Path%s*%(.-"(.-)"')
          for word in line:gmatch("@(%u+)%f[^%w]") do
            if VERBS[word] then verb, ann_lnum = word, ann_lnum or lnum end
          end
          if not in_class then
            if path then class_path, class_lnum = path, lnum end
            if line:match("%f[%w]class%s") or line:match("%f[%w]interface%s") then in_class = true end
          else
            if path then sub, ann_lnum = path, ann_lnum or lnum end
            if is_method_signature(line) then
              if verb or sub then
                local url = join(class_path, sub)
                table.insert(items, {
                  text = string.format("%-7s %-70s %s:%d", verb or "SUB", url, vim.fs.basename(file), ann_lnum),
                  file = file,
                  pos = { ann_lnum, 0 },
                })
                found = found + 1
              end
              verb, sub, ann_lnum = nil, nil, nil
            end
          end
        end
        if class_path and found == 0 then
          -- resource methods come from a superclass (e.g. a shared library base resource)
          table.insert(items, {
            text = string.format("%-7s %-70s %s:%d", "INHERIT", join(class_path), vim.fs.basename(file), class_lnum),
            file = file,
            pos = { class_lnum, 0 },
          })
        end
      end
    end
  end
  table.sort(items, function(a, b) return a.text:sub(9) < b.text:sub(9) end)
  return items
end

local function spring_items(bufnr)
  local client = vim.lsp.get_clients({ name = "spring-boot" })[1]
  if not client then return {} end
  local res = client:request_sync("workspace/symbol", { query = "@/" }, 10000, bufnr)
  local items = {}
  for _, sym in ipairs(res and res.result or {}) do
    local loc = sym.location
    if loc and loc.range then
      table.insert(items, {
        text = sym.name,
        file = vim.uri_to_fname(loc.uri),
        pos = { loc.range.start.line + 1, loc.range.start.character },
      })
    end
  end
  return items
end

function M.pick()
  local root = LazyVim.root()
  local items, kind = spring_items(0), "Spring MVC"
  if #items == 0 then
    items, kind = jersey_items(root), "Jersey"
  end
  if #items == 0 then
    vim.notify("No Spring MVC or Jersey endpoints found in " .. root .. " (Spring index may still be loading)", vim.log.levels.WARN)
    return
  end
  Snacks.picker({ title = kind .. " endpoints (" .. #items .. ")", items = items, format = "text", preview = "file" })
end

M._jersey_items = jersey_items
M._spring_items = spring_items

return M
