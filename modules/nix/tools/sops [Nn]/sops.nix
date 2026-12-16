# sops-nix secrets, in two aspects that share secrets/secrets.yaml:
#  - homeManager.sops: decrypts at login into $XDG_RUNTIME_DIR/secrets.d.
#  - nixos.sops: decrypts at activation into /run/secrets, using a per-host age
#    key generated on first activation (no sshd needed, so it also works on
#    the laptop). Its public key must be added to .sops.yaml.
# Features declare their own secrets next to their consumer. Bootstrap + usage:
# docs/secrets.md.
{inputs, ...}: {
  flake.modules.nixos.sops = {
    imports = [inputs.sops-nix.nixosModules.sops];
    sops = {
      age = {
        keyFile = "/var/lib/sops-nix/key.txt";
        generateKey = true;
      };
      defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
      # ponytail: the secrets file does not exist until docs/bootstrap.md step 1,
      # and without this the hosts (and `nix flake check`) fail to evaluate.
      # Cost: a missing file/key is caught at activation, not at eval. Remove
      # once secrets/secrets.yaml is committed.
      validateSopsFiles = false;
    };
  };

  flake.modules.homeManager.sops = {config, ...}: {
    imports = [inputs.sops-nix.homeManagerModules.sops];

    sops = {
      # Same path the sops CLI defaults to. Key must have no passphrase.
      age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
      # self-relative so this file can move without breaking the path.
      defaultSopsFile = inputs.self + "/secrets/secrets.yaml";
    };
  };

  # `sops` CLI lives in the dev shell: it only works inside this repo anyway
  # (it finds .sops.yaml relative to the file path).
  perSystem = {pkgs, ...}: {
    devshell.packages = [pkgs.sops];
  };
}
