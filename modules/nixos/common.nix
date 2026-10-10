{
  # Shared system configuration used by every host.
  # Registered as `flake.modules.nixos.common`, i.e. reachable everywhere as
  # `self.modules.nixos.common`. The body is the old modules/common.nix.
  ...
}:
{
  flake.modules.nixos.common = { pkgs, ... }: {
    # Nix settings
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];

      # Prebuilt Noctalia binaries (see the `noctalia` input in flake.nix).
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };
    nixpkgs.config.allowUnfree = true;
    nixpkgs.config.permittedInsecurePackages = [
      "docker-28.5.2"
    ];

    # Networking
    networking.networkmanager.enable = true;

    # Localization
    time.timeZone = "Europe/Stockholm";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "sv_SE.UTF-8";
      LC_IDENTIFICATION = "sv_SE.UTF-8";
      LC_MEASUREMENT = "sv_SE.UTF-8";
      LC_MONETARY = "sv_SE.UTF-8";
      LC_NAME = "sv_SE.UTF-8";
      LC_NUMERIC = "sv_SE.UTF-8";
      LC_PAPER = "sv_SE.UTF-8";
      LC_TELEPHONE = "sv_SE.UTF-8";
      LC_TIME = "sv_SE.UTF-8";
    };

    # Console
    console.keyMap = "sv-latin1";

    # Sound
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Bluetooth
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;

    # Docker
    virtualisation.docker.enable = true;

    # Printing
    services.printing.enable = true;

    # System packages
    environment.systemPackages = with pkgs; [
      vim
      nixd
      kitty
      git
      gh
      fzf
      zoxide
      jq
      brightnessctl
    ];

    # nix-ld for dynamic linking
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        expat
        fontconfig
        freetype
        wayland
        wayland-protocols
        libxkbcommon
        libdrm
        mesa
        gtk3
        alsa-lib
        at-spi2-core
        libGL
        nss
        nspr
        curl
        icu
      ];
    };

    # Power/battery reporting used by the desktop shell (Noctalia).
    services.upower.enable = true;
    services.power-profiles-daemon.enable = true;
  };
}
