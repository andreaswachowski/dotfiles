-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#lua_ls
-- The workspace library (Neovim runtime, plugins) is managed by lazydev.nvim,
-- see lua/plugins/lazydev.lua
return {
  settings = {
    Lua = {
      runtime = {
        -- Tell the language server which version of Lua you're using
        -- (most likely LuaJIT in the case of Neovim)
        version = 'LuaJIT',
      },
      diagnostics = {
        -- Get the language server to recognize the `vim` and other globals
        globals = {
          'describe',
          'it',
          'vim',
        },
      },
      workspace = {
        checkThirdParty = false,
      },
    },
  },
}
