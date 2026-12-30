{ config, pkgs, ... }:

{
  # GameMode: CPU governor + process priority while a game runs.
  # Flatpak Steam reaches it through the XDG GameMode portal.
  programs.gamemode = {
    enable = true;
    settings.general.renice = 10;
  };
  users.users.jonathan.extraGroups = [ "gamemode" ];

  # Gamescope micro-compositor (frame limiting, upscaling, HDR)
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  # udev rules for Steam Input and controllers (not provided by Flatpak Steam)
  hardware.steam-hardware.enable = true;

  # sched_ext scheduler: lower latency under load
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  # NTSync: Windows sync primitives in the kernel, used by Proton 10 / GE
  boot.kernelModules = [ "ntsync" ];
  services.udev.extraRules = ''
    KERNEL=="ntsync", MODE="0644"
  '';

  # Compressed RAM swap as a safety net (no disk swap on this machine)
  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  # Game streaming (Moonlight client); CAP_SYS_ADMIN needed for KMS capture
  services.sunshine = {
    enable = true;
    capSysAdmin = true;
    openFirewall = true;
  };
}
