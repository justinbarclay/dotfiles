{ config, pkgs, user, system, inputs, ... }:
let
  stdenv = pkgs.stdenv;
in
{
  imports = [
    ./git.nix
    ./zsh.nix
    ./emacs.nix
    ./nushell.nix
    ./gtk.nix
    ./email.nix
    ./llm.nix
  ];

  modules.git = {
    is-darwin = stdenv.hostPlatform.isDarwin;
    enable = true;
  };

  modules.zsh.enable = false;
  modules.email = {
    enable = true;
    username = builtins.getEnv "fastmailUsername";
  };
  modules.nushell = {
    enable = true;
    start-pueue = true;
  };
  modules.emacs = {
    enable = true;
    with-gtk = stdenv.hostPlatform.isLinux;
  };

  modules.gtk.enable = stdenv.hostPlatform.isLinux;

  programs = {
    home-manager.enable = true;
  };

  # Store GC is owned by the system config (Determinate's background collector),
  # so the user config no longer runs its own nix-collect-garbage agent.

  home = {
    username = "${user}";
    language.base = "en_CA.UTF-8";
    homeDirectory =
      if stdenv.hostPlatform.isDarwin then "/Users/${user}" else "/home/${user}";

    packages = with pkgs; [
      nixpkgs-fmt
      cowsay
      gnupg
      cachix
      nixd
      act
      # Tools
      gnuplot
      graphviz
      zip
      bottom
      difftastic
      tealdeer
      hyperfine
      nodejs_24
      pandoc
      multimarkdown

      texliveFull
      mkcert
      typescript
      typescript-language-server
      (pkgs.runCommand "tsserver-5" { } ''
        mkdir -p $out/bin
        ln -s ${pkgs.typescript_5}/bin/tsserver $out/bin/tsserver
      '')
      oxlint
      oxfmt

      # eslint_d
      # ollama
      tidal.packages.${system}.default
      tidalkms

      (pkgs.writeScriptBin "rebuild-home" (builtins.readFile ./scripts/rebuild-home))
      (pkgs.writeScriptBin "scan-ruby" (builtins.readFile ./scripts/scan_ruby.nu))
    ];

    file.".npmrc" = {
      executable = false;
      text = ''
        prefix = ~/.npm-packages
        # min-release-age=3
      '';
    };
    file.".wezterm.lua" = {
      executable = false;
      source = ./config/.wezterm.lua;
    };
    file.".config/zellij/config.kdl" = {
      executable = false;
      source = ./config/zellij.kdl;
    };

    stateVersion =
      "26.11"; # To figure this out you can comment out the line and see what version it expected.
  };
}
