{ ... }:
{
  programs.alacritty = {
    enable = true;
    # Shift+Enter inserts a newline in Claude Code instead of submitting.
    settings.keyboard.bindings = [
      {
        key = "Return";
        mods = "Shift";
        chars = builtins.fromJSON ''"\u001b\r"'';
      }
    ];
  };
}
