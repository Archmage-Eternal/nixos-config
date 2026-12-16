# Millennium: Steam client mod, from nixpkgs (`pkgs.millennium`, 64-bit
# SteamRT3 client only, which is what current Steam runs). nixpkgs ships only
# the libraries, so this wraps Steam the way upstream's old Nix package did:
# on every Steam start, point the libXtst.so.6 that the client and
# steamwebhelper dlopen at Millennium's bootstrap. Import alongside `steam`.
{
  flake.modules.nixos.millennium = {pkgs, ...}: let
    lib = "${pkgs.millennium}/lib";
    steamDir = "$HOME/.local/share/Steam";
  in {
    programs.steam.package = pkgs.steam.override (prev: {
      extraProfile =
        (prev.extraProfile or "")
        + ''
          mkdir -p "${steamDir}/steamrt64" "${steamDir}/ubuntu12_64"
          ln -sf ${lib}/libmillennium_bootstrap_x64.so "${steamDir}/steamrt64/libXtst.so.6"
          ln -sf ${lib}/libmillennium_bootstrap_hhx64.so "${steamDir}/ubuntu12_64/libXtst.so.6"
        '';
    });
  };
}
