-- [[ Configure nvim-cmp ]]
-- See `:help cmp`
local cmp = require('cmp')

-- Disable distracting ins-completion-menu messages
vim.opt.shortmess:append('c')

local ok, lspkind = pcall(require, 'lspkind')
if not ok then return end

---@diagnostic disable-next-line: missing-fields
cmp.setup({
  snippet = {
    expand = function(args) require('luasnip').lsp_expand(args.body) end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-n>'] = cmp.mapping.select_next_item(),
    ['<C-p>'] = cmp.mapping.select_prev_item(),
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
    ['<C-Space>'] = cmp.mapping.complete({}),
    ['<CR>'] = cmp.mapping.confirm({
      behavior = cmp.ConfirmBehavior.Replace,
      -- I want to explicitly select the suggestion,
      -- even if there's only one
      select = false,
    }),
  }),
  -- The order of sources matter (by default). That gives them priority
  -- You can configure:
  --   keyword_length
  --   priority
  --   max_item_count
  --   ...?
  sources = {
    -- group 0: skip the LuaLS completions when lazydev has some (require paths)
    { name = 'lazydev', group_index = 0 },
    { name = 'nvim_lua', group_index = 1 },
    { name = 'nvim_lsp', group_index = 1 },
    { name = 'path', group_index = 1 },
    { name = 'luasnip', group_index = 1 },
    { name = 'orgmode', group_index = 1 },
    { name = 'buffer', group_index = 1, keyword_length = 5 },
  },
  ---@diagnostic disable-next-line: missing-fields
  formatting = {
    fields = { 'abbr', 'icon', 'kind', 'menu' },
    format = lspkind.cmp_format({
      menu = {
        buffer = '[buf]',
        nvim_lsp = '[LSP]',
        nvim_lua = '[api]',
        path = '[path]',
        luasnip = '[snip]',
        orgmode = '[Org]',
        ['vim-dadbod-completion'] = '[DB]',
      },
    }),
  },
})

cmp.setup.filetype({ 'sql', 'mysql', 'psql' }, {
  sources = {
    { name = 'vim-dadbod-completion' },
    { name = 'buffer' },
  },
})
