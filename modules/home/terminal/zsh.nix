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

    # Replaces bureau's RPROMPT; must run after oh-my-zsh is sourced (initContent's default order is later).
    initContent = ''
      bureau_vcs_prompt() {
        local info
        if info=$(jj_prompt_template 'separate(" ", change_id.shortest(4), if(bookmarks, bookmarks, parents.map(|p| p.bookmarks()).join(" ")), if(conflict, "conflict"), if(empty, "empty"))'); then
          echo "[%{$fg_bold[magenta]%}jj%{$reset_color%} %{$fg_bold[white]%}''${info}%{$reset_color%}]"
        else
          bureau_git_prompt
        fi
      }
      bureau_env_prompt() {
        [[ -n $DIRENV_DIR ]] || return
        local label=direnv dir=''${''${DIRENV_DIR#-}:t}
        [[ -n $DEVENV_ROOT ]] && label=devenv
        echo "[%{$fg_bold[cyan]%}''${label}%{$reset_color%} ''${dir//\%/%%}]"
      }
      RPROMPT='$(nvm_prompt_info) $(bureau_env_prompt) $(bureau_vcs_prompt)'
    '';

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    sessionVariables = {
      EDITOR = "nano";
      BROWSER = "firefox";
    };

    shellAliases = {
      nrs = "nixos-rebuild switch --flake . --elevate run0";
      nrt = "nixos-rebuild test --flake . --elevate run0";
      nrb = "nixos-rebuild build --flake .";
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
    unzip
    _7zz
    unar
  ];
}
