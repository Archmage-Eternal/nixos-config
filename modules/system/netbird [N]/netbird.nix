# NetBird client (NixOS) for the self-hosted NetBird server (`netbird-server`).
# Interface `wt0`, WireGuard port 51820/udp (opened by the module).
#
# Two enrolment modes:
#  - manual (default): `sudo netbird up --management-url <url>`, then log in
#    through the browser flow it prints (the embedded IdP of the server).
#  - `netbird.autoAuth = true`: a setup key is read from the sops secret
#    `netbird/<hostname>` and passed to `netbird up` on first start.
#
# Setup-key lifecycle (verified against netbird 0.80.0 source, not assumed):
#  - The nixpkgs `netbird-login` unit runs `netbird up` only while the daemon
#    reports NeedsLogin. After registration the peer's identity lives in
#    /var/lib/netbird, so the key is never read again. A key expiring or being
#    used up does not remove a peer.
#  - Use ONE key per host: type "one-off" (single use), short expiry (1 day is
#    the shortest the dashboard offers; revoke it after enrolment), NOT
#    ephemeral (ephemeral peers are deleted by the server when offline, wrong
#    for a laptop or server).
#  - Create it in the dashboard: Setup Keys -> Create. Put it in the secrets
#    file as `netbird: { <hostname>: <key> }`, rebuild.
#  - Re-enrol (state wiped, peer deleted): new key, replace the secret, rebuild.
#    The old secret left in sops after enrolment is dead; replace it only then.
#  - Management URL reaches `netbird up` via NB_MANAGEMENT_URL (the CLI maps
#    every flag to an NB_* env var).
{inputs, ...}: {
  flake.modules.nixos.netbird = {
    config,
    lib,
    ...
  }: let
    cfg = config.netbird;
  in {
    imports = [inputs.self.modules.nixos.sops];

    options.netbird = {
      managementUrl = lib.mkOption {
        type = lib.types.str;
        # NetBird's hosted service (what the client uses when given no URL).
        # Our own server (aspect `netbird-server`) is for later: home is behind
        # CGNAT, so it needs a VPS.
        default = "https://api.netbird.io";
        example = "https://netbird.example.org";
        description = "https URL of the NetBird management server.";
      };
      autoAuth = lib.mkEnableOption ''
        setup-key enrolment from the sops secret `netbird/<hostname>`. Enable
        only once that secret exists (the build fails on a missing secret)'';
    };

    config = {
      services.netbird = {
        enable = true;
        clients.default.login = lib.mkIf cfg.autoAuth {
          enable = true;
          setupKeyFile = config.sops.secrets."netbird/${config.networking.hostName}".path;
        };
      };
      systemd.services.netbird-login.environment.NB_MANAGEMENT_URL = lib.mkIf cfg.autoAuth cfg.managementUrl;
      sops.secrets."netbird/${config.networking.hostName}" = lib.mkIf cfg.autoAuth {};
    };
  };
}
