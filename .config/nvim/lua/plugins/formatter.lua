return {
  'mhartington/formatter.nvim',
  config = function()
    local formatter = require('formatter')
    local util = require('formatter.util')
    formatter.setup({
      filetype = {
        -- Install cmake-format to the project with
        --
        --     python3 -m venv venv
        --     source venv/bin/activate
        --     python3 -m pip install cmakelang
        --
        -- Later, activate the venv before starting the editing session.
        cmake = require('formatter.filetypes.cmake').cmakeformat,
        cpp = require('formatter.filetypes.cpp').clangformat,
        javascript = require('formatter.filetypes.javascript').prettierd,
        javascriptreact = require('formatter.filetypes.javascript').prettierd,
        json = require('formatter.filetypes.json').prettierd,
        lua = {
          function()
            local file = vim.api.nvim_buf_get_name(0)
            local content = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n')
            if content:find('-- noformat') then return nil end
            return {
              exe = 'stylua',
              -- Find the stylua config relative to the file, not just in the cwd
              args = {
                '--search-parent-directories',
                '--stdin-filepath',
                util.escape_path(util.get_current_buffer_file_path()),
                '--',
                '-',
              },
              stdin = true,
            }
          end,
        },
        sh = {
          function()
            local shiftwidth = vim.opt.shiftwidth:get()
            local expandtab = vim.opt.expandtab:get()

            if not expandtab then
              shiftwidth = 0
            end

            return {
              exe = 'shfmt',
              stdin = true,
              -- According to shfmt's man page, similar to
              -- https://google.github.io/styleguide/shellguide.html
              args = {
                '--indent',
                shiftwidth,
                '--case-indent',
                '--binary-next-line',
              },
            }
          end,
        },
        tex = {
          function()
            return {
              exe = "latexindent",
              args = {"-", "-l"},
              stdin = true
            }
          end
        },
        typescript = require('formatter.filetypes.typescript').prettierd,
        typescriptreact = require('formatter.filetypes.typescript').prettierd,
        vue = require('formatter.filetypes.vue').prettierd,
        yaml = require('formatter.filetypes.yaml').prettierd,
        ['*'] = {
          function()
            -- base64 encoded mail might need an empty line at EOF
            if vim.bo.filetype == 'mail' then return nil end
            return require('formatter.filetypes.any').remove_trailing_whitespace()
          end,
        },
      },
    })
    vim.keymap.set('n', '<leader>f', '<cmd>Format<cr>', { noremap = true, silent = true })
    vim.cmd([[augroup FormatAutogroup
    autocmd!
    autocmd BufWritePost * FormatWrite
    augroup END]])
  end,
}
