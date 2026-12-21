# Host `hephaestus` (NixOS): headless home server (planned: Immich, game
# servers). Installed with nixos-anywhere (docs/bootstrap.md).
#
# Disk layout lives in _disk-config.nix (disko).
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
        known-hosts
        netbird
        # netbird-server: not used. This machine is a client of NetBird's
        # hosted service; a self-hosted server needs a public IPv4 address
        # (home is behind CGNAT), e.g. a VPS. See docs/bootstrap.md.
        immich
        gaming-server
        smith
      ])
      ++ [
        # host-local hardware (import-tree ignores files prefixed with _)
        ./_disk-config.nix
      ];

    networking.hostName = "hephaestus";
    # Needed to pull and work on this flake on the machine itself.
    programs.git.enable = true;
    # Stock nvim as the editor (also for sudoedit); smith has no home-manager.
    programs.neovim = {
      enable = true;
      defaultEditor = true;
    };
    # Firewall: SSH only over NetBird (wt0), nothing open on Wi-Fi/LAN. If
    # NetBird is down, use the machine's keyboard and screen. Services add
    # their own per-port rules on wt0 as they arrive (Immich, game servers);
    # who may reach them is decided by NetBird access policies (TODO 25).
    services.openssh.openFirewall = false;
    networking.firewall.interfaces.wt0.allowedTCPPorts = [22];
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
