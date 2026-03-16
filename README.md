# opencode.nvim

将 Neovim 中的代码上下文（函数、文件、选区、诊断、Git Diff）通过 **tmux** 发送到同一窗口内运行的 **OpenCode** pane。

## 前置条件

- Neovim ≥ 0.9
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)（用于函数检测）
- 在 tmux 中运行 Neovim，且同一窗口内有 OpenCode pane

## 安装

### lazy.nvim

```lua
{
  "NexusXian/opencode.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {},   -- 使用默认配置，或传入自定义选项
}
```

### packer.nvim

```lua
use {
  "NexusXian/opencode.nvim",
  requires = { "nvim-treesitter/nvim-treesitter" },
  config = function()
    require("opencode").setup()
  end,
}
```

## 配置

```lua
require("opencode").setup({
  -- tmux pane 中匹配的进程名（grep -i，大小写不敏感）
  process_name = "OpenCode",

  keymaps = {
    ask_function  = "<leader>aq",  -- 询问当前函数（带输入框）
    ask_file      = "<leader>aa",  -- 询问整个文件（带输入框）
    ask_selection = "<leader>as",  -- 询问选区（Visual 模式，带输入框）
    explain       = "<leader>ae",  -- 快速解释函数（无需输入）
    fix_diag      = "<leader>ad",  -- 修复诊断错误
    review_diff   = "<leader>ag",  -- 审查 Git Diff
  },
})
```

### 禁用某个快捷键

将对应键设为 `false`：

```lua
require("opencode").setup({
  keymaps = {
    review_diff = false,
  },
})
```

## 默认快捷键

| 模式   | 快捷键        | 功能                          |
|--------|---------------|-------------------------------|
| Normal | `<leader>aq`  | 询问当前函数（弹出输入框）    |
| Normal | `<leader>aa`  | 询问整个文件（弹出输入框）    |
| Visual | `<leader>as`  | 询问当前选区（弹出输入框）    |
| Normal | `<leader>ae`  | 快速解释当前函数              |
| Normal | `<leader>ad`  | 发送所有诊断错误并请求修复    |
| Normal | `<leader>ag`  | 发送 `git diff` 并请求 review |

## 工作原理

1. 在当前 tmux 窗口中通过 `pane_current_command` 查找匹配 `process_name` 的 pane
2. 将构造好的文本写入临时文件
3. 用 `tmux load-buffer` + `tmux paste-buffer` 粘贴到目标 pane
4. 发送 `Enter` 触发 OpenCode

## 直接调用 API

```lua
local actions = require("opencode.actions")
local pn = require("opencode").config.process_name

-- 发送任意文本
require("opencode.sender").send("你好 OpenCode！", pn)

-- 单独调用某个动作
actions.review_diff(pn)
```

## License

MIT

---

# English

Send code context from Neovim (functions, files, selections, diagnostics, Git Diff) to **OpenCode** running in the same window via **tmux**.

## Prerequisites

- Neovim ≥ 0.9
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (for function detection)
- Neovim running in tmux, with OpenCode pane in the same window

## Installation

### lazy.nvim

```lua
{
  "NexusXian/opencode.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {},   -- use default config or pass custom options
}
```

### packer.nvim

```lua
use {
  "NexusXian/opencode.nvim",
  requires = { "nvim-treesitter/nvim-treesitter" },
  config = function()
    require("opencode").setup()
  end,
}
```

## Configuration

```lua
require("opencode").setup({
  -- process name to match in tmux pane (grep -i, case-insensitive)
  process_name = "OpenCode",

  keymaps = {
    ask_function  = "<leader>aq",  -- ask about current function (with input)
    ask_file      = "<leader>aa",  -- ask about entire file (with input)
    ask_selection = "<leader>as",  -- ask about selection (Visual mode, with input)
    explain       = "<leader>ae",  -- quick explain function (no input needed)
    fix_diag      = "<leader>ad",  -- fix diagnostic errors
    review_diff   = "<leader>ag",  -- review Git Diff
  },
})
```

### Disable a specific keymap

Set the key to `false`:

```lua
require("opencode").setup({
  keymaps = {
    review_diff = false,
  },
})
```

## Default Keymaps

| Mode   | Keybinding    | Action                                    |
|--------|---------------|-------------------------------------------|
| Normal | `<leader>aq`  | Ask about current function (with input)  |
| Normal | `<leader>aa`  | Ask about entire file (with input)       |
| Visual | `<leader>as`  | Ask about selection (with input)          |
| Normal | `<leader>ae`  | Quick explain current function            |
| Normal | `<leader>ad`  | Send all diagnostic errors and ask to fix |
| Normal | `<leader>ag`  | Send `git diff` and request review        |

## How it works

1. Find the pane matching `process_name` in the current tmux window via `pane_current_command`
2. Write the constructed text to a temporary file
3. Paste to the target pane using `tmux load-buffer` + `tmux paste-buffer`
4. Send `Enter` to trigger OpenCode

## Direct API calls

```lua
local actions = require("opencode.actions")
local pn = require("opencode").config.process_name

-- Send arbitrary text
require("opencode.sender").send("Hello OpenCode!", pn)

-- Call individual actions
actions.review_diff(pn)
```
