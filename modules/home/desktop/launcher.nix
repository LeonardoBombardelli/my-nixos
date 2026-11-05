{ ... }:
{
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        width = 45;
        terminal = "alacritty -e";
        show-actions = true;
        fields = "filename,name,generic,keywords,comment,categories,exec";
      };
      border = {
        width = 2;
        radius = 10;
      };
    };
  };
}
