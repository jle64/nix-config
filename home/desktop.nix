{
  config,
  pkgs,
  lib,
  ...
}:
let
  links = import ./lib/symlinks.nix { inherit config lib; };

  simpleFiles = {
    ".config/noctalia/settings.toml" = "noctalia/settings.toml";
  };
in
{
  home = {
    packages = with pkgs; [
      brightnessctl
      playerctl
      docker-credential-helpers # provides docker-credential-secretservice
    ];
    file =
      (links.linkFiles simpleFiles)
      // (links.linkConfigDirs [
        "kitty"
        "mango"
        "niri"
      ]);
  };

  # Podman: store registry credentials in the system keyring (Secret Service)
  # instead of the plaintext, tmpfs-backed $XDG_RUNTIME_DIR/containers/auth.json.
  # Drop-in file, merged with the system registries.conf instead of replacing it.
  xdg.configFile."containers/registries.conf.d/50-credential-helpers.conf".text = ''
    credential-helpers = [ "secretservice" ]
  '';
}
