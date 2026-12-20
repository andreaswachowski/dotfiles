-- Enable the following language servers
-- Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--
-- Add any additional override configuration in a file lsp/settings/<lspserver_name>.lua.
-- This would take the form of
--
--   return {
--      settings = {
--        ...
--      },
--      ... -- on_attach, capabilities, filetypes, ...
--   }
--  the `settings` field of the server config. You must look up that documentation yourself.
--  If you want to override the default filetypes that your language server will attach to you can
--  define the property 'filetypes' to the map in question.
--
--  It is merged over nvim-lspconfig's defaults, see `:help lsp-config`.

local servers = {
  'ansiblels',
  'bashls',
  -- To get clang-tidy diagnostics, add the following to your project root:
  -- https://github.com/cpp-best-practices/gui_starter_template/blob/main/.clang-tidy
  -- (cf.
  -- https://github.com/williamboman/nvim-lsp-installer/discussions/392#discussioncomment-2347401)
  'clangd',
  -- gopls = {},
  'html',
  'jsonls',
  'lua_ls',
  'ruby_lsp',
  'pyright',
  -- rust_analyzer = {},
  'ts_ls',
  'yamlls',
}

-- Setup neovim lua configuration
require('neodev').setup({
  library = { plugins = { 'nvim-dap-ui' }, types = true },
})

-- Customize the servers. Must happen before mason-lspconfig enables them.
for _, server in ipairs(servers) do
  local ok, opts = pcall(require, 'lsp.settings.' .. server)
  if ok then vim.lsp.config(server, opts) end
end

-- Ensure the servers above are installed. mason-lspconfig automatically
-- enables (vim.lsp.enable()) all servers installed via Mason.
require('mason-lspconfig').setup({
  ensure_installed = servers,
})
