# NixOS Configuration

This repository is a flake-based NixOS and Home Manager configuration for the `haruspex` host on `x86_64-linux`. Version control is handled by `jj` on top of Git.

## Workflow

- Read `flake.nix`, the target host configuration, and relevant module aggregators before editing.
- Preserve the existing feature-oriented module structure.
- Keep host-specific hardware and filesystem settings in the host configuration.
- Treat `secrets/` and `local_context/` as private; never expose or commit their contents.
- Preserve unrelated working-copy changes and inspect new files before editing.
- Prefer the smallest focused change.
- Do not run `nixos-rebuild switch` unless explicitly requested.

## Validation

Run the narrowest relevant checks, followed by:

- `nix flake check --no-build`
- `sudo nixos-rebuild dry-build --flake .#haruspex`
- `jj diff --stat`
- `jj status`

Report any check that cannot run and why. Review the final diff before finishing.

## Important Paths

- `flake.nix`: flake inputs and the `haruspex` system entry point.
- `hosts/haruspex/`: host and generated hardware configuration.
- `modules/system/`: NixOS system modules.
- `modules/home/`: Home Manager modules.
- `local_context/`: ignored, machine-specific notes and decisions.
- `.opencode/`: project-specific OpenCode workflows.
- `.jj/`: Jujutsu repository state on top of Git.
