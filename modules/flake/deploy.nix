# Deployment tools in the dev shell (`nix develop`), pinned by flake.lock so a
# new machine is installed with the same nixos-anywhere every time:
#   nixos-anywhere --flake .#<host> --target-host root@<ip> -i <key>
# ssh-to-age turns a host's SSH key into the age key to add to .sops.yaml.
{
  perSystem = {pkgs, ...}: {
    devshell.packages = [pkgs.nixos-anywhere pkgs.ssh-to-age pkgs.age];
  };
}
