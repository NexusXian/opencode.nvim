-- opencode/keymaps.lua
-- 根据用户配置注册快捷键

local actions = require("opencode-tmux.actions")
local M = {}

local function map(mode, lhs, rhs, desc)
  if lhs == false then return end  -- 用户设为 false 时跳过
  vim.keymap.set(mode, lhs, rhs, { noremap = true, silent = true, desc = desc })
end

function M.setup(cfg)
  local km = cfg.keymaps
  local pn = cfg.process_name

  -- 1. 询问当前函数（Normal 模式，带输入框）
  map("n", km.ask_function, function()
    actions.ask_function(pn)
  end, "[OpenCode] Ask about current function")

  -- 2. 询问整个文件（Normal 模式，带输入框）
  map("n", km.ask_file, function()
    actions.ask_file(pn)
  end, "[OpenCode] Ask about entire file")

  -- 3. 询问选区（Visual 模式，带输入框）
  map("v", km.ask_selection, function()
    actions.ask_selection(pn)
  end, "[OpenCode] Ask about selection")

  -- 4. 快速解释函数（Normal 模式，无需输入）
  map("n", km.explain, function()
    actions.explain_function(pn)
  end, "[OpenCode] Explain current function")

  -- 5. 修复诊断错误（Normal 模式）
  map("n", km.fix_diag, function()
    actions.fix_diagnostics(pn)
  end, "[OpenCode] Fix diagnostics")

  -- 6. 审查 Git Diff（Normal 模式）
  map("n", km.review_diff, function()
    actions.review_diff(pn)
  end, "[OpenCode] Review git diff")
end

return M
