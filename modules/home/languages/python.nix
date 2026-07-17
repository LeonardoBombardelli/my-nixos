{ pkgs, ... }:
{
  programs.uv = {
    enable = true;

    settings = {
      python-preference = "only-system";
    };
  };

  home.packages = with pkgs; [
    python314
    python314Packages.pip
    ruff
    black
    marimo
  ];

  programs.zed-editor = {
    extensions = [
      "pyrefly"
    ];

    extraPackages = with pkgs; [
      basedpyright
      ruff
    ];

    userSettings = {
      languages = {
        Python = {
          language_servers = [
            "basedpyright"
            "ruff"
          ];
          formatter = {
            language_server = {
              name = "ruff";
            };
          };
          code_actions_on_format = {
            "source.organizeImports.ruff" = true;
          };
          format_on_save = "on";
          detect_venv = {
            name = [
              ".venv"
              "venv"
            ];
            directories = [ "." ];
          };
        };
      };
    };
  };
}
