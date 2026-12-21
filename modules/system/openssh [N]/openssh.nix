# OpenSSH server (NixOS): key-only login, no root login. Opens port 22 in the
# firewall (the module default). Authorised keys belong to the user aspects.
{
  flake.modules.nixos.openssh = {pkgs, ...}: {
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
    # Terminfo for the terminals we SSH in from (TERM=xterm-ghostty), so
    # clear, nvim etc. work in the session.
    environment.systemPackages = [pkgs.ghostty.terminfo];
  };
}
