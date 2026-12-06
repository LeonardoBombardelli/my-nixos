{ config, inputs, ... }:

let
  emailSecrets = builtins.fromJSON (builtins.readFile "${inputs.private}/email.json");

  personal = emailSecrets.personal;

in
{
  programs.thunderbird = {
    enable = true;
    profiles.${config.home.username} = {
      isDefault = true;
    };
  };

  accounts.email.accounts = {
    "personal" = {
      primary = true;

      realName = personal.realName;
      address = personal.address;

      flavor = "gmail.com";

      thunderbird.settings = id: {
        "mail.server.server_${id}.authMethod" = 10;
        "mail.smtpserver.smtp_${id}.authMethod" = 10;
      };

      thunderbird.enable = true;
      thunderbird.profiles = [ config.home.username ];
    };
  };
}
