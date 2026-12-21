# Palworld dedicated server (NixOS). No nixpkgs module exists, so this is a
# hand-written unit: SteamCMD installs/updates the server (app 2394010) into
# the state dir at every start, steam-run provides the FHS the binary expects.
# Reachable on NetBird (wt0) only; players need NetBird, since home is behind
# CGNAT. Needs `allow-unfree`. Data: /var/lib/palworld (saves under
# server/Pal/Saved).
{inputs, ...}: let
  port = 8211;
in {
  flake.modules.nixos.palworld = {
    lib,
    pkgs,
    ...
  }: let
    dir = "/var/lib/palworld";
    settings = pkgs.writeText "PalWorldSettings.ini" ''
      [/Script/Pal.PalGameWorldSettings]
      OptionSettings=(ServerName="hephaestus",ServerDescription="",ServerPlayerMaxNum=8,PublicPort=${toString port},RCONEnabled=False,RESTAPIEnabled=False,bShowPlayerList=True)
    '';
    steamcmd = lib.getExe pkgs.steamcmd;
    steam-run = lib.getExe pkgs.steam-run;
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
      environment.HOME = dir;
      serviceConfig = {
        User = "palworld";
        Group = "palworld";
        StateDirectory = "palworld";
        WorkingDirectory = dir;
        # Update, link steamclient.so (the server looks for it in
        # ~/.steam/sdk64), then write the settings file.
        ExecStartPre = [
          "${steamcmd} +force_install_dir ${dir}/server +login anonymous +app_update 2394010 validate +quit"
          (pkgs.writeShellScript "palworld-prepare" ''
            mkdir -p ${dir}/.steam/sdk64 ${dir}/server/Pal/Saved/Config/LinuxServer
            ln -sf ${dir}/server/linux64/steamclient.so ${dir}/.steam/sdk64/steamclient.so
            install -m 644 ${settings} ${dir}/server/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini
          '')
        ];
        ExecStart = "${steam-run} ${dir}/server/PalServer.sh -port=${toString port} -publiclobby=false";
        Restart = "on-failure";
        RestartSec = 30;
        # First start downloads ~10 GB.
        TimeoutStartSec = "30min";
        KillSignal = "SIGINT";
        NoNewPrivileges = true;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };

    networking.firewall.interfaces.wt0.allowedUDPPorts = [port];
  };
}
