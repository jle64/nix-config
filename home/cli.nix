{
  config,
  pkgs,
  lib,
  ...
}:
let
  links = import ./lib/symlinks.nix { inherit config lib; };

  simpleFiles = {
    ".ansible.cfg" = "ansible/ansible.cfg";
    ".bash_logout" = "bash/bash_logout";
    ".bash_profile" = "bash/bash_profile";
    ".bashrc" = "bash/bashrc";
    ".inputrc" = "readline/inputrc";
    ".profile" = "bash/profile";
    ".ssh/config" = "ssh/config";
    ".config/fish/conf.d" = "fish/conf.d";
    ".config/fish/functions" = "fish/functions";
    ".config/fish/fish_plugins" = "fish/fish_plugins";
    ".config/starship.toml" = "starship.toml";
  };
in
{
  home = {
    packages = with pkgs; [
      age
      aria2
      bat
      borgbackup
      curl
      devbox
      difftastic
      direnv
      doggo
      dool
      duf
      eza
      fd
      ffmpeg
      fishPlugins.bass
      fishPlugins.fzf
      fzf
      glab
      gron
      htop
      ipcalc
      jjui
      jq
      jujutsu
      just
      k9s
      krew
      kubectl
      kubectx
      kubernetes-helm
      lftp
      moreutils
      mtr
      ncdu
      nmap
      notmuch
      nushell
      nushellPlugins.skim
      pandoc
      progress
      pv
      pwgen
      rclone
      ripgrep
      rsync
      senpai
      shellcheck
      skim
      sops
      strace
      testssl
      tig
      trash-cli
      vimPlugins.vim-plug
      xh
      yq-go
      yt-dlp
      zellij
    ];

    file =
      (links.linkFiles simpleFiles)
      // (links.linkConfigDirs [
        "bash"
        "nushell"
        "zellij"
      ]);
  };

  programs = {
    nix-index.enable = true;
    nix-index.enableFishIntegration = true;
    nix-index.enableBashIntegration = true;
    nix-index-database.comma.enable = true;

    zoxide.enable = true;
    fish.enable = true;
    neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;
      defaultEditor = true;
      withRuby = false;
      withPython3 = false;
    };
    skim.enableFishIntegration = true;
    starship.enable = true;
    uv = {
      enable = true;
      settings = {
        python-preference = "only-managed";
      };
    };
    git = import lib/git.nix;
  };

  xdg.configFile."nvim/init.lua".source = lib.mkForce (links.link "nvim/init.lua");
}
