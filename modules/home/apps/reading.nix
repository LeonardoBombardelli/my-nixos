{ ... }:
{
  # Re-add `pkgs.calibre` once nixpkgs builds it again (see local_context/known-issues.md).
  home.packages = [ ];
}
