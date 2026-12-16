# Calibre e-book library manager (home-manager). Package only; the library
# location and preferences are set in the app on first run.
{
  flake.modules.homeManager.calibre = {pkgs, ...}: {
    home.packages = [pkgs.calibre];
  };
}
