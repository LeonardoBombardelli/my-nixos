{ pkgs, ... }:
{
  home.packages = with pkgs; [
    typst
    tinymist
  ];

  programs.zed-editor = {
    extensions = [
      "typst"
    ];

    userSettings = {
      languages = {
        Typst = {
          language_servers = [ "tinymist" ];
          format_on_save = "on";
          tab_size = 2;
          hard_tabs = false;
          show_inline_completions = true;
          inlay_hints = {
            enabled = true;
          };
        };
      };
    };
  };

  programs.zathura = {
    enable = true;
    options = {
      dbus-service = true;
      synctex-editor-command = "zeditor --reuse-window +%{line} %{input}";
    };
  };
}
