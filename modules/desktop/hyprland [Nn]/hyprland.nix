# Hyprland (NixOS + Home-Manager).
{inputs, ...}: {
  flake.modules.nixos.hyprland = {pkgs, ...}: {
    imports = [inputs.hyprland.nixosModules.default];
    programs.hyprland = {
      enable = true;
      withUWSM = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    };
  };
  flake.modules.homeManager.hyprland.wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    # Lua is the preferred config language (hyprlang is deprecated since 0.55).
    configType = "lua";
    # uwsm owns the systemd session (withUWSM on the NixOS side). HM's
    # startup hook stops/starts hyprland-session.target, which is bound to
    # graphical-session.target; under uwsm that made Hyprland exit ~4s after
    # start. Session services (caelestia, polkit agent) ride uwsm's
    # graphical-session.target instead.
    systemd.enable = false;
    # Lua mode: plain options live under `config` (hl.config({...})).
    settings.config = {
      general = {
        layout = "scrolling";
        gaps_in = 2;
        gaps_out = 4;
        resize_on_border = true;
        # Int 0-4 (1 = top-left, clockwise); Lua also accepts true (= 1).
        resize_corner = 1;
      };
      # Hyprland's default too; explicit so it survives default changes.
      input.touchpad.disable_while_typing = true;
      decoration = {
        rounding = 20;
        rounding_power = 3;
      };
    };
  };
}
