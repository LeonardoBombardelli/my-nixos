{ pkgs, inputs, ... }:
{
  # Decrypted at activation into /run/agenix/ (root-only).
  # Recipients are listed in secrets/secrets.nix.
  age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  age.secrets = {
    restic-password.file = ../../secrets/restic-password.age;
    restic-repository.file = ../../secrets/restic-repository.age;
  };

  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
