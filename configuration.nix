{ config, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./audio.nix
      inputs.umbriel.nixosModules.default
      inputs.luciole.nixosModules.default
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  #boot.kernelParams = [ "intel_pstate=active" ];
  boot.kernelModules = [ "ntsync" ];

    # Storage scheduling
  services.udev.extraRules = ''
    # NVMe SSDs
    ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"

    # Mechanical drives
    ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="sd*[!0-9]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"

    # SATA SSDs
    ACTION=="add|change", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", KERNEL=="sd*[!0-9]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
  '';

  boot.kernel.sysctl = {
   "vm.max_map_count" = 2147483642;
  };

  # Intel CPU Performance
  hardware.cpu.intel.updateMicrocode = true;
  
  # Intel Thermal Shits
  services.thermald.enable = true;
 
  # Nvidia Graphics
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  hardware.nvidia = {
    open = true;
    powerManagement.enable = true;
    modesetting.enable = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
    

  networking.hostName = "nixos"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."izzy" = {
    isNormalUser = true;
    description = "izzy";
    extraGroups = [ "networkmanager" "wheel" "video" "render" ];
    packages = with pkgs; [];
  };

  # Environment Variables
  environment.sessionVariables = {
   FREETYPE_PROPERTIES="cff:no-stem-darkening=0 autofitter:no-stem-darkening=0";
   XCURSOR_THEME="breeze_cursors";
   XCURSOR_SIZE="24";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  
  # Luciole Stuff
  programs.luciole.enable = true;
   
  # Packages
  environment.systemPackages = with pkgs; [
   curl
   wget
   bat
   vim
   starship
   ghostty
   zip
   unzip
   p7zip
   xdg-utils
   xdg-user-dirs
   xdg-terminal-exec
   file-roller
   ffmpeg
   poppler-utils
   bubblewrap
   fastfetch
   vesktop
   mpv
   yt-dlp
   brave-origin
   protonup-qt
   wowup-cf
   filen-desktop
   tutanota-desktop
   faugus-launcher
   kdePackages.breeze
   adw-gtk3
   btop
   glib
   gimp
   xeyes
   usbutils
   wl-clipboard
   python3
   pavucontrol
  ];

  # Fonts
  fonts.packages = with pkgs; [
   noto-fonts
   noto-fonts-cjk-sans
   noto-fonts-color-emoji
   liberation_ttf
   jetbrains-mono
   nerd-fonts.jetbrains-mono
   nerd-fonts.ubuntu-mono
   ubuntu-sans-mono
   ubuntu-sans
   ubuntu-classic
   fira-code
   fira-code-symbols
   inter
  ];

  # Dconf & Theme
  programs.dconf.enable = true;

  # Steam
  programs.steam = {
   enable = true;
  };

  # Noctalia 
  programs.noctalia = {
   enable = true;
   recommendedServices.enable = true;
  };
  
  # Umbriel
  programs.umbriel.enable = true;

  # Mouse Battery
  hardware.logitech.wireless.enable = true;
  services.upower.enable = true;

  # Portals
  xdg.portal = {
   enable = true;
   extraPortals = with pkgs; [
    xdg-desktop-portal-gtk
   ];
  };
 
  # Noctalia Greeter
  services.displayManager.noctalia-greeter = {
   enable = true;
   settings = {
    cursor.size = 24;
    keyboard.layout = "us";
    };
  cursorTheme = {
   package = pkgs.kdePackages.breeze;
   name = "breeze_cursors";
   };
  };
 
  # Services for Luciole
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.dbus.enable = true;

  # Sched_ext
  services.scx-loader = {
   enable = true;
   config = {
    default_sched = "scx_bpfland"; # Options: scx_lavd, scx_bpfland, scx_cosmos, scx_rusty
    default_mode = "Gaming"; # Options: Auto, Gaming, LowLatency, PowerSave, Server
   };
  };

  zramSwap = {
   enable = true;
   algorithm = "zstd";
   memoryPercent = 25;
  };
 

  # FLAKES AND SHIIIIIIIII
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings.auto-optimise-store = true;


  system.stateVersion = "26.11"; # Did you read the comment?

}
