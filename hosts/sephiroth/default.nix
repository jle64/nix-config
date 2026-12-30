{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/virtualisation.nix
    ../../modules/nixos/btrfs.nix
    ../../modules/nixos/gaming.nix
  ];

  # noatime: avoid a metadata write on every file read (merged with hardware-configuration.nix)
  fileSystems."/".options = [ "noatime" ];
  fileSystems."/home".options = [ "noatime" ];

  # Host identity
  networking.hostName = "sephiroth";

  # Bootloader (Limine)
  boot.loader.limine = {
    enable = true;
    maxGenerations = 10;
    style.wallpapers = [ ];
    style.wallpaperStyle = "centered";
  };
  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot/efi";
  };

  # Initrd & Kernel
  boot.initrd.systemd = {
    emergencyAccess = true;
  };
  # Zen kernel: desktop/gaming tuned, and lags mainline enough for the Nvidia driver to keep up
  boot.kernelPackages = pkgs.linuxPackages_zen;

  # Silent boot parameters
  boot.consoleLogLevel = 0;
  boot.kernelParams = [
    "quiet"
    "loglevel=3"
    "udev.log_level=3"
    "systemd.show_status=false"
    "rd.systemd.show_status=false"
  ];

  # Graphics & Nvidia hardware
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  nixpkgs.config.allowUnfree = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = true;
    nvidiaSettings = true;
    modesetting.enable = true;
    # Save VRAM on suspend: avoids black screens / corrupted apps after resume
    powerManagement.enable = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };

  # Niri + Nvidia: stop the compositor from holding on to a large freed-VRAM pool
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = "niri";
          };
          profile = "Limit Free Buffer Pool On Wayland Compositors";
        }
      ];
      profiles = [
        {
          name = "Limit Free Buffer Pool On Wayland Compositors";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
          ];
        }
      ];
    };

  # Bluetooth hardware
  hardware.bluetooth.enable = true;

  # VPN service
  services.ivpn.enable = true;
  environment.systemPackages = with pkgs; [
    ivpn
    ivpn-ui
  ];

  # Host-specific Home Manager profile for user jonathan
  home-manager.users.jonathan = {
    imports = [
      ../../home/base.nix
      ../../home/cli.nix
      ../../home/desktop.nix
      ../../home/gaming.nix
    ];
  };

  system.stateVersion = "26.05";
}
