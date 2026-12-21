# Known SSH host keys for our own machines (NixOS, /etc/ssh/ssh_known_hosts),
# so connecting between them never asks "trust this host?". Public keys only.
# Names: NetBird FQDNs (hosted service) plus the short names.
# Source: /etc/ssh/ssh_host_ed25519_key.pub on each machine (reinstalling a
# host creates a new key: update it here and in .sops.yaml).
{
  flake.modules.nixos.known-hosts.programs.ssh.knownHosts = {
    daedalus = {
      hostNames = ["daedalus.netbird.cloud" "daedalus"];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKMF06koV/i/uGgeRyGZLvpEB53/bvVc5UwPOA8rCUcN";
    };
    hephaestus = {
      hostNames = ["hephaestus.netbird.cloud" "hephaestus"];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDNpDD9+15n9qC9S6aDMbw3sob89g1679EK+7DjKqNCP";
    };
  };
}
