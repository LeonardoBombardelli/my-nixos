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
        "extract"
        "colored-man-pages"
        "command-not-found"
        "jj"
        "python"
      ];
    };

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    sessionVariables = {
      EDITOR = "nano";
      BROWSER = "firefox";
    };

    shellAliases = {
      nrs = "nixos-rebuild switch --flake .#haruspex --elevate run0";
      nrt = "nixos-rebuild test --flake .#haruspex --elevate run0";
      nrb = "nixos-rebuild build --flake .#haruspex";
      flake-update = "nix flake update";
      nix-gc = "doas nix-collect-garbage -d";
      nix-clean = "doas nix-collect-garbage --delete-older-than 7d";

      ls = "eza --icons auto";
      ll = "eza --icons auto -l";
      grep = "grep --color=auto";
      cat = "bat";

      audsearch = "doas ausearch --format text";
      audkeys = "doas auditctl -l";
      audsum = "doas aureport --summary";
      audtoday = "doas ausearch -ts today --format text";
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd cd" ];
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  home.packages = with pkgs; [
    bat
    eza
    ripgrep
    fd
    tldr
    bottom
    wl-clipboard
    audit
    nix-index
  ];
}
