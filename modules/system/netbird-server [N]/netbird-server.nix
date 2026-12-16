# NetBird server (NixOS): management + signal + relay + STUN + embedded IdP in
# the single `netbird-combined` binary, behind Caddy (TLS, ACME) which also
# serves the dashboard.
#
# Why not services.netbird.server: that NixOS module needs an external OIDC
# provider (Keycloak/Authentik/...) and coturn. The combined server has its own
# IdP, so this runs one service and no extra identity stack. There is no NixOS
# module for it, hence the unit below; config keys verified against v0.80.0
# (`combined/config.yaml.example`, matches the pinned package).
#
# Needs: a public DNS name -> this host, TCP 80+443 and UDP 3478 (STUN)
# forwarded to it. Clients need UDP 51820 or relay via this server.
#
# Secrets (sops, `openssl rand -base64 32` each): netbird/auth-secret (relay),
# netbird/store-key (encrypts the DB), netbird/cookie-key (IdP sessions).
# First admin: open https://<domain>/ and the dashboard offers the setup page.
{
  flake.modules.nixos.netbird-server = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.netbird-server;
    ph = config.sops.placeholder;
    url = "https://${cfg.domain}";
    listen = "127.0.0.1:8081";
    # Dashboard SPA with the OIDC settings baked in (module from nixpkgs).
    dashboard = config.services.netbird.server.dashboard.finalDrv;
  in {
    options.netbird-server.domain = lib.mkOption {
      type = lib.types.str;
      description = "Public DNS name clients and the dashboard use.";
    };

    config = {
      sops.secrets = {
        "netbird/auth-secret" = {};
        "netbird/store-key" = {};
        "netbird/cookie-key" = {};
      };
      # Rendered root-only at activation; the unit loads it as a credential.
      sops.templates."netbird-server.yaml" = {
        restartUnits = ["netbird-server.service"];
        content = ''
          server:
            listenAddress: "${listen}"
            exposedAddress: "${url}:443"
            stunPorts: [3478]
            healthcheckAddress: "127.0.0.1:9000"
            metricsPort: 9090
            authSecret: "${ph."netbird/auth-secret"}"
            dataDir: "/var/lib/netbird-server"
            auth:
              issuer: "${url}/oauth2"
              signKeyRefreshEnabled: true
              sessionCookieEncryptionKey: "${ph."netbird/cookie-key"}"
              dashboardRedirectURIs:
                - "${url}/nb-auth"
                - "${url}/nb-silent-auth"
              cliRedirectURIs:
                - "http://localhost:53000/"
            reverseProxy:
              trustedHTTPProxies: ["127.0.0.1/32"]
              trustedPeers: ["127.0.0.1/32"]
            store:
              engine: "sqlite"
              encryptionKey: "${ph."netbird/store-key"}"
        '';
      };

      systemd.services.netbird-server = {
        description = "NetBird combined server";
        wantedBy = ["multi-user.target"];
        after = ["network-online.target"];
        wants = ["network-online.target"];
        # Without this, startup is FATAL when pkgs.netbird.io (GeoLite download)
        # is unreachable. Only used for country-based posture checks.
        environment.NB_DISABLE_GEOLOCATION = "true";
        serviceConfig = {
          ExecStart = "${lib.getExe' pkgs.netbird-combined "netbird-server"} --config %d/config";
          LoadCredential = "config:${config.sops.templates."netbird-server.yaml".path}";
          DynamicUser = true;
          StateDirectory = "netbird-server";
          Restart = "on-failure";
        };
      };

      services.netbird.server.dashboard = {
        enable = true; # no nginx: Caddy serves finalDrv
        managementServer = url;
        settings = {
          AUTH_AUTHORITY = "${url}/oauth2";
          AUTH_CLIENT_ID = "netbird-dashboard";
          AUTH_AUDIENCE = "netbird-dashboard";
          AUTH_SUPPORTED_SCOPES = "openid profile email groups";
          AUTH_REDIRECT_URI = "/nb-auth";
          AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";
          # Embedded IdP issues usable access tokens (upstream default).
          NETBIRD_TOKEN_SOURCE = "accessToken";
        };
      };

      services.caddy = {
        enable = true;
        virtualHosts.${cfg.domain}.extraConfig = ''
          @grpc header Content-Type application/grpc*
          reverse_proxy @grpc h2c://${listen}
          @backend path /relay* /ws-proxy/* /api/* /oauth2/*
          reverse_proxy @backend ${listen}
          root * ${dashboard}
          try_files {path} {path}.html {path}/ =404
          file_server
        '';
      };
      networking.firewall = {
        allowedTCPPorts = [80 443];
        allowedUDPPorts = [3478];
      };
    };
  };
}
