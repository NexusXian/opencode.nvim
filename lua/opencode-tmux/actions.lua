-- opencode/actions.lua
-- 所有 AI 操作的具体实现

local sender = require("opencode-tmux.sender")
local M = {}

--- 弹出输入框后将 context + 用户问题一起发送
---@param context_text string 上下文内容
---@param prompt_prefix string 前缀提示
---@param process_name string
local function ask_with_context(context_text, prompt_prefix, process_name)
  vim.ui.input({ prompt = "Ask AI: " }, function(input)
    if input and input ~= "" then
      local final_msg = (prompt_prefix or "")
        .. "\n\nContext:\n"
        .. context_text
        .. "\n\nQuestion: "
        .. input
      sender.send(final_msg, process_name)
    end
  end)
end

--- 获取 Treesitter 当前光标所在的函数节点范围内的代码
---@return string|nil code, string|nil err
local function get_ts_function_code()
  local ok, ts = pcall(require, "nvim-treesitter.ts_utils")
  if not ok then
    return nil, "nvim-treesitter 未安装"
  end

  local node = ts.get_node_at_cursor()
  while node do
    local t = node:type()
    if t:find("function") or t:find("method") then
      local start_row, _, end_row, _ = node:range()
      local lines = vim.api.nvim_buf_get_lines(0, start_row, end_row + 1, false)
      local ft = vim.bo.filetype
      return "```" .. ft .. "\n" .. table.concat(lines, "\n") .. "\n```", nil
    end
    node = node:parent()
  end
  return nil, "光标处未找到函数"
end

--- 1. 询问当前函数（带输入框）
---@param process_name string
function M.ask_function(process_name)
  local code, err = get_ts_function_code()
  if not code then
    vim.notify("[opencode.nvim] " .. err, vim.log.levels.WARN)
    return
  end
  ask_with_context(code, "Regarding this function:", process_name)
end

--- 2. 询问整个文件（带输入框）
---@param process_name string
function M.ask_file(process_name)
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local content = table.concat(lines, "\n")
  local filename = vim.fn.expand("%:t")
  local ft = vim.bo.filetype
  local context = string.format(
    "File: %s\n```%s\n%s\n```",
    filename, ft, content
  )
  ask_with_context(context, "I am working on this file.", process_name)
end

--- 3. 询问选区（带输入框，Visual 模式）
---@param process_name string
function M.ask_selection(process_name)
  -- 退出 visual 模式以刷新 '< '> 标记
  local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
  vim.api.nvim_feedkeys(esc, "x", false)

  local start_row = vim.fn.getpos("'<")[2]
  local end_row   = vim.fn.getpos("'>")[2]
  if start_row > end_row then
    start_row, end_row = end_row, start_row
  end

  local lines = vim.api.nvim_buf_get_lines(0, start_row - 1, end_row, false)
  local ft = vim.bo.filetype
  local selection = "```" .. ft .. "\n" .. table.concat(lines, "\n") .. "\n```"
  ask_with_context(selection, "Regarding this snippet:", process_name)
end

--- 4. 快速解释函数（无需输入）
---@param process_name string
function M.explain_function(process_name)
  local code, err = get_ts_function_code()
  if not code then
    vim.notify("[opencode.nvim] " .. err, vim.log.levels.WARN)
    return
  end
  sender.send("Explain this function:\n\n" .. code, process_name)
end

--- 5. 修复当前 buffer 的诊断错误
---@param process_name string
function M.fix_diagnostics(process_name)
  local diagnostics = vim.diagnostic.get(0)
  if #diagnostics == 0 then
    vim.notify("[opencode.nvim] 没有诊断错误", vim.log.levels.INFO)
    return
  end
  local messages = {}
  for _, d in ipairs(diagnostics) do
    table.insert(messages, string.format("Line %d: %s", d.lnum + 1, d.message))
  end
  sender.send("Fix these errors:\n\n" .. table.concat(messages, "\n"), process_name)
end

--- 6. 审查 Git Diff
---@param process_name string
function M.review_diff(process_name)
  local handle = io.popen("git diff 2>/dev/null")
  if not handle then
    vim.notify("[opencode.nvim] 无法运行 git diff", vim.log.levels.ERROR)
    return
  end
  local diff = handle:read("*a")
  handle:close()
  if diff == "" then
    vim.notify("[opencode.nvim] git diff 为空", vim.log.levels.INFO)
    return
  end
  sender.send("Review this diff:\n\n" .. diff, process_name)
end

return M
