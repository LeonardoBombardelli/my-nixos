{ pkgs, ... }:
{
  home.packages = with pkgs; [
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
  ];

  home.sessionVariables = {
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };

  programs.cargo = {
    enable = true;

    settings = {
      net.git-fetch-with-cli = true;
    };
  };

  programs.zed-editor = {
    extraPackages = with pkgs; [
      rust-analyzer
      clippy
      rustfmt
    ];

    userSettings = {
      languages = {
        Rust = {
          language_servers = [ "rust-analyzer" ];

          inlay_hints = {
            enabled = true;
            show_value_names = true;
            show_parameter_names = true;
            show_other_hints = true;
          };
        };
      };

      lsp = {
        rust-analyzer = {
          binary = {
            path = "rust-analyzer";
          };
          settings = {
            check = {
              command = "clippy";
              features = "all";
            };
            cargo = {
              features = "all";
              allTargets = true;
            };
            diagnostics = {
              enable = true;
            };
          };
        };
      };
    };
  };
}
