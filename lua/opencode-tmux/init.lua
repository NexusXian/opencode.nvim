local M = {}

M.config = {
  -- OpenCode 进程名（用于在 tmux pane 中匹配）
  process_name = "OpenCode",

  -- 快捷键配置，设为 false 可禁用该快捷键
  keymaps = {
    ask_function  = "<leader>aq",  -- 询问当前函数（带输入框）
    ask_file      = "<leader>aa",  -- 询问整个文件（带输入框）
    ask_selection = "<leader>as",  -- 询问选区（带输入框）
    explain       = "<leader>ae",  -- 快速解释函数
    fix_diag      = "<leader>ad",  -- 修复诊断错误
    review_diff   = "<leader>ag",  -- 审查 Git Diff
  },
}

function M.setup(user_config)
  M.config = vim.tbl_deep_extend("force", M.config, user_config or {})
  require("opencode-tmux.keymaps").setup(M.config)
end

return M
