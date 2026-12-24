-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- Disable spell check
vim.g.spell = false

-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Set term GUI colors
vim.opt.termguicolors = true

-- Have I-beam (vertical line) in insert/terminal mode, block otherwise
vim.opt.guicursor = 'n-v-c:block,i-t:ver25'

-- Make line numbers default
vim.opt.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
-- vim.opt.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

-- Enable relative numbers
vim.opt.relativenumber = true

-- Enable autoindent
vim.opt.autoindent = true

-- Smart indentation
vim.opt.smartindent = true

-- Enable break indent
vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 999

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', function()
  local source_win = vim.api.nvim_get_current_win()
  local source_buf = vim.api.nvim_get_current_buf()
  local source_lnum = vim.api.nvim_win_get_cursor(source_win)[1]
  local diagnostics_on_line = vim.diagnostic.get(source_buf, { lnum = source_lnum - 1 })

  vim.diagnostic.setloclist { winnr = source_win, open = true }

  if vim.tbl_isempty(diagnostics_on_line) then
    return
  end

  vim.schedule(function()
    if not vim.api.nvim_win_is_valid(source_win) then
      return
    end

    local target_idx
    local loclist = vim.fn.getloclist(source_win)
    for idx, item in ipairs(loclist) do
      if item.bufnr == source_buf and item.lnum == source_lnum then
        target_idx = idx
        break
      end
    end

    if not target_idx then
      return
    end

    vim.fn.setloclist(source_win, {}, 'a', { idx = target_idx })

    local loclist_win = vim.fn.getloclist(source_win, { winid = 0 }).winid
    if loclist_win ~= 0 and vim.api.nvim_win_is_valid(loclist_win) then
      vim.api.nvim_set_current_win(loclist_win)
      vim.api.nvim_win_set_cursor(loclist_win, { target_idx, 0 })
    end
  end)
end, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Keybinds to make split navigation easier.
--  See `:help wincmd` for a list of all window commands
vim.keymap.set({ 'n', 'x' }, '<C-left>', '<C-w><left>', { desc = 'Move focus to the left window' })
vim.keymap.set({ 'n', 'x' }, '<C-right>', '<C-w><right>', { desc = 'Move focus to the right window' })
vim.keymap.set({ 'n', 'x' }, '<C-down>', '<C-w><down>', { desc = 'Move focus to the lower window' })
vim.keymap.set({ 'n', 'x' }, '<C-up>', '<C-w><up>', { desc = 'Move focus to the upper window' })

-- Same navigation straight from terminal mode, no need to <Esc> first
vim.keymap.set('t', '<C-left>', '<C-\\><C-n><C-w><left>', { desc = 'Move focus to the left window' })
vim.keymap.set('t', '<C-right>', '<C-\\><C-n><C-w><right>', { desc = 'Move focus to the right window' })
vim.keymap.set('t', '<C-down>', '<C-\\><C-n><C-w><down>', { desc = 'Move focus to the lower window' })
vim.keymap.set('t', '<C-up>', '<C-\\><C-n><C-w><up>', { desc = 'Move focus to the upper window' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  { import = 'plugins' },

  -- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
  -- Or use telescope!
  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, {
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
