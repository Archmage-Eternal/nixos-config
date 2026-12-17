# User `smith` (NixOS): the administrator account for headless servers. No
# home-manager bundle (a lean one is TODO item 4). Login is by SSH key only (see
# the `openssh` aspect). sudo uses the starting password below until changed.
{
  flake.modules.nixos.smith = {lib, ...}: {
    users.users.smith = {
      isNormalUser = true;
      description = "smith";
      extraGroups = ["wheel"];
      # Starting password (for sudo/console), applied only when the user is
      # first created. Hash made on daedalus with `mkpasswd -m yescrypt` and
      # committed as a file so it is never retyped. Change it with `passwd`
      # after the first login; this hash then no longer matters.
      initialHashedPassword = lib.removeSuffix "\n" (builtins.readFile ./initial-password.hash);
      # Admin key: daedalus ~/.ssh/hephaestus (fingerprint
      # SHA256:+qRhUAmzoT1IzLbwz+kLeOgVE6+Z2TQBcycmeu/e3LU).
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA4R7eQWaX1Z+lIUNaiFVCV+JuH2uzeH0HRczqgrmg3r david@daedalus -> hephaestus"
      ];
    };
    nix.settings.allowed-users = ["smith"];
  };
}
