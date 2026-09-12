{ pkgs, inputs, ... }:
let
  ninaServerID = (builtins.fromJSON (builtins.readFile "${inputs.private}/ssh.json")).ninaServer;
in
{
  home.packages = with pkgs; [
    cloudflared
  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "*" = {
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
      };

      "nina-server" = {
        hostname = ninaServerID.hostname;
        user = ninaServerID.user;
        port = ninaServerID.port;

        proxyCommand = "cloudflared access ssh --hostname %h";

        identityFile = ninaServerID.identityFilePath;

        StrictHostKeyChecking = "accept-new";
      };
    };
  };

  programs.zsh.shellAliases = {
    ssh-nina-server = "ssh nina-server";
  };
}
