local dap = require('dap')
local dapui = require('dapui')

require('dapui').setup()
require('nvim-dap-virtual-text').setup()
require('telescope').load_extension('dap')
require('dap-ruby').setup()

dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end
dap.listeners.after.event_terminated['dapui_config'] = function() dapui.close() end
dap.listeners.after.event_exited['dapui_config'] = function() dapui.close() end

-- https://codeberg.org/mfussenegger/nvim-dap/wiki/Debug-Adapter-installation
-- LLVM 18 renamed lldb-vscode to lldb-dap
local lldb_dap = vim.fn.exepath('lldb-dap')
dap.adapters.lldb = {
  type = 'executable',
  command = lldb_dap ~= '' and lldb_dap or '/opt/homebrew/bin/lldb-vscode',
  name = 'lldb',
}
dap.configurations.cpp = {
  {
    -- https://github.com/llvm/llvm-project/tree/main/lldb/tools/lldb-dap#configurations
    name = 'Launch',
    type = 'lldb',
    request = 'launch',
    program = function()
      -- https://github.com/mfussenegger/nvim-dap/wiki/Cookbook#using-telescope-for-selecting-an-executable-to-debug
      local pickers = require('telescope.pickers')
      local finders = require('telescope.finders')
      local conf = require('telescope.config').values
      local actions = require('telescope.actions')
      local action_state = require('telescope.actions.state')

      return coroutine.create(function(coro)
        local opts = {}
        pickers
          .new(opts, {
            prompt_title = 'Path to executable',
            finder = finders.new_oneshot_job(
              { 'fd', '--hidden', '--no-ignore', '--type', 'x' },
              {}
            ),
            sorter = conf.generic_sorter(opts),
            attach_mappings = function(buffer_number)
              actions.select_default:replace(function()
                actions.close(buffer_number)
                coroutine.resume(coro, action_state.get_selected_entry()[1])
              end)
              return true
            end,
          })
          :find()
      end)
    end,
    cwd = '${workspaceFolder}',
    stopOnEntry = false,
    args = {},

    -- 💀
    -- if you change `runInTerminal` to true, you might need to change the yama/ptrace_scope setting:
    --
    --    echo 0 | sudo tee /proc/sys/kernel/yama/ptrace_scope
    --
    -- Otherwise you might get the following error:
    --
    --    Error on launch: Failed to attach to the target process
    --
    -- But you should be aware of the implications:
    -- https://www.kernel.org/doc/html/latest/admin-guide/LSM/Yama.html

    -- run in terminal to accept standard input
    runInTerminal = true,
  },
}

dap.configurations.c = dap.configurations.cpp
dap.configurations.rust = dap.configurations.cpp
