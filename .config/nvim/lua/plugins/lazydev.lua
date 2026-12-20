-- Configures lua_ls for editing the Neovim config and plugins (successor of neodev.nvim)
return {
  'folke/lazydev.nvim',
  ft = 'lua',
  opts = {
    library = {
      { path = '${3rd}/luv/library', words = { 'vim%.uv', 'vim%.loop' } },
      { path = '${3rd}/busted/library', words = { 'describe' } },
      'nvim-dap-ui',
    },
  },
}
