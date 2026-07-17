{ pkgs, ... }:
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Leonardo Bombardelli";
        email = "leonardo.b.bombardelli@gmail.com";
      };

      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "zed";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.jujutsu = {
    enable = true;

    settings = {
      user = {
        name = "Leonardo Bombardelli";
        email = "leonardo.b.bombardelli@gmail.com";
      };

      ui = {
        default-command = "log";
        diff.format = "color-words";
        paginate = "auto";
      };

      merge-tools.delta = {
        diff-expected-exit-codes = [
          0
          1
        ];
      };

      git.auto-local-bookmark = true;
    };
  };

  home.packages = with pkgs; [
    lazygit
    lazyjj
    delta

    tea
    github-cli
  ];
}
