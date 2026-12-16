# Host `daedalus` (NixOS). Composes the feature aspects for this machine.
#
# Disk layout lives in _disk-config.nix (disko); it provides fileSystems.*.
{inputs, ...}: {
  flake.modules.nixos.daedalus = {pkgs, ...}: {
    imports =
      (with inputs.self.modules.nixos; [
        home-manager
        disko
        allow-unfree
        nix-settings
        nh
        locale
        timezone
        # Fallback: swap `secureboot` for `boot` (import exactly one).
        secureboot
        firmware
        network
        openssh
        netbird
        bluetooth
        audio
        upower
        logitech
        nvidia
        asus
        greetd
        hyprland
        mangowm
        gaming-desktop
        theming
        david
      ])
      ++ [
        # host-local hardware (import-tree ignores files prefixed with _)
        ./_disk-config.nix
        ./_nvidia.nix
      ];

    networking.hostName = "daedalus";
    netbird.managementUrl = "https://netbird.example.com"; # TODO: real domain
    # Display (Hyprland): this laptop's built-in panel (eDP-1, 1920x1080) at
    # scale 1. Host-specific, so it lives here and applies to every
    # home-manager user on this machine; other outputs keep Hyprland's default.
    home-manager.sharedModules = [
      {
        wayland.windowManager.hyprland.settings.monitor = {
          output = "eDP-1";
          mode = "preferred";
          position = "auto";
          scale = 1;
        };
      }
    ];
    # AMD CPU: load microcode updates (needs the firmware aspect).
    hardware.cpu.amd.updateMicrocode = true;
    system.stateVersion = "26.11";

    # Desktop/laptop boot tuning, kept here rather than in `boot` because it is
    # specific to this kind of machine. If more desktops or laptops appear, lift
    # it into a shared aspect (e.g. `boot-desktop`); servers keep the defaults.
    boot = {
      kernelPackages = pkgs.linuxPackages_zen;
      kernel.sysctl."vm.max_map_count" = 2147483642; # gaming
      supportedFilesystems = ["ntfs"];
      initrd.verbose = false;
      # Keep kernel/initrd text off the tuigreet TTY. Still in `journalctl -b`.
      # Level 0 still prints emergency messages, so a panic stays visible.
      consoleLogLevel = 0;
    };
  };
}
