-- opencode/sender.lua
-- 负责通过 tmux 将文本发送到 OpenCode pane

local M = {}

local function get_current_window()
  local handle = io.popen("tmux display-message -p '#I' 2>/dev/null")
  if not handle then return nil end
  local win = handle:read("*a")
  handle:close()
  win = win:gsub("%s+", "")
  if win == "" then return nil end
  return win
end

local function get_opencode_pane_in_window(process_name)
  local win = get_current_window()
  if not win then return nil end

  local cmd = string.format(
    [[tmux list-panes -t %s -F '#{pane_id} #{pane_current_command}' 2>/dev/null | grep -i '%s' | head -n1 | awk '{print $1}']],
    win,
    process_name
  )

  local handle = io.popen(cmd)
  if not handle then return nil end
  local pane = handle:read("*a")
  handle:close()
  pane = pane:gsub("%s+", "")
  if pane == "" then return nil end
  return pane
end

--- 将文本发送到当前 tmux 窗口的 OpenCode pane
---@param text string 要发送的内容
---@param process_name string OpenCode 进程名
function M.send(text, process_name)
  process_name = process_name or "OpenCode"

  local pane = get_opencode_pane_in_window(process_name)
  if not pane then
    vim.notify(
      string.format("[opencode.nvim] 在当前 tmux 窗口中未找到 %s pane！", process_name),
      vim.log.levels.WARN
    )
    return
  end

  local tmp = os.tmpname()
  local file = io.open(tmp, "w")
  if not file then
    vim.notify("[opencode.nvim] 无法创建临时文件", vim.log.levels.ERROR)
    return
  end
  file:write(text)
  file:close()

  os.execute("tmux load-buffer " .. tmp)
  os.execute("tmux paste-buffer -t " .. pane)
  os.execute("tmux send-keys -t " .. pane .. " Enter")
  os.remove(tmp)
end

return M
