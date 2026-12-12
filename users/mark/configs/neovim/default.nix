{
  self,
  config,
  pkgs,
  osConfig,
  ...
}: let
  inherit (self.lib) mkIf mkMerge;
in {
  config = mkMerge [
    {
      home.persistDirs = [
        "${config.xdg.dataHome}/nvim/lazy"
        "${config.xdg.stateHome}/nvim"
      ];
      programs.neovim = {
        enable = true;
        defaultEditor = true;
        initLua = ''
          vim.g.nix_plugin_paths = {
            lazy_nvim = "${pkgs.vimPlugins.lazy-nvim}",
            lazyvim = "${pkgs.vimPlugins.LazyVim}",
            blink_cmp = "${pkgs.vimPlugins.blink-cmp}",
          }
          require("config.lazy")
        '';
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;
        withNodeJs = true;
        withPython3 = true;
        withRuby = false;
        extraPackages = with pkgs; [
          alejandra
          curl
          fd
          fzf
          gcc
          git
          gnumake
          lazygit
          lua-language-server
          nil
          nixd
          ripgrep
          shfmt
          stylua
          wl-clipboard
        ];
      };
      # _lua instead of lua so pickers don't think ./lua is a project root.
      xdg.configFile."nvim/lua".source = ./_lua;
    }
    (mkIf
      (osConfig.nixpkgs.hostPlatform != "aarch64-linux")
      {
        programs.neovim = {
          plugins = with pkgs.vimPlugins.nvim-treesitter-parsers; [
            awk
            bash
            c
            cmake
            cpp
            css
            csv
            cuda
            diff
            dockerfile
            dot
            fish
            git_config
            git_rebase
            gitattributes
            gitcommit
            gitignore
            go
            gpg
            haskell
            html
            java
            javascript
            jq
            jsdoc
            json
            lua
            luadoc
            luap
            make
            markdown
            markdown_inline
            nix
            printf
            python
            query
            regex
            rust
            sql
            ssh_config
            starlark
            toml
            tsv
            tsx
            typescript
            vim
            vimdoc
            xml
            yaml
          ];
          extraPackages = [pkgs.tree-sitter];
        };
      })
  ];
}
