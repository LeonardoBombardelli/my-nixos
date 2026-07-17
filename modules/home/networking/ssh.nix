{ pkgs, ... }:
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
        hostname = "ssh.kitty.dev.br";
        user = "bombardelli";
        port = 22;

        proxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";

        identityFile = "~/.ssh/id_nina_server";

        StrictHostKeyChecking = "accept-new";
      };
    };
  };

  programs.zsh.shellAliases = {
    ssh-nina-server = "ssh nina-server";
  };
}
