{ config, pkgs, ... }:
{
  programs.claude-code = {
    enable = true;
    settings = {
      theme = "auto";
      statusLine = {
        type = "command";
        command = "${pkgs.python3}/bin/python3 ${./claude-code-statusline.py}";
      };
    };
  };

  home.file."${config.programs.claude-code.configDir}/settings.json".force = true;

  home.packages = with pkgs; [
    jq
    nixfmt
  ];
}
