# User `smith` (NixOS): the administrator account for headless servers. No
# home-manager bundle (a lean one is TODO item 4). Login is by SSH key only (see
# the `openssh` aspect). sudo uses the sops-managed password.
{inputs, ...}: {
  flake.modules.nixos.smith = {config, ...}: {
    imports = [inputs.self.modules.nixos.sops];

    # hephaestus -> daedalus login key, decrypted at boot with hephaestus'
    # host key; readable by smith only.
    sops.secrets."ssh/daedalus" = {
      sopsFile = inputs.self + "/secrets/smith.yaml";
      owner = "smith";
      mode = "0400";
    };
    # Login password hash, decrypted before user creation (neededForUsers).
    sops.secrets.password = {
      sopsFile = inputs.self + "/secrets/smith.yaml";
      neededForUsers = true;
    };
    programs.ssh.extraConfig = ''
      Host daedalus
        Hostname daedalus.netbird.cloud
        User david
        IdentityFile /run/secrets/ssh/daedalus
        IdentitiesOnly yes
    '';

    users.users.smith = {
      isNormalUser = true;
      description = "smith";
      extraGroups = ["wheel"];
      hashedPasswordFile = config.sops.secrets.password.path;
      # Admin key: daedalus ~/.ssh/hephaestus (fingerprint
      # SHA256:+qRhUAmzoT1IzLbwz+kLeOgVE6+Z2TQBcycmeu/e3LU).
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA4R7eQWaX1Z+lIUNaiFVCV+JuH2uzeH0HRczqgrmg3r david@daedalus -> hephaestus"
      ];
    };
    nix.settings.allowed-users = ["smith"];
  };
}
