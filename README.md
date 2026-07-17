# My Personal NixOS

Idk what to say. I'm basing a lot of it on things I find online on a somewhat trial-and-error basis, so expect varying degrees of quality around every horrible commit I make here.

I'm also using [JJ](https://github.com/jj-vcs/jj) for version control on top of Git, so expect commit history to change from time to time, I guess?

Currently, I'm using it on two hosts, my notebook _haruspex_ and my PC _thaumaturge_. To build any of these two hosts on a NixOS machine, simply run 'sudo nixos-rebuild switch --flake path:.{$host}'.
