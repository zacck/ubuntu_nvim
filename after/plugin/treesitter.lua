require('nvim-treesitter').setup({
    install_dir = vim.fn.stdpath('data') .. '/site',
})

-- Install the parsers you use
require('nvim-treesitter').install({
    'c',
    'lua',
    'vim',
    'vimdoc',
    'query',
    'markdown',
    'markdown_inline',
    'cmake',
    'asm',
    'latex',
    'systemverilog',
    'devicetree',
    'kconfig',
})

vim.treesitter.language.register('systemverilog', {
    'verilog',
    'systemverilog',
})

-- Enable Tree-sitter highlighting
vim.api.nvim_create_autocmd('FileType', {
    pattern = {
        'c',
        'lua',
        'vim',
        'vimdoc',
        'query',
        'markdown',
        'cmake',
        'asm',
        'verilog',
	'systemverilog',
        'tex',
        'dts',
        'kconfig',
    },
    callback = function(args)
        pcall(vim.treesitter.start, args.buf)
    end,
})
