# Gaming desktop bundle (NixOS + Home-Manager): the interactive gaming set.
# Composes the granular gaming aspects; a future `gaming-server` would compose
# a different subset (no launchers/overlays/HUDs). Hosts import the NixOS half,
# users import the HM half.
{inputs, ...}: {
  flake.modules.nixos.gaming-desktop.imports = with inputs.self.modules.nixos; [
    steam
    # millennium: its build fetches npm deps with bun, which fails behind a
    # TLS-intercepting proxy (TODO 15). Build it on a normal network.
    millennium
    gamemode
    gamescope
  ];

  flake.modules.homeManager.gaming-desktop.imports = with inputs.self.modules.homeManager; [
    steam
    mangohud
    wine
    prismlauncher
    protonhax
    memory-scanners
  ];
}
