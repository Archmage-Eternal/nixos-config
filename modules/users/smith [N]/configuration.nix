# User `smith` (NixOS): the administrator account for headless servers. No
# home-manager bundle (a lean one is TODO item 4). Login is by SSH key only (see
# the `openssh` aspect). sudo asks for a password: set one after install with
# `passwd smith` (from root, or via the console).
{
  flake.modules.nixos.smith = {
    users.users.smith = {
      isNormalUser = true;
      description = "smith";
      extraGroups = ["wheel"];
      # Admin key: daedalus ~/.ssh/hephaestus (fingerprint
      # SHA256:+qRhUAmzoT1IzLbwz+kLeOgVE6+Z2TQBcycmeu/e3LU).
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA4R7eQWaX1Z+lIUNaiFVCV+JuH2uzeH0HRczqgrmg3r david@daedalus -> hephaestus"
      ];
    };
    nix.settings.allowed-users = ["smith"];
  };
}
