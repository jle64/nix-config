{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.nix-index-database.homeModules.nix-index
  ];

  home = {
    username = "jonathan";
    homeDirectory = "/home/jonathan";
    stateVersion = "25.11";
  };

  # Pin `nixpkgs` (NIX_PATH + flake registry) to the flake input, so that
  # comma (`,`), nix-shell -p and `nix run nixpkgs#…` work without channels.
  nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  programs.home-manager.enable = true;
}
