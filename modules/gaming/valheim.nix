# Valheim dedicated server (NixOS). Same pattern as `palworld`: SteamCMD
# installs/updates the server (app 896660) at every start, steam-run provides
# the FHS. Reachable on NetBird (wt0) only. Needs `allow-unfree`.
#
# Settings are NOT in Nix: edit /var/lib/valheim/settings.env by hand (created
# with defaults and a random password on first start), then
# `sudo systemctl restart valheim`. Worlds: /var/lib/valheim/saves.
{inputs, ...}: {
  flake.modules.nixos.valheim = {
    lib,
    pkgs,
    ...
  }: let
    dir = "/var/lib/valheim";
    steamcmd = lib.getExe pkgs.steamcmd;
    steam-run = lib.getExe pkgs.steam-run;
    prepare = pkgs.writeShellScript "valheim-prepare" ''
      if [ ! -e ${dir}/settings.env ]; then
        pw=$(${pkgs.coreutils}/bin/tr -dc a-z0-9 < /dev/urandom | ${pkgs.coreutils}/bin/head -c 10)
        cat > ${dir}/settings.env <<EOF
      # Valheim server settings; restart the service after editing.
      # Password: at least 5 characters, must not appear in the name.
      VALHEIM_NAME=hephaestus
      VALHEIM_WORLD=Dedicated
      VALHEIM_PASSWORD=$pw
      EOF
      fi
    '';
    # Port 2456 is the game port, the server also uses 2457.
    start = pkgs.writeShellScript "valheim-start" ''
      cd ${dir}/server
      export LD_LIBRARY_PATH=${dir}/server/linux64:''${LD_LIBRARY_PATH:-}
      export SteamAppId=892970
      exec ./valheim_server.x86_64 -nographics -batchmode \
        -name "$VALHEIM_NAME" -world "$VALHEIM_WORLD" -password "$VALHEIM_PASSWORD" \
        -port 2456 -public 0 -savedir ${dir}/saves
    '';
  in {
    imports = [inputs.self.modules.nixos.steamcmd];

    users.users.valheim = {
      isSystemUser = true;
      group = "valheim";
      home = dir;
    };
    users.groups.valheim = {};

    systemd.services.valheim = {
      description = "Valheim dedicated server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];
      environment.HOME = dir;
      serviceConfig = {
        User = "valheim";
        Group = "valheim";
        StateDirectory = "valheim";
        WorkingDirectory = dir;
        ExecStartPre = [
          "${steamcmd} +force_install_dir ${dir}/server +login anonymous +app_update 896660 validate +quit"
          prepare
        ];
        # "-" so the first start works before prepare has written it.
        EnvironmentFile = "-${dir}/settings.env";
        ExecStart = "${steam-run} ${start}";
        Restart = "on-failure";
        RestartSec = 30;
        TimeoutStartSec = "30min";
        # SIGINT makes the server save the world before exiting.
        KillSignal = "SIGINT";
        TimeoutStopSec = "2min";
        NoNewPrivileges = true;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
      };
    };

    networking.firewall.interfaces.wt0.allowedUDPPortRanges = [
      {
        from = 2456;
        to = 2457;
      }
    ];
  };
}
