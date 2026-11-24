# Immich photo/video server (NixOS). Postgres and redis come with the service.
# Data lives in /var/lib/immich (`services.immich.mediaLocation`).
# Networking is left at defaults (localhost:2283, firewall closed) until the
# tailscale setup is decided; then set `services.immich.host` and the firewall.
{
  flake.modules.nixos.immich.services.immich.enable = true;
}
