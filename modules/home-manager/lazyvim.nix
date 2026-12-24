{ inputs, pkgs, ... }: {
  imports = [ inputs.lazyvim.homeManagerModules.default ];

  programs.lazyvim = {
    enable = true;
    ignoreBuildNotifications = true;

    extras = {
      dap.core.enable = true;
      lang = {
        nix.enable = true;
        python = {
          enable = true;
          installDependencies = true;
          installRuntimeDependencies = true;
        };
        rust = {
          enable = true;
          installDependencies = true;
          installRuntimeDependencies = true;
        };
        typescript = {
          enable = true;
          installDependencies = true;
          installRuntimeDependencies = true;
        };
        gleam.enable = true;
      };
    };
    extraPackages = with pkgs; [
      fd
      fzf
      gcc
      nixd
      ripgrep
      pkg-config
      openssl
      lldb
    ];
    treesitterParsers = with pkgs.vimPlugins.nvim-treesitter-parsers; [
      caddy
      vrl
    ];
    config = {
      options = /* lua */ ''
        vim.opt.relativenumber = false

        -- Fix terminal errors when in a nix develop shell
        vim.opt.shell = "zsh"
        vim.opt.shellcmdflag = "-l -i -c"

        vim.g.clipboard = 'osc52'
        vim.opt.clipboard = 'unnamedplus'
      '';

      keymaps = /* lua */ ''
        vim.keymap.set('n', '<leader>th', ':split | terminal<CR>', { desc = 'Terminal split horizontal' })
        vim.keymap.set('n', '<leader>tv', ':vsplit | terminal<CR>', { desc = 'Terminal split vertical' })
      '';

      autocmds = /* lua */ ''
        -- Automatically enter insert mode when opening a new terminal
          local term_group = vim.api.nvim_create_augroup("TerminalSettings", { clear = true })

          vim.api.nvim_create_autocmd("TermOpen", {
            group = term_group,
            pattern = "*",
            command = "startinsert",
          })
      '';
    };
    plugins = {
      colorscheme = /* lua */ ''
        return {
          { "ellisonleao/gruvbox.nvim" },
          {
            "LazyVim/LazyVim",
            opts = {
              colorscheme = "gruvbox",
            },
          }
        }
      '';
      snacks = /* lua */ ''
        return {
          {
            "folke/snacks.nvim",
            opts = {
              picker = {
                sources = {
                  files = {
                    ignored = true,
                    hidden = true,
                  },
                  explorer = {
                    ignored = true,
                  },
                },
              },
            },
          },
        }
      '';
    };
  };
}
