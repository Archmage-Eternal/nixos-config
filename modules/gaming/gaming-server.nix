# Gaming server bundle (NixOS): what a headless game-hosting machine needs:
# SteamCMD plus the per-game servers. The desktop counterpart is
# `gaming-desktop`.
{inputs, ...}: {
  flake.modules.nixos.gaming-server.imports = with inputs.self.modules.nixos; [
    steamcmd
    palworld
    valheim
    vrising
  ];
}
