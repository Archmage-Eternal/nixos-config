# Host `hephaestus` (NixOS): headless home server (planned: Immich, game
# servers). Minimal scaffold until the machine has an OS and known hardware.
#
# Disk layout is a placeholder in _disk-config.nix (disko).
{inputs, ...}: {
  flake.modules.nixos.hephaestus = {
    imports =
      (with inputs.self.modules.nixos; [
        disko
        allow-unfree
        nix-settings
        locale
        timezone
        boot
        firmware
        network
        openssh
        netbird
        # netbird-server: off for the first install; it needs its sops
        # secrets, which exist only after the host's age key is added
        # (docs/bootstrap.md). Re-enable in phase 3.
        # netbird-server
        immich
        gaming-server
        smith
      ])
      ++ [
        # host-local hardware (import-tree ignores files prefixed with _)
        ./_disk-config.nix
      ];

    networking.hostName = "hephaestus";
    # TODO: replace with the real public DNS name (docs/bootstrap.md step 3).
    # netbird-server.domain = "netbird.example.com"; # phase 3, with the import
    netbird.managementUrl = "https://netbird.example.com"; # same domain
    # TEMPORARY (TODO 25): trusts every NetBird peer, fine for dev-only access.
    # NetBird peers reach every local service (Immich, game servers, ...)
    # without per-port rules; only enrolled NetBird peers can use wt0.
    networking.firewall.trustedInterfaces = ["wt0"];
    # Network: NetworkManager (`network` aspect) for now, on Wi-Fi: no cable
    # where the machine sits yet. Connect once at the console with
    # `sudo nmtui`; the profile is saved on the machine, not in git. Wired
    # DHCP also just works once a cable is plugged in. Give it a fixed lease
    # on the router so its address, and any port forward to it, stays put.
    # Intel CPU: load microcode updates (needs the firmware aspect). NPU open.
    hardware.cpu.intel.updateMicrocode = true;
    # Must match the release this machine is first installed with.
    system.stateVersion = "26.11";
  };
}
