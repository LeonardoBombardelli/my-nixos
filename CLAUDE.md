@AGENTS.md

## Claude Code

- Project settings live in `.claude/settings.json`: read-only Nix/jj checks are pre-approved; `nixos-rebuild switch`/`boot`/`test`, `doas`, `sudo`, and mutating `git` commands are denied.
- Edited `.nix` files are auto-formatted with `nixfmt` by a PostToolUse hook. A syntax error makes the hook fail and its message is shown to you; fix the file.
- Claude Code itself (settings, status line) is configured declaratively in `modules/home/dev/claude-code.nix`; `~/.claude/settings.json` is a read-only Home Manager symlink.
