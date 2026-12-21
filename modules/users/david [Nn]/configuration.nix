# User `david` — NixOS side. Creates the system user and attaches the
# home-manager bundle. Home-manager itself is wired by nixos.home-manager,
# which the host imports.
{inputs, ...}: {
  flake.modules.nixos.david = {config, ...}: {
    imports = [inputs.self.modules.nixos.sops];

    # SSH private keys, decrypted at boot with daedalus' host key into
    # /run/secrets/ssh/*, readable by david only (`ssh` aspect points at them).
    sops.secrets = let
      sopsFile = inputs.self + "/secrets/david.yaml";
    in {
      # Login password hash, decrypted before user creation.
      password = {
        inherit sopsFile;
        neededForUsers = true;
      };
      "ssh/hephaestus" = {
        inherit sopsFile;
        owner = "david";
        mode = "0400";
      };
      "ssh/github" = {
        inherit sopsFile;
        owner = "david";
        mode = "0400";
      };
    };

    users.users.david = {
      isNormalUser = true;
      description = "david";
      extraGroups = ["networkmanager" "wheel"];
      hashedPasswordFile = config.sops.secrets.password.path;
      # Keys allowed to SSH in (sshd is key-only, see the `openssh` aspect).
      openssh.authorizedKeys.keys = [
        # hephaestus -> daedalus (smith -> david); private half is in sops.
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAzeYwGyWhNG03653yvH62VGeq0gysOL/WSgB7nd6vsQ hephaestus -> daedalus (smith -> david)"
      ];
    };

    nix.settings.allowed-users = ["david"];

    home-manager.users.david.imports = [inputs.self.modules.homeManager.david];
  };
}
