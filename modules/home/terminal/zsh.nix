{
  config,
  pkgs,
  ...
}:
{
  programs.zsh = {
    enable = true;

    history = {
      size = 10000;
      save = 10000;
      path = "${config.xdg.stateHome}/zsh/history";
      ignoreDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = true;
      share = false;
    };

    oh-my-zsh = {
      enable = true;
      theme = "bureau";
      plugins = [
        "git"
        "docker"
        "extract"
        "zoxide"
        "colored-man-pages"
        "command-not-found"
        "fzf"
        "jj"
        "python"
      ];
    };

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    initContent = ''
      eval "$(zoxide init zsh --cmd cd)"
    '';

    sessionVariables = {
      EDITOR = "nano";
      BROWSER = "firefox";
    };

    shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake path:.#haruspex";
      nrt = "sudo nixos-rebuild test --flake path:.#haruspex";
      nrb = "nixos-rebuild build --flake path:.#haruspex";
      flake-update = "nix flake update";
      nix-gc = "sudo nix-collect-garbage -d";
      nix-clean = "sudo nix-collect-garbage --delete-older-than 7d";

      ls = "eza --icons";
      ll = "eza --icons -l";
      grep = "grep --color=auto";
      cat = "bat";
    };
  };

  home.packages = with pkgs; [
    bat
    eza
    zoxide
    fzf
    ripgrep
    fd
    tldr
    bottom
    wl-clipboard
  ];
}
