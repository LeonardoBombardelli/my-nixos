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
      nrs = "doas nixos-rebuild switch --flake path:.#haruspex";
      nrt = "doas nixos-rebuild test --flake path:.#haruspex";
      nrb = "nixos-rebuild build --flake path:.#haruspex";
      flake-update = "nix flake update";
      nix-gc = "doas nix-collect-garbage -d";
      nix-clean = "doas nix-collect-garbage --delete-older-than 7d";

      ls = "eza --icons auto";
      ll = "eza --icons auto -l";
      grep = "grep --color=auto";
      cat = "bat";

      audsearch = "ausearch --format text";
      audkeys = "auditctl -l";
      audsum = "aureport --summary";
      audtoday = "ausearch -ts today --format text";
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
    audit
    nix-index
  ];
}
