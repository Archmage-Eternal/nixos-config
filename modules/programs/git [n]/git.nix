# git (home-manager). Tool only for now; identity, signing and the
# sops-backed SSH setup come with TODO 24.
{
  flake.modules.homeManager.git.programs.git.enable = true;
}
