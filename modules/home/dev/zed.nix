{ pkgs, ... }:
{
  programs.zed-editor = {
    enable = true;
    defaultEditor = true;

    extensions = [
      "nix"
      "rust"
      "toml"
      "json"
      "python"
    ];

    extraPackages = with pkgs; [
      nixd
      nil
      rust-analyzer
      nixfmt
    ];

    userSettings = {
      features = {
        copilot = false;
      };
      telemetry = {
        metrics = false;
        errors = false;
      };

      format_on_save = "on";

      # Commit Mono's ligatures are off by default: ss01 = <= != ===, ss02 = arrows.
      buffer_font_features = {
        calt = true;
        ss01 = true;
        ss02 = true;
      };

      lsp = {
        nix = {
          binary = {
            path = "${pkgs.nixd}/bin/nixd";
          };
        };

        package-version-server = {
          binary = {
            path = "${pkgs.package-version-server}/bin/package-version-server";
          };
        };

        HTML = {
          formatter = "language_server";
        };

      };
    };
  };
}
