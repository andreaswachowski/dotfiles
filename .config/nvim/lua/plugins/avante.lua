local ok, providerconfig = pcall(require, 'avanteconfig/providerconfig')

local is_enabled

if ok then
  is_enabled = true
else
  P('Avante provider config not found, disabling Avante')
  is_enabled = false
end

return {
  'avante-corp/avante.nvim',
  enabled = is_enabled,
  build = vim.fn.has('win32') ~= 0
      and 'powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false'
    or 'make',
  event = 'VeryLazy',
  version = false, -- Never set this value to "*"! Never!
  ---@module 'avante'
  ---@type avante.Config
  opts = {
    instructions_file = 'avante.md',
    provider = providerconfig.provider,
    providers = providerconfig.providers,
    selector = {
      provider = 'telescope',
    },
    behaviour = {
      auto_suggestions = false, -- Experimental stage
      auto_set_highlight_group = true,
      auto_set_keymaps = true,
      auto_apply_diff_after_generation = false,
      support_paste_from_clipboard = false,
      minimize_diff = true, -- Whether to remove unchanged lines when applying a code block
      enable_token_counting = true, -- Whether to enable token counting. Default to true.
      show_token_usage = true, -- Show per-turn token usage summaries
      auto_approve_tool_permissions = false, -- Prompt before the agent runs any tool
    },
    windows = {
      width = 40,
    },
  },
  dependencies = {
    'MunifTanjim/nui.nvim',
    { 'ColinKennedy/mega.cmdparse', dependencies = { 'ColinKennedy/mega.logging' } },
    --- The below dependencies are optional,
    'nvim-telescope/telescope.nvim', -- for selector provider telescope
    'hrsh7th/nvim-cmp', -- autocompletion for avante commands and mentions
    'nvim-tree/nvim-web-devicons', -- or nvim-mini/mini.icons
    {
      -- support for image pasting
      'HakonHarnes/img-clip.nvim',
      event = 'VeryLazy',
      opts = {
        -- recommended settings
        default = {
          embed_image_as_base64 = false,
          prompt_for_file_name = false,
          drag_and_drop = {
            insert_mode = true,
          },
          -- required for Windows users
          use_absolute_path = true,
        },
      },
    },
    {
      -- Make sure to set this up properly if you have lazy=true
      'MeanderingProgrammer/render-markdown.nvim',
      opts = {
        file_types = {
          'markdown',
          'markdown.Avante', -- until https://github.com/MeanderingProgrammer/render-markdown.nvim/issues/715 is fixed
        },
      },
      ft = { 'markdown', 'Avante' },
    },
  },
}
