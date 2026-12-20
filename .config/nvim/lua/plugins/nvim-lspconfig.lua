return {
  -- LSP Configuration & Plugins
  'neovim/nvim-lspconfig',
  dependencies = {
    -- Automatically install LSPs to stdpath for neovim
    { 'mason-org/mason.nvim', opts = {} }, -- NOTE: Must be loaded before dependants
    { 'b0o/schemastore.nvim' },
    'mason-org/mason-lspconfig.nvim', -- set up in lua/lsp/mason.lua !

    -- `neodev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    { 'folke/neodev.nvim', opts = {} },
  },
}
