# sops-nix secrets, in two aspects:
#  - nixos.sops: decrypts at activation into /run/secrets, using the machine's
#    own SSH host key (sops-nix converts it to an age key); the matching
#    public key is the recipient in .sops.yaml. Each feature declares its own
#    secrets next to its consumer, with `sopsFile = secrets/<user|host>.yaml`
#    (a file a machine cannot decrypt must not be declared on it).
#  - homeManager.sops: decrypts at login into $XDG_RUNTIME_DIR/secrets.d with
#    the user's age key; not used by any secret yet.
# Bootstrap + usage: docs/secrets.md.
{inputs, ...}: {
  # sshKeyPaths defaults to the ed25519 host key when `openssh` is imported;
  # a host without it fails the "no key source" assertion on purpose.
  flake.modules.nixos.sops.imports = [inputs.sops-nix.nixosModules.sops];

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

    # Fails `nix flake check` (and so the pre-commit hook) if a file in
    # secrets/ is not sops-encrypted, e.g. a plaintext key committed by mistake.
    checks.secrets-encrypted = pkgs.runCommand "secrets-encrypted" {} ''
      for f in ${inputs.self}/secrets/*.yaml; do
        if ! grep -q '^sops:' "$f" || ! grep -q 'ENC\[' "$f"; then
          echo "not sops-encrypted: $f" >&2
          exit 1
        fi
      done
      touch $out
    '';
  };
}
