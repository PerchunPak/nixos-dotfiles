-- WAYLAND_DISPLAY is unset over SSH, where only OSC 52 works
if require 'nix-info'(false, 'settings', 'wl-copy') and vim.env.WAYLAND_DISPLAY then
  vim.g.clipboard = 'wl-copy'
  return
end

-- https://mixtureofinsights.com/blog/nvim-yank-osc52/

-- Shim to read back Neovim's own register
function my_paste(reg)
  return function(lines)
    local content = vim.fn.getreg('"')
    return vim.split(content, "\n")
  end
end

vim.g.clipboard = {
  name = 'OSC 52',
  copy = {
    ['+'] = require('vim.ui.clipboard.osc52').copy '+',
    ['*'] = require('vim.ui.clipboard.osc52').copy '*',
  },
  paste = {
    ['+'] = my_paste '+',
    ['*'] = my_paste '*',
  },
}
