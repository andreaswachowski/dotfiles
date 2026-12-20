return {
  'MeanderingProgrammer/render-markdown.nvim',
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  opts = {
    heading = {
      enabled = false,
      width = 'block',
    },
    pipe_table = {
      enabled = false,
    },
  },
}
