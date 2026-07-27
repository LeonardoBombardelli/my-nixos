---
description: Check the NixOS flake and report validation results
agent: build
---

Validate the current NixOS configuration for `$ARGUMENTS`.

If no host is supplied, use `haruspex`. Run:

1. `nix flake check --no-build`
2. `sudo nixos-rebuild dry-build --flake .#$ARGUMENTS`
3. `jj diff --stat`
4. `jj status`

Do not run `nixos-rebuild switch`. Report the exact command and result for each check. If a command needs approval or cannot run, stop and explain the blocker.
