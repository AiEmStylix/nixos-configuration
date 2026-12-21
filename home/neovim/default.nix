{ config, pkgs, ... }:

let
  nvimPath = "${config.home.homeDirectory}/nixos-config/home/neovim/config";
  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p: with p; [
      tree-sitter-c
      tree-sitter-go
      tree-sitter-rust
      tree-sitter-lua
      tree-sitter-haskell
      tree-sitter-nix
      tree-sitter-elixir
    ]
  );
in
{
  programs.neovim = {
    enable = true;
    package = pkgs.neovim-unwrapped;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    sideloadInitLua = true;
    extraPackages = [
      pkgs.lua-language-server
      pkgs.clang-tools
      pkgs.nil
      pkgs.gopls
    ];
    plugins = with pkgs.vimPlugins; [
      lualine-nvim
      render-markdown-nvim

      plenary-nvim
      telescope-nvim
      direnv-vim

      treesitter
      oil-nvim
      nvim-autopairs

      todo-comments-nvim
    ];
  };

  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink nvimPath;
}
