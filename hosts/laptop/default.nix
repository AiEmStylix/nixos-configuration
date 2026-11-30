# Ed/t this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  ...
}:

{
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", ATTRS{idProduct}=="1085", TAG+="uaccess"
  '';

  programs.kdeconnect.enable = true;
  programs.gamemode.enable = true;

  services.pcscd.enable = true;
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./lanzaboote.nix
    ./modules/i18n.nix
    ./modules/audio.nix
    ./modules/nvidia.nix
    ./modules/qemu.nix
    ./modules/docker.nix

    ./modules/apps/steam.nix
    ./modules/apps/sunshine.nix
  ];
  systemd.oomd.enable = true;
  zramSwap.enable = true;

  nixpkgs.config.android_sdk.accept_license = true;

  # Nvidia configuration
  services.xserver.videoDrivers = [
    "nvidia"
    "amdgpu"
  ];

  programs.dconf.enable = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "laptop"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Garbage collector
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
  ];

  # Sets up libraries that standard binaries commonly need
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.smartd = {
    enable = true;
    autodetect = true;
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.stylix = {
    isNormalUser = true;
    description = "stylix";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "qemu-libvirtd"
      "docker"
      "dialout"
      "uinput"
    ];
    packages = with pkgs; [
      #  thunderbird
    ];

  };
  # Install firefox.
  programs.firefox = {
    enable = true;
    package = pkgs.firefox-devedition;
  };

  # Install Zsh
  programs.zsh.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-original"
      "steam-unwrapped"
      "steam-run"
    ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  environment.systemPackages = with pkgs; [
    smartmontools
    qemu
    wget
    curl
    git
    gnomeExtensions.appindicator
    distrobox
    watchman
    android-studio

    (
      let
        base = pkgs.appimageTools.defaultFhsEnvArgs;
      in
      pkgs.buildFHSEnv (
        base
        // {
          name = "fhs";
          targetPkgs =
            pkgs:
            # pkgs.buildFHSEnv provides only a minimal FHS environment,
            # lacking many basic packages needed by most software.
            # Therefore, we need to add them manually.
            #
            # pkgs.appimageTools provides basic packages required by most software.
            (base.targetPkgs pkgs)
            ++ (with pkgs; [
              pkg-config
              ncurses
              # Feel free to add more packages here if needed.
            ]);
          profile = "export FHS=1";
          runScript = "bash";
          extraOutputsToInstall = [ "dev" ];
        }
      )
    )
  ];

  # programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-curses;
  };

  # List services that you want to enable:

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    53
    67
    68
    80
  ];
  networking.firewall.allowedUDPPorts = [
    53
    67
    68
  ];
  # Or disable the firewall altogether.
  networking.firewall.enable = true;

  networking = {
    nameservers = [
      "127.0.0.1"
      "::1"
    ];
    networkmanager.dns = "none";
  };

  services.geoclue2 = {
    enable = true;
  };

  programs.neovim = {
    enable = true;
    configure = {
      customRC = ''
        set tabstop=4
        set shiftwidth=4
        set softtabstop=4
        set expandtab
      '';
    };
  };

  services.postgresql = {
    settings = {
      listen_addresses = "*";
    };
    package = pkgs.postgresql_18;
    enable = true;
    enableTCPIP = true;
    authentication = pkgs.lib.mkOverride 10 ''
      local all       all     scram-sha-256
      host all all      ::1/128      scram-sha-256
      host all all 127.0.0.1/32 scram-sha-256
      host all postgres 127.0.0.1/32 scram-sha-256
    '';
  };

  services.openssh = {
    enable = true;
    settings = {
      # Để bảo mật, không cho phép đăng nhập bằng tài khoản root
      PermitRootLogin = "no";
      # Cho phép đăng nhập bằng mật khẩu (nếu bạn chưa cài SSH Key)
    };
  };

  services.teamviewer.enable = true;

  # Enable nix-ld to run unpatched dynamic binaries
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libglvnd
      stdenv.cc.cc.lib
      zlib
      openssl
      icu
      glib

      cairo
      pango

      expat
      nspr
      nss
    ];

  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
