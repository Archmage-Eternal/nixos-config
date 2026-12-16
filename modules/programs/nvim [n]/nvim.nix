# Neovim (home-manager). Placeholder: stock nvim as the default editor until
# the real config is written (planned as a wrapper). Replace this aspect then.
{
  flake.modules.homeManager.nvim.programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
}
