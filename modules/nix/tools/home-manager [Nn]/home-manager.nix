# Wires the home-manager NixOS module + shared HM settings once.
{inputs, ...}: {
  flake.modules.nixos.home-manager = {
    # Brings the `home-manager.*` NixOS options into existence.
    imports = [inputs.home-manager.nixosModules.home-manager];

    home-manager = {
      useUserPackages = true;
      useGlobalPkgs = true;
      backupFileExtension = "backup";
      # Without this, activation fails ("would be clobbered by backing up")
      # whenever a managed file (gtk.css, hyprland.lua, ...) is replaced by a
      # real file again while an older `.backup` exists. The newer backup wins.
      overwriteBackup = true;
    };
  };
}
