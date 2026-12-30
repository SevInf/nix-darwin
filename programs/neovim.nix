{ pkgs, inputs, ... }:

{
  programs.neovim = {
    enable = true;
    withRuby = false;
    withPython3 = true;

    initLua = /* lua */ ''
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
      vim.g.mapleader = ','
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.tabstop = 4
      vim.opt.shiftwidth = 4
      vim.opt.shiftround = true
      vim.opt.expandtab = true
      vim.opt.smartindent = true
      vim.opt.clipboard = 'unnamed'
      vim.opt.termguicolors = true
      vim.opt.exrc = true
      local vimrc_group = vim.api.nvim_create_augroup('vimrc', { clear = true })

      function enable_spellcheck(file_type)
        vim.api.nvim_create_autocmd({ 'FileType' }, {
          pattern = file_type,
          group = vimrc_group,
          callback = function ()
            vim.opt_local.spell = true
            vim.opt_local.spelllang = {'en_US'}
          end
        })
      end

      enable_spellcheck('gitcommit')
      enable_spellcheck('markdown')

      vim.diagnostic.config({
        virtual_text = true,
        signs = true,
        underline = true,
        severity_sort = true,
      })

      vim.lsp.inlay_hint.enable(true)
    '';
    plugins = with pkgs.vimPlugins; [
      nvim-web-devicons
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.code-explain-nvim
      {
        plugin = nvim-treesitter.withAllGrammars;
        config = /* lua */ ''
          vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
            pattern = "*",
            callback = function(event)
              pcall(vim.treesitter.start, event.buf)
            end,
          })
        '';
      }
      {
        plugin = nvim-autopairs;
        config = /* lua */ "require('nvim-autopairs').setup {}";
      }
      {
        plugin = indent-blankline-nvim;
        config = /* lua */ "require('ibl').setup()";
      }
      {
        plugin = lualine-nvim;
        config = /* lua */ "require('lualine').setup()";
      }
      {
        plugin = onedarkpro-nvim;
        type = "viml";
        config = "colorscheme onedark";
      }
      {
        plugin = blink-cmp;
        config = /* lua */ ''
          require("blink.cmp").setup({
            keymap = { preset = "enter" },
            signature = {
              enabled = true,
              window = { border = "rounded" },
              trigger = {
                 show_on_accept = true,
               },
            },
            completion = {
              documentation = {
                auto_show = true,
                auto_show_delay_ms = 300,
                window = { border = "rounded" },
              },
            },
            sources = {
              default = { "lsp", "path", "snippets", "buffer" },
            },
          })
        '';
      }
      {
        plugin = nvim-lspconfig;
        config = /* lua */ ''
          vim.lsp.enable({ "tsc", "cssls", "rust_analyzer" })
        '';
      }
      {
        plugin = conform-nvim;
        config = /* lua */ ''
           require("conform").setup({
             formatters_by_ft = {
               rust = { "rustfmt" },
               nix = { "nixfmt" },
             },
             format_on_save = {
               timeout_ms = 500,
               lsp_format = "fallback",
             },
          })
        '';
      }
      {
        plugin = nvim-tree-lua;
        config = /* lua */ "require('nvim-tree').setup()";
      }
      {
        plugin = bufferline-nvim;
        config = /* lua */ "require('bufferline').setup{}";
      }
      {
        plugin = render-markdown-nvim;
        config = /* lua */ ''
          require('render-markdown').setup({
              enabled = true,
          })
        '';
      }
      {
        plugin = telescope-nvim;
        config = /* lua */ ''
          require('telescope').setup({})
          local builtin = require("telescope.builtin")
          vim.keymap.set("n", "<leader>ff", builtin.find_files)
          vim.keymap.set("n", "<leader>fg", builtin.live_grep)
          vim.keymap.set("n", "<leader>fs", builtin.lsp_dynamic_workspace_symbols)
        '';
      }
      {
        plugin = trouble-nvim;
        config = /* lua */ ''
          require('trouble').setup({
            modes = {
                diagnostics = {
                    auto_open = true,
                    auto_close = true,
                }
            }
          });
        '';
      }
    ];
    extraPackages = with pkgs; [
      nixfmt
      typescript
      rust-analyzer
      vscode-css-languageserver
    ];
  };
}
