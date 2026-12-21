# git (home-manager). Identity only for now; signing and the sops-backed SSH
# setup come with TODO 24. The config file is a read-only store link, so
# `git config --global` fails by design: change settings here.
{
  flake.modules.homeManager.git.programs.git = {
    enable = true;
    settings.user = {
      name = "David";
      email = "davidlobo.dev@gmail.com";
    };
  };
}
