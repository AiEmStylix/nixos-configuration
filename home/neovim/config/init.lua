do
  if vim.loader then
    vim.loader.enable()
  end

  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  vim.g.have_nerd_font = true

  vim.opt.number = true
  vim.opt.relativenumber = true
  vim.opt.expandtab = true
  vim.opt.tabstop = 2
  vim.opt.shiftwidth = 2
  vim.opt.softtabstop = 2
  vim.opt.smartindent = true

  -- Mouse mode
  vim.opt.mouse = 'a'
  vim.opt.breakindent = true

  -- How splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Enable undo changes even after closing/reopening the file
  vim.opt.undofile = true
  vim.opt.inccommand = 'split'

  vim.opt.signcolumn = 'yes'
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }


  vim.opt.list = true
  vim.opt.autocomplete = true
end


vim.lsp.enable("lua_ls")
vim.lsp.enable("clangd")
vim.lsp.enable("nil_ls")
vim.lsp.enable("gopls")

require('lualine').setup()

require('render-markdown').enable()
require("my-telescope")

require('nvim-autopairs').setup({
  check_ts = true,
  disable_filetype = { 'TelescopePrompt' },
})

require("oil").setup()
vim.keymap.set("n", "-", "<CMD>Oil<CR>", {
    desc = "Open parent directory",
})

vim.keymap.set('n', '<leader>f', function()
  vim.lsp.buf.format()
end, { desc = 'Format code' })


vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

    -- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})

vim.opt.complete:append('o')
vim.opt.completeopt = { 'menuone', 'noselect' }

vim.keymap.set('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return '<C-n>'
  end
  return '<Tab>'
end, { expr = true, silent = true })

vim.keymap.set("n", "<leader>b", function()
    local file = vim.fn.expand("%")
    local output = vim.fn.expand("%:r")

    vim.cmd("write")

    vim.cmd("!" .. "gcc -Wall -Wextra -g "
        .. vim.fn.shellescape(file)
        .. " -o "
        .. vim.fn.shellescape(output))
end, {
    desc = "Compile current C file",
})

vim.o.pumheight = 5
vim.o.pumborder = 'rounded'
