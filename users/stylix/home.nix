{
  pkgs,
  inputs,
  ...
}:

{
  home.username = "stylix";
  home.homeDirectory = "/home/stylix";

  # Import home-manager module
  imports = [
    #../../home/nixvim
    ../../home/zathura
    ../../home/nh
    ../../home/fcitx5
    ../../home/zsh
    ../../home/ghostty
    ../../home/starship
    ../../home/gpg
    ../../home/git
    ../../home/neovim
    ../../home/fuzzel
    ../../home/obsidian
    ../../home/fzf
    ../../home/ripgrep
    ../../home/brave
    # ../../home/zellij
    ../../home/zoxide
  ];

  # Config dotfiles
  home.file = {
    ".config/niri".source = ../../home/niri;
  };

  programs.yazi = {
    enable = true;
    package = inputs.yazi.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      _7zz = pkgs._7zz-rar; # Support for RAR extraction
    };
  };

  home.packages = with pkgs; [
    w3m
    mangohud
    go
    flutter
    blender
    docker-compose
    usbutils
    aseprite
    vscode
    fastfetch
    curl
    vesktop
    telegram-desktop

    # Misc
    lazygit
    rustdesk-flutter
    brightnessctl
    btop
    tree
    file
    scrcpy
    gnirehtet
    android-tools
    gcc # C compiler
    cargo
    libreoffice
    jdk
    antigravity-cli
    qimgv

    # X11
    xwayland-satellite

    #IDE
    jetbrains-toolbox
    datagrip
    dbeaver-bin
    antigravity-ide
    uv
    devenv

    # Media and video editor
    davinci-resolve
    kdePackages.kdenlive
    obs-studio
    gimp

    # Film hosting
    vlc
    qbittorrent
    localsend

    # Debugger
    lldb
    cloudflared
    dotenvx
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.tmux = {
    enable = true;
  };
  home.stateVersion = "26.05";
}
