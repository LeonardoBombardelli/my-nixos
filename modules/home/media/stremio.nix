{ pkgs, ... }:
{
  home.packages = [
    pkgs.ffmpeg-full

    (pkgs.symlinkJoin {
      name = "stremio-with-codecs";

      paths = [ pkgs.stremio-linux-shell ];

      nativeBuildInputs = [ pkgs.makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/stremio \
          --prefix LD_LIBRARY_PATH : "${pkgs.ffmpeg-full.lib}/lib"
      '';
    })
  ];
}
