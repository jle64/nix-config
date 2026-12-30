{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  # Nix settings and garbage collection
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Timezone and time sync
  time.timeZone = "Europe/Paris";
  services.timesyncd.enable = true;

  # Locales and console
  i18n = {
    supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "fr_FR.UTF-8/UTF-8"
    ];
    defaultLocale = "en_US.UTF-8";
  };
  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };

  # Users and default shells
  users.users.jonathan = {
    isNormalUser = true;
    uid = 1000;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.fish;
  };
  users.users.root.shell = pkgs.fish;
  programs.fish.enable = true;

  # Privilege elevation (run0 with sudo shim)
  security.sudo.enable = false;
  security.run0 = {
    enable = true;
    sudo-shim.enable = true;
    wheelNeedsPassword = false;
  };

  # Base networking and DNS
  networking.networkmanager.enable = true;
  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    allowPing = true;
    allowedTCPPorts = [ 22 ];
    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
    allowedUDPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
  };
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "jonathan" ];
    };
  };
  services.resolved = {
    enable = true;
    settings.Resolve = {
      # "#name" is the TLS server name checked for DNS-over-TLS
      DNS = [
        "1.1.1.1#cloudflare-dns.com"
        "9.9.9.9#dns.quad9.net"
      ];
      DNSOverTLS = "opportunistic";
      DNSSEC = "allow-downgrade";
      LLMNR = false; # mDNS (Avahi) already covers local name resolution
    };
  };
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Kernel hardening with no impact on gaming
  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 2; # hide kernel addresses, even from root
    "kernel.unprivileged_bpf_disabled" = 1; # only root may load eBPF programs
    "net.core.bpf_jit_harden" = 2; # harden the eBPF JIT against spraying
  };

  # Firmware updates (BIOS, SSD, peripherals) via LVFS
  services.fwupd.enable = true;

  # Only wheel members may talk to the Nix daemon
  nix.settings.allowed-users = [ "@wheel" ];

  # Nix helper (nh)
  programs.nh = {
    enable = true;
    flake = "/home/jonathan/Projets/nix-config";
  };

  # Dynamic linker for unpatched binaries and Python wheels (uv)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      glib
      libGL
      libICE
      libSM
      libX11
      libXext
      libxcb
      libsndfile
      onetbb
    ];
  };

  # Essential base system packages
  environment.systemPackages = with pkgs; [
    btrfs-progs
    curl
    efibootmgr
    file
    git
    lsof
    ltrace
    nixfmt
    pciutils
    sshfs
    strace
    sysstat
    usbutils
    wget
    wireguard-tools
  ];

  # Global Home Manager configuration
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
  };
}
