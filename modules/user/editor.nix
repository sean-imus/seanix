{ config, inputs, ... }:
let
  inherit (config.flake.lib) hideDesktopEntries;
in
{
  flake-file.inputs.nixvim = {
    url = "github:nix-community/nixvim";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.common =
    {
      lib,
      config,
      osConfig,
      pkgs,
      ...
    }:
    let
      flake = ''(builtins.getFlake "${osConfig.programs.nh.flake}").nixosConfigurations.${osConfig.networking.hostName}'';
      mkKey = key: action: desc: {
        inherit key action;
        options = { inherit desc; };
      };
    in
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      home = {
        shellAliases = {
          n = "nvim";
          p = "python3";
        };
        sessionVariables.EDITOR = "nvim";
        packages = with pkgs; [
          nixfmt
          python3
        ];
      };

      programs.nixvim = {
        enable = true;
        nixpkgs.useGlobalPackages = true;
        enableMan = false;
        enablePrintInit = false;
        withRuby = false;
        globals.mapleader = " ";

        opts = {
          number = true;
          relativenumber = true;
          expandtab = true;
          ignorecase = true;
          smartcase = true;
          scrolloff = 5;
          undofile = true;
          tabstop = 2;
          shiftwidth = 2;
          clipboard = "unnamedplus";
          updatetime = 250;
        };

        autoCmd = [
          {
            event = [
              "FocusGained"
              "BufEnter"
              "CursorHold"
            ];
            pattern = "*";
            command = "checktime";
          }
        ];

        performance.byteCompileLua.enable = true;

        plugins = {
          web-devicons.enable = true;
          gitsigns.enable = true;
          lazygit.enable = true;
          nvim-autopairs.enable = true;
          treesitter = {
            enable = true;
            highlight.enable = true;
            grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
              nix
              bash
              python
              json
              yaml
              toml
              lua
              vim
              vimdoc
              markdown
              markdown_inline
            ];
          };
          lualine.enable = true;

          lsp = {
            enable = true;
            inlayHints = true;
            servers = {
              nixd = {
                enable = true;
                settings = {
                  nixpkgs.expr = "import ${inputs.nixpkgs} { }";
                  formatting.command = [ "nixfmt" ];
                  options = {
                    nixos.expr = "${flake}.options";
                    home-manager.expr = "${flake}.options.home-manager.users.type.getSubOptions []";
                  };
                };
              };
              pyright.enable = true;
              ruff.enable = true;
            };
          };

          blink-cmp = {
            enable = true;
            settings.keymap.preset = "super-tab";
          };

          which-key.enable = true;

          telescope = {
            enable = true;
            keymaps = {
              "<leader>ff" = "find_files";
              "<leader>fd" = "diagnostics";
            };
          };

          conform-nvim = {
            enable = true;
            autoInstall.enable = true;
            settings = {
              formatters_by_ft = {
                nix = [ "nixfmt" ];
                python = [ "ruff_format" ];
              };
              format_on_save = {
                timeout_ms = 500;
                lsp_format = "fallback";
              };
            };
          };

          neo-tree = {
            enable = true;
            settings = {
              close_if_last_window = true;
              filesystem = {
                follow_current_file.enabled = true;
                use_libuv_file_watcher = true;
              };
              window.mappings = {
                S = "open_vsplit";
                s = false;
              };
            };
          };
        };

        colorschemes.everforest.enable = true;

        keymaps = [
          (mkKey "<leader>e" "<cmd>Neotree toggle<CR>" "Toggle file explorer")
          (mkKey "<leader>lg" "<cmd>LazyGit<CR>" "Open lazygit")
          (mkKey "<leader>h" "<cmd>nohlsearch<CR>" "Clear search highlights")
          (mkKey "<leader>q" "<cmd>q<CR>" "Close window")
          (mkKey "<leader>w" "<cmd>w<CR>" "Save file")
          (mkKey "gK" "<cmd>lua vim.lsp.buf.signature_help()<CR>" "Show function signature")
          (mkKey "<leader>d" "<cmd>lua vim.diagnostic.open_float()<CR>"
            "Show diagnostic details under cursor"
          )
        ];
      };

      xdg = {
        dataFile = hideDesktopEntries pkgs config.programs.nixvim.build.packageUnchecked [ "nvim" ];

        desktopEntries.nvim-foot = {
          name = "Neovim";
          exec = "foot nvim %F";
          noDisplay = true;
        };

        mimeApps = {
          enable = true;
          defaultApplications = lib.genAttrs [
            "application/json"
            "application/toml"
            "application/x-shellscript"
            "application/x-yaml"
            "application/yaml"
            "text/markdown"
            "text/plain"
            "text/x-markdown"
            "text/x-nix"
            "text/x-python"
          ] (_: "nvim-foot.desktop");
        };
      };
    };
}
