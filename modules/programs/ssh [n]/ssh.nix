# SSH client (home-manager): GitHub access over port 443 (works through
# firewalls that block 22), a short-lived agent, and connection sharing.
# Private keys come from sops (secrets/david.yaml, declared in the david user
# aspect, NixOS side) and appear under /run/secrets/ssh/ after boot.
{
  flake.modules.homeManager.ssh = {config, ...}: {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          AddKeysToAgent = "1h";
          ControlMaster = "auto";
          ControlPath = "${config.home.homeDirectory}/.ssh/control-%r@%h:%p";
          ControlPersist = "10m";
        };
        "github.com" = {
          Hostname = "ssh.github.com";
          Port = 443;
          User = "git";
          IdentityFile = "/run/secrets/ssh/github";
          IdentitiesOnly = true;
        };
        "hephaestus" = {
          Hostname = "hephaestus.netbird.cloud";
          User = "smith";
          IdentityFile = "/run/secrets/ssh/hephaestus";
          IdentitiesOnly = true;
        };
      };
    };
    services.ssh-agent.enable = true;
  };
}
