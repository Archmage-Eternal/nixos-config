# SSH client (home-manager): GitHub access over port 443 (works through
# firewalls that block 22), a short-lived agent, and connection sharing.
# Key files are placed by hand for now; the sops-backed versions replace the
# IdentityFile paths later (TODO 24).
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
          IdentityFile = "${config.home.homeDirectory}/.ssh/github";
          IdentitiesOnly = true;
        };
      };
    };
    services.ssh-agent.enable = true;
  };
}
