---
name: nixos-maintenance
description: Safely modify and validate this NixOS flake; use when changing NixOS, Home Manager, host, hardware, or module configuration.
---

# NixOS maintenance

- Inspect `flake.nix`, the target host, and relevant module aggregators before editing.
- Follow existing module boundaries, naming, and formatting conventions.
- Keep machine-specific NVIDIA PCI IDs, filesystem UUIDs, and generated hardware settings host-local.
- Never read, print, or expose secret values.
- Prefer the smallest focused change and preserve unrelated working-copy changes.
- Validate with `nix flake check --no-build`, `sudo nixos-rebuild dry-build --flake .#haruspex`, and `jj diff --check`-style review.
- Do not use `nixos-rebuild switch` unless explicitly requested.
- Review `jj diff` and `jj status` before finishing.
