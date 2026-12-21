# V Rising dedicated server (NixOS). The server is Windows-only, so SteamCMD
# fetches the Windows build (app 1829350) at every start and it runs under
# Wine inside a virtual X display (xvfb-run). Reachable on NetBird (wt0) only.
# Needs `allow-unfree`.
#
# Settings are NOT in Nix: on first start the default ServerHostSettings.json
# and ServerGameSettings.json are copied to /var/lib/vrising/data/Settings.
# Edit those by hand, then `sudo systemctl restart vrising`. Saves:
# /var/lib/vrising/data/Saves. Log: /var/lib/vrising/data/server.log.
{inputs, ...}: {
  flake.modules.nixos.vrising = {
    lib,
    pkgs,
    ...
  }: let
    dir = "/var/lib/vrising";
    steamcmd = lib.getExe pkgs.steamcmd;
    wine = pkgs.wineWow64Packages.stable;
    prepare = pkgs.writeShellScript "vrising-prepare" ''
      mkdir -p ${dir}/data/Settings
      for f in ServerHostSettings.json ServerGameSettings.json; do
        [ -e ${dir}/data/Settings/$f ] || \
          cp ${dir}/server/VRisingServer_Data/StreamingAssets/Settings/$f ${dir}/data/Settings/$f
      done
    '';
    # Z: is Wine's view of the Linux root.
    start = pkgs.writeShellScript "vrising-start" ''
      cd ${dir}/server
      exec ${lib.getExe pkgs.xvfb-run} -a ${wine}/bin/wine VRisingServer.exe \
        -persistentDataPath 'Z:${dir}/data' -logFile 'Z:${dir}/data/server.log'
    '';
  in {
    imports = [inputs.self.modules.nixos.steamcmd];

    users.users.vrising = {
      isSystemUser = true;
      group = "vrising";
      home = dir;
    };
    users.groups.vrising = {};

    systemd.services.vrising = {
      description = "V Rising dedicated server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];
      environment = {
        HOME = dir;
        WINEPREFIX = "${dir}/wine";
        WINEDEBUG = "-all";
        # Skip the Mono/Gecko install prompts; the server needs neither.
        WINEDLLOVERRIDES = "mscoree,mshtml=";
      };
      serviceConfig = {
        User = "vrising";
        Group = "vrising";
        StateDirectory = "vrising";
        WorkingDirectory = dir;
        ExecStartPre = [
          "${steamcmd} +@sSteamCmdForcePlatformType windows +force_install_dir ${dir}/server +login anonymous +app_update 1829350 validate +quit"
          prepare
        ];
        ExecStart = start;
        Restart = "on-failure";
        RestartSec = 30;
        TimeoutStartSec = "30min";
        TimeoutStopSec = "2min";
        NoNewPrivileges = true;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };

    # 9876 game, 9877 query (ServerHostSettings.json defaults).
    networking.firewall.interfaces.wt0.allowedUDPPortRanges = [
      {
        from = 9876;
        to = 9877;
      }
    ];
  };
}
