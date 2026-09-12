# My Personal NixOS

Idk what to say. I'm basing a lot of it on things I find online on a somewhat trial-and-error basis, so expect varying degrees of quality around every horrible commit I make here.

I'm also using [JJ](https://github.com/jj-vcs/jj) for version control on top of Git, so expect commit history to change from time to time, I guess?

Currently the flake defines one host, my notebook _haruspex_ (my PC _thaumaturge_ is not set up here yet). To build it on a NixOS machine, run `nixos-rebuild switch --flake .#haruspex --elevate run0` (the `nrs` alias). It builds as the user and only activates as root through `run0`, since root can't open a Git repo owned by another user (and `sudo` is disabled here). It expects a few personal JSON files in `/home/lbbombardelli/nixos-private` (the `private` flake input), and secrets are encrypted with [agenix](https://github.com/ryantm/agenix) to the host's SSH key.
