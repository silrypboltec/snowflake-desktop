{ pkgs, ... }:
{
  nixMacs = {
    enable = true;
    themes = {
      filian = true; # active theme
      installAll = true;
      fuwamoco = false;
      marnie = false;
      gruvbox = false;
      templeos = false;
      guix = false;
      jungle = false;
      jungleVibrant = false;
      cappuccinoNoir = false;
    };
    exwm = {
      enable = true;
      layout = "colemak";
    };
    wayland = {
      enable = true;
      separatePackage = true;
    };
  };

  programs.nixvim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    globals.mapleader = " ";
    luaLoader.enable = true;
    # Emacs-style and tab/split keymaps
    extraConfigLua = builtins.readFile ../../files/config/nixvim/extra.lua;

    plugins = {
      lualine.enable = true;
      telescope.enable = true;
      nvim-autopairs.enable = true;
      which-key.enable = true;
      web-devicons.enable = true;
      rainbow-delimiters.enable = true;
      colorizer.enable = true; # Hex Color Preview
      visual-multi.enable = true;
      # LSP
      cmp.enable = true;
      lsp.enable = true;
      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          rust
          nix
          haskell
          markdown
          c
          lua
          html
          css
          json
          javascript
        ];
      };
      rustaceanvim.enable = true;
      markdown-preview.enable = true;
      treesitter-textobjects.enable = true;
      treesitter-context.enable = true;
    };
    keymaps = [
      {
        key = "<leader>ff";
        action = "require('felescope.builfin').find_files";
        mode = "n";
      }
      {
        key = "<leader>ss";
        action = ":Telescope live_grep<CR>";
        mode = "n";
      }
      {
        key = "<leader>bb";
        action = ":Telescope buffers<CR>";
        mode = "n";
      }
      {
        key = "<leader>o";
        action = "<C-w>w";
        mode = "n";
      }
    ];
    opts = {
      # Numbers
      number = true;
      relativenumber = true;
      # Tab
      tabstop = 2;
      softtabstop = 2;
      showtabline = 2;
      expandtab = true;
      smartindent = true; # Enable smart indentation.
      shiftwidth = 2; # Number of spaces to use for each step of (auto)indent.
      breakindent = true; # Enable break indent.
      cursorline = true; # Highlight screen line of cursor.
      scrolloff = 8; # Minimum number of screen lines to keep above and below the cursor.
      mouse = "a"; # Enable Mouse
      # Folding
      foldmethod = "manual";
      foldenable = false;
      linebreak = true; # Wrap long lines at a character.
      swapfile = false; # Disable Swap File Creation
      spell = false; # Spellcheck
      timeoutlen = 300; # Timeout for Mapped Squence
      termguicolors = true; # Enable 24-bit RGB Colors in TUI
      showmode = true; # Show mode in the Command Line
      # Splitting
      splitbelow = true;
      splitkeep = "screen";
      splitright = true;
      cmdheight = 0; # Hide cmd line unless needed.
      fillchars = {
        eob = " "; # Remove EOB
      };
    };
  };
}
