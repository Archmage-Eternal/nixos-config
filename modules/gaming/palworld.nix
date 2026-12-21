# Palworld dedicated server (NixOS). Runs the WINDOWS build under Wine (in a
# virtual X display), because mods (UE4SS) only support the Windows server.
# SteamCMD installs/updates it (app 2394010) into /var/lib/palworld/windows at
# every start. Reachable on NetBird (wt0) only; players need NetBird, since
# home is behind CGNAT. Needs `allow-unfree`.
#
# Settings, saves and mods are edited by hand under windows/Pal (config:
# Pal/Saved/Config/WindowsServer/PalWorldSettings.ini; UE4SS goes in
# Pal/Binaries/Win64); restart the service to apply.
{inputs, ...}: let
  port = 8211;
in {
  flake.modules.nixos.palworld = {
    lib,
    pkgs,
    ...
  }: let
    dir = "/var/lib/palworld";
    steamcmd = lib.getExe pkgs.steamcmd;
    wine = pkgs.wineWow64Packages.stable;
    start = pkgs.writeShellScript "palworld-start" ''
      cd ${dir}/windows
      exec ${lib.getExe pkgs.xvfb-run} -a ${wine}/bin/wine PalServer.exe \
        -port=${toString port} -publiclobby=false
    '';
  in {
    imports = [inputs.self.modules.nixos.steamcmd];

    users.users.palworld = {
      isSystemUser = true;
      group = "palworld";
      home = dir;
    };
    users.groups.palworld = {};

    systemd.services.palworld = {
      description = "Palworld dedicated server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];
      environment = {
        HOME = dir;
        WINEPREFIX = "${dir}/wine";
        WINEDEBUG = "-all";
        # No Mono/Gecko prompts; prefer a native dwmapi.dll, which is how
        # UE4SS hooks into the server.
        WINEDLLOVERRIDES = "mscoree,mshtml=;dwmapi=n,b";
      };
      serviceConfig = {
        User = "palworld";
        Group = "palworld";
        StateDirectory = "palworld";
        WorkingDirectory = dir;
        ExecStartPre = "${steamcmd} +@sSteamCmdForcePlatformType windows +force_install_dir ${dir}/windows +login anonymous +app_update 2394010 validate +quit";
        ExecStart = start;
        Restart = "on-failure";
        RestartSec = 30;
        # First start downloads ~10 GB and creates the Wine prefix.
        TimeoutStartSec = "30min";
        TimeoutStopSec = "2min";
        NoNewPrivileges = true;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };

    networking.firewall.interfaces.wt0.allowedUDPPorts = [port];
  };
}
