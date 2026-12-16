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
    # Lua mode: plain options live under `config` (hl.config({...})).
    settings.config.general.layout = "scrolling";
  };
}
