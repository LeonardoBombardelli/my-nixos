{ ... }:
{
  programs.firefox = {
    enable = true;
    profiles = {
      default = {
        settings = {
          "network.trr.mode" = 3;
          "network.trr.uri" = "https://1.1.1.1/dns-query";
          "dom.security.https_only_mode" = true;
          "browser.safebrowsing.phishing.enabled" = true;
          "browser.safebrowsing.malware.enabled" = true;
          "network.dns.disablePrefetch" = true;
          "network.prefetch-next" = false;
          "extensions.pocket.enabled" = false;
        };
      };
    };
  };
}
