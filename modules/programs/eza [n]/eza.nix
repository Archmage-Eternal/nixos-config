# eza, modern ls (home-manager). Bash integration adds the ls/ll/la/lt/lla
# aliases the legacy config had.
{
  flake.modules.homeManager.eza.programs.eza = {
    enable = true;
    enableBashIntegration = true;
  };
}
