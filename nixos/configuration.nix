# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, inputs, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      inputs.umbriel.nixosModules.default
      inputs.noctalia-greeter.nixosModules.default
    ];

  # Zstd level 1 on root Btrfs
  fileSystems."/".options = [ "compress=zstd:1" ];
  # SSD
  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/ba822557-6372-415a-aaf5-a19a59674b0c";
    fsType = "ext4";
  };

  fileSystems."/home/meyer/Downloads" = {
    device = "/data/downloads";
    fsType = "none";
    options = [ "bind" ];
    depends = [ "/data" ];
  };

  fileSystems."/home/meyer/Pictures" = {
    device = "/data/pictures";
    fsType = "none";
    options = [ "bind" ];
    depends = [ "/data" ];
  };

  fileSystems."/home/meyer/Videos" = {
    device = "/data/videos";
    fsType = "none";
    options = [ "bind" ];
    depends = [ "/data" ];
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "fep"; # Define your hostname.

  nixpkgs.config.allowUnfreePackages = [ "cloudflare-warp" ];

  services.cloudflare-warp.enable = true;

  security.pki.certificateFiles = [
    ./certs/cloudflare-gateway-ca.pem
  ];

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;

  services.gnome.gnome-keyring.enable = true;

  services.power-profiles-daemon.enable = true;

  services.upower.enable = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
  #   settings = {
  #     cursor = 
  #       theme = "Bibata-Modern-Ice";
  #       size = 24;
  #       path = pkgs.bibata-cursors;
  #     };
  };

  # Set your time zone.
  time.timeZone = "America/Bogota";

  fonts.packages = [
    pkgs.inter
    pkgs.nerd-fonts.jetbrains-mono
  ];

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Inter" ];
    monospace = [ "JetBrainsMono Nerd Font Mono" ];
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  console = {
  #   font = "Lat2-Terminus16";
    keyMap = "la-latin1";
  #   useXkbConfig = true; # use xkb.options in tty.
  };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;


  

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.meyer = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ]; # Enable ‘sudo’ for the user.
  #   packages = with pkgs; [
  #     tree
  #   ];
  };

  services.bootvine.enable = true;

  programs.umbriel.enable = true;  
 
  programs.fish.enable = true;
  users.users.meyer.shell = pkgs.fish;

  programs.firefox.enable = true;

  programs.firefox.policies = {
    DNSOverHTTPS = {
      Enabled = false;
      Locked = true;
    };
  
    Certificates.Install = [
      "${./certs/cloudflare-gateway-ca.pem}"
    ];
  };

  programs.chromium = {
    enable = true;
  
    extraOpts = {
      DnsOverHttpsMode = "off";
  
      CACertificates = [
        (builtins.replaceStrings
          [ "-----BEGIN CERTIFICATE-----" "-----END CERTIFICATE-----" "\r" "\n" ]
          [ "" "" "" "" ]
          (builtins.readFile ./certs/cloudflare-gateway-ca.pem))
      ];
    };
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    aichat
    alacritty
    chromium
    codex
    curl
    emacs31-nox
    fd
    git
    gnupg
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    keepassxc
    libarchive
    opencode
    prismlauncher
    ripgrep
    tlrc
    tmux
    typst
    vim
    yazi
    zoxide
  ];

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;
  };

  xdg.mime.defaultApplications = {
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
  };

  # Luciole suggestion
  services.gvfs.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };
 
  swapDevices = [ {
    device = "/dev/disk/by-uuid/799a654e-de35-4818-b2d8-b0836952476b";
    priority = 10;
  } ];

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

}

