# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./modules/fonts.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 3;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;
  services.fwupd.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };
  services.hardware.bolt.enable = true;

  # Mouse Configuration
  #
  # Caps Lock -> Toggle mouse layer on/off
  # Space -> Activates mouse layer when held
  # WASD / HJKL -> move the cursor
  # Q -> Left Click
  # E -> Right Click
  # R -> Scroll Up
  # F -> Scroll Down
  # C -> Middle Click 
  services.kanata = {
    enable = true;

    keyboards.livingRoom = {
      # For the first test, detects all keyboards.
      # Later, restrict this to your Redragon dongle.
      devices = [];

      
    config = ''
      (defsrc
        caps spc
        q e c r f
        w a s d
        h j k l
      )

      (defalias
        ;; Mouse layer activation
        mouse-hold (tap-hold-press 200 200 spc (layer-while-held mouse))
        mouse-on   (layer-switch mouse)
        mouse-off  (layer-switch base)

        ;; Cursor movement with acceleration
        left  (movemouse-accel-left  10 750 2 18)
        down  (movemouse-accel-down  10 750 2 18)
        up    (movemouse-accel-up    10 750 2 18)
        right (movemouse-accel-right 10 750 2 18)

        ;; Scrolling
        scroll-up   (mwheel-up   50 120)
        scroll-down (mwheel-down 50 120)
      )

      ;; Normal keyboard mode
      (deflayer base
        @mouse-on @mouse-hold
        _ _ _ _ _
         _ _ _ _
        _ _ _ _
      )

      ;; Mouse control mode
      (deflayer mouse
        @mouse-off spc
        mlft mrgt mmid @scroll-up @scroll-down
        @up @left @down @right
        @left @down @up @right
      )
    '';

    };
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true; # Provides `docker` as a symlink to podman
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."lily" = {
    isNormalUser = true;
    description = "Lily";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      kdePackages.kate
      nixfmt
      nil
      #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
  };
  programs._1password-gui.enable = true;
  programs.zsh = {
    enable = true;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    home-manager
    podman-compose # Compose provider for `podman compose` and `docker compose`.
    #  wget
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
