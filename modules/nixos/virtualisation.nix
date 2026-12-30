{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Container virtualization
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  # Virtualisation
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    dbus.enable = true;
    qemu.vhostUserPackages = [ pkgs.virtiofsd ];
  };

  # Disable btrfs copy-on-write for VM disk images (avoids heavy fragmentation).
  # +C only applies to files created afterwards in the directory.
  systemd.tmpfiles.rules = [
    "d /var/lib/libvirt/images 0711 root root -"
    "h /var/lib/libvirt/images - - - - +C"
  ];
  environment.systemPackages = with pkgs; [
    virt-manager # contains virt-install
    OVMF # for uefi
  ];

  # Cockpit
  services.cockpit = {
    enable = true;
    plugins = [
      pkgs.cockpit-files
      pkgs.cockpit-machines
      pkgs.cockpit-podman
    ];
    openFirewall = false; # access through `ssh -L 9090:localhost:9090`
    allowed-origins = [
      "https://localhost:9090"
      "https://sephiroth:9090"
      "https://*.local:9090"
    ];
  };
}
