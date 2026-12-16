# User `david` — NixOS side. Creates the system user and attaches the
# home-manager bundle. Home-manager itself is wired by nixos.home-manager,
# which the host imports.
{inputs, ...}: {
  flake.modules.nixos.david = {
    users.users.david = {
      isNormalUser = true;
      description = "david";
      extraGroups = ["networkmanager" "wheel"];
      # Keys allowed to SSH in (sshd is key-only, see the `openssh` aspect).
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBAHvpvz7BIYY2pHtX0wfdqe60Q40QKHel8E+qA8v7RE davidlobo.dev@gmail.com"
      ];
    };

    nix.settings.allowed-users = ["david"];

    home-manager.users.david.imports = [inputs.self.modules.homeManager.david];
  };
}
