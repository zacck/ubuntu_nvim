-- Tell LSP servers what nvim-cmp supports
local capabilities = require('cmp_nvim_lsp').default_capabilities()

-- Attach LSP functions so we can navigate code quicker
local on_attach = function(client, bufnr)
	local builtin = require('telescope.builtin')

	-- grr instead of gr, so Nvim's built-in grn/gra/gri keys still work
	vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = bufnr, desc = "Go to references" })
	vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code Action" })
	vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = bufnr, desc = "Hover Documentation" })

	-- Going to sources (Ctrl-O jumps back, Ctrl-I forward)
	vim.keymap.set('n', 'gd', vim.lsp.buf.definition,     { buffer = bufnr, desc = "Go to definition" })
	vim.keymap.set('n', 'gD', vim.lsp.buf.declaration,    { buffer = bufnr, desc = "Go to declaration" })
	vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, { buffer = bufnr, desc = "Go to implementation" })
	vim.keymap.set('n', '<leader>ds', builtin.lsp_document_symbols,          { buffer = bufnr, desc = "Symbols in file" })
	vim.keymap.set('n', '<leader>ws', builtin.lsp_dynamic_workspace_symbols, { buffer = bufnr, desc = "Symbols in project" })

	  if client.name == "verible" then
	    vim.api.nvim_create_autocmd("BufWritePre", {
	      buffer = bufnr,
	      callback = function()
		vim.lsp.buf.format({ bufnr = bufnr })
	      end,
	    })
	  end
end 



-- Find the app folder: the nearest parent whose build/ has compile_commands.json
local function find_build_root(fname)
	for dir in vim.fs.parents(fname) do
		if vim.uv.fs_stat(dir .. "/build/compile_commands.json") then
			return dir
		end
	end
end

vim.lsp.config('clangd', {
	capabilities = capabilities,
	filetypes = {"c", "cpp", "objc", "objcpp"},
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local app = find_build_root(fname)
		if app then return on_dir(app) end
		local running = vim.lsp.get_clients({ name = "clangd" })[1]
		if running then return on_dir(running.root_dir) end
		on_dir(vim.fs.root(bufnr, {"compile_commands.json", ".git"}))
	end,
	before_init = function(params, config)
		local db = config.root_dir and (config.root_dir .. "/build")
		if db and vim.uv.fs_stat(db .. "/compile_commands.json") then
			params.initializationOptions = params.initializationOptions or {}
			params.initializationOptions.compilationDatabasePath = db
		end
	end,
	cmd = {
		"clangd", "--background-index", "--clang-tidy",
		"--query-driver=" .. vim.fn.expand("~") .. "/zephyr-sdk-*/*/bin/*-gcc",
	},
	init_options = {
		fallbackFlags = {"-std=c11"},
	},
	on_attach = on_attach,
})
vim.lsp.enable('clangd')

-- Verilog/SystemVerilog LSP (Verible)
vim.lsp.config('verible', {
  capabilities = capabilities,
  cmd = { "verible-verilog-ls" },  -- Make sure this is in your PATH
  filetypes = { "verilog", "systemverilog" },
  root_dir = function(bufnr, on_dir)
	  on_dir(vim.fs.root(bufnr,{".git", ".vscode", ".svn"})) 
  end,
  on_attach = on_attach,
})
vim.lsp.enable('verible')

-- Configure nvim-cmp for LSP-only completion 
local cmp = require('cmp')
cmp.setup({
  mapping = {
    ['<C-n>'] = cmp.mapping.select_next_item(), -- Next completion item
    ['<C-h>'] = cmp.mapping.select_prev_item(), -- Previous completion item
    ['<C-y>'] = cmp.mapping.confirm({ select = true }), -- Confirm selection
    ['<C-Space>'] = cmp.mapping.complete(), -- Trigger completion
  },
  sources = {
    { name = 'nvim_lsp' }, -- Only LSP completions from clangd
  }
})

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { noremap = true, silent = true})
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { noremap = true, silent = true })

