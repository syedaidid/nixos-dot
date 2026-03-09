{ config, pkgs, lib, ... }:

{
  # Nix settings - moved inside the main attribute set
  nix.settings = {
    download-buffer-size = 536870912; # 500 MiB
  };

  # Import hardware configuration
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader Configuration
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;  # Keep only 5 generations
  boot.loader.efi.canTouchEfiVariables = true;
  
  # Kernel parameters optimized for T480s
  boot.kernelParams = [
    "i915.enable_guc=3"  # Enable GuC and HuC firmware loading
    "i915.enable_fbc=1"  # Enable framebuffer compression (power saving)
    "i915.fastboot=1"    # Faster boot times
  ];

  # Kernel modules
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  # Networking Configuration
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Time & Localization Settings
  time.timeZone = "Asia/Kuala_Lumpur";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ms_MY.UTF-8";
    LC_IDENTIFICATION = "ms_MY.UTF-8";
    LC_MEASUREMENT = "ms_MY.UTF-8";
    LC_MONETARY = "ms_MY.UTF-8";
    LC_NAME = "ms_MY.UTF-8";
    LC_NUMERIC = "ms_MY.UTF-8";
    LC_PAPER = "ms_MY.UTF-8";
    LC_TELEPHONE = "ms_MY.UTF-8";
    LC_TIME = "ms_MY.UTF-8";
  };

  services.keyd = {
  enable = true;

  keyboards = {
    default = {
      settings = {
        main = {
          capslock = "layer(nav)";
        };

        nav = {
          h = "left";
          j = "down";
          k = "up";
          l = "right";
        };
      };
    };
  };
};

  # Keyboard Configuration
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Shell Configuration
  programs.fish.enable = true;
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;
  };
  
  # Docker Configuration
  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };
  
  # User Configuration
  users.users.kizo = {
    isNormalUser = true;
    description = "kizo";
    extraGroups = [ "networkmanager" "wheel" "docker" "video" "input" ];
    shell = pkgs.fish;
    packages = with pkgs; [];
  };
  
  # Allow installation of unfree packages
  nixpkgs.config.allowUnfree = true;

  
  # Font Configuration
  fonts.packages = with pkgs; [
    iosevka
    font-awesome
    noto-fonts-cjk-sans
    noto-fonts 
    dejavu_fonts 
    liberation_ttf
    nerd-fonts.jetbrains-mono
  ];


  nixpkgs.config.permittedInsecurePackages = [
    "ciscoPacketTracer8-8.2.2"
  ];
  
  # System Packages
  environment.systemPackages = with pkgs; [


      mariadb
      pkgs.libjpeg     # for Pillow
    pkgs.zlib        # for Pillow
    pkgs.libpng      # for Pillow

    # Core utilities
    neovim wget git unzip killall gedit
    
    # Browsers & Media
    firefox brightnessctl ffmpeg_6-full ungoogled-chromium
    
    # Bluetooth
    bluez bluez-tools
    
    # Applications
    xfce.thunar playerctl pavucontrol ddcutil
    
    # Terminal
    fish tmux kitty
    
    # Development
    lunarvim jdk21 gradle bluej eclipses.eclipse-sdk python3
    
    # Theming
    lxappearance arc-theme numix-cursor-theme
    
    # Utilities
    openboard mesa-demos
    
    # Networking/Security Tools
    nmap wireshark sqlmap hashcat aircrack-ng hydra john
    metasploit
    
    # Desktop utilities
    xclip xsel libreoffice-fresh nicotine-plus qbittorrent
    redshift gnupg burpsuite

    (pass.withExtensions (exts: [exts.pass-otp]))
    
    # Hyprland essentials
    waybar dunst swww grim slurp wl-clipboard cliphist
    swaylock-effects swayidle networkmanagerapplet polkit_gnome
    wofi rofi lukesmithxyz-st

    virtualenv

    (ciscoPacketTracer8.override { 
      packetTracerSource = /home/kizo/Downloads/pt/CiscoPacketTracer822_amd64_signed.deb; 
    })

    zsh
    fzf
    zoxide
  ];

  services.mysql = {
    enable = true;
    package = pkgs.mysql80;  # or pkgs.mariadb
  };

  
  # Enable Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  
  # XDG portal configuration
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ 
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
    config.common.default = "*";
  };
  
  # X Server with Cinnamon Desktop (fallback)
  services.xserver = {
    enable = true;
    desktopManager.cinnamon.enable = true;
    videoDrivers = [ "modesetting" ];
    displayManager.lightdm.enable = true;
  };
  
  # Hardware Configuration for T480s
  hardware = {
    # Intel Graphics (UHD 620)
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-media-driver
        intel-vaapi-driver
        libvdpau-va-gl
        intel-compute-runtime
      ];
      extraPackages32 = with pkgs.pkgsi686Linux; [
        intel-vaapi-driver
        intel-media-driver
      ];
    };
    
    # Bluetooth
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
          Experimental = true;
        };
      };
    };
    
    # TrackPoint and Touchpad
    trackpoint = {
      enable = true;
      emulateWheel = true;
    };
  };
  
  # PulseAudio/Pipewire (choose one)
  # Option 1: PulseAudio (simpler, more stable)
  services.pulseaudio.enable = false;
  
  # Option 2: PipeWire (modern, better for Wayland)
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };
  
  # Power Management for Laptop
  # Disable power-profiles-daemon (conflicts with TLP)
  services.power-profiles-daemon.enable = false;
  
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 60;
      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };
  
  # Thermald for Intel thermal management
  services.thermald.enable = true;
  
  # Enable fwupd for firmware updates
  services.fwupd.enable = true;
  
  # Environment variables
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };
  
  # Security and session management
  security.polkit.enable = true;
  security.pam.services.swaylock = {};
  security.rtkit.enable = true;  # RealtimeKit for PipeWire
  
  # Services
  services.blueman.enable = true;
  services.printing.enable = true;  # CUPS for printing
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  
  # System Version
  system.stateVersion = "24.11";
}
