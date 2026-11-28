# NixOS Configuration

This repository is a flake-based NixOS and Home Manager configuration for multiple hosts on `x86_64-linux`: `haruspex` (notebook, in use) and `thaumaturge` (desktop PC, planned; see `local_context/thaumaturge.md`). Version control is handled by `jj` on top of Git (colocated).

Detailed, machine-specific documentation lives in `local_context/` (gitignored). Start at `local_context/index.md` and read only the file relevant to the task.

## Workflow

- Read `flake.nix`, the target host configuration, and relevant module aggregators before editing.
- Preserve the existing feature-oriented module structure; register new modules in their category's aggregator (`default.nix`).
- Keep host-specific hardware and filesystem settings in the host configuration. Hardware-specific modules go in a group (e.g. `modules/system/laptop/`) imported from the host; Home Manager follows the system via `osConfig` checks or `my.*` options set in `hosts/<host>/home.nix`.
- Preserve unrelated working-copy changes and inspect new files before editing.
- Prefer the smallest focused change.
- Only add code comments that explain something unintuitive (e.g. why a non-obvious value or ordering is needed) or a step that must be done manually (e.g. a command to run after editing). Don't comment what the code already says.
- Use `jj` for version control. Do not run mutating `git` commands; they desync `jj`'s view of the working copy.
- Use `doas`, not `sudo` (sudo is disabled on this system). Nothing in the validation flow needs root.
- Do not run `nixos-rebuild switch`/`boot`/`test` unless explicitly requested.
- After a significant change, update the relevant `local_context/` files (see "Documentation maintenance" in `local_context/workflow.md`).

## Secrets and private context

- Runtime secrets are managed with agenix: encrypted `secrets/*.age` files (tracked) with recipients in `secrets/secrets.nix`, decrypted at activation into `/run/agenix/`. Editing one needs root: `doas agenix -e <name>.age -i /etc/ssh/ssh_host_ed25519_key` (run in `secrets/`).
- Non-secret personal values (email, city, SSH host) live outside the repo in `/home/lbbombardelli/nixos-private/*.json`, consumed through the `private` flake input (`"${inputs.private}/<file>.json"`). After editing them, run `nix flake update private`.
- `local_context/` is gitignored project documentation; agents may read it.
- Never print secret values, copy them into tracked files, or commit plaintext secrets or `local_context/`.

## Validation

New files are only visible to Nix after `jj` snapshots them (any `jj` command, e.g. `jj status`), because jj then updates the Git index.

Run the narrowest relevant checks (e.g. `nix-instantiate --parse <file>`), followed by:

- `nix flake check --no-build`
- `nixos-rebuild dry-build --flake .#haruspex` (and every other host defined in `flake.nix`)
- `jj diff --stat`
- `jj status`

Report any check that cannot run and why. Review the final diff before finishing.

## Important Paths

- `flake.nix`: flake inputs and `mkHost`; one `nixosConfigurations.<host> = mkHost "<host>";` line per host.
- `hosts/<host>/`: per-host `configuration.nix` (system), `home.nix` (Home Manager: `home.stateVersion`, `my.*` options) and generated `hardware-configuration.nix`.
- `modules/system/laptop/`: notebook-only system modules, imported only by notebook hosts.
- `modules/system/`: NixOS system modules.
- `modules/home/`: Home Manager modules.
- `assets/`: wallpaper used by Stylix.
- `secrets/`: agenix-encrypted secrets (`*.age`) and their recipients (`secrets.nix`); anything else there is gitignored.
- `local_context/`: gitignored project documentation (architecture, decisions, known issues, workflow).
- `.claude/`, `CLAUDE.md`: Claude Code project settings and instructions.
- `.jj/`: Jujutsu repository state on top of Git.
