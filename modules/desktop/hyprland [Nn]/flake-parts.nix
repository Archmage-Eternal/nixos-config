# hyprland input + binary cache (added once; only used when hyprland is).
{
  # Pinned to a release tag: hyprland.cachix.org has the tagged builds but not
  # every main-branch commit, so tracking main compiles Hyprland locally.
  flake-file.inputs.hyprland.url = "github:hyprwm/Hyprland/v0.57.2";

  flake.modules.nixos.hyprland.nix.settings = {
    substituters = ["https://hyprland.cachix.org"];
    trusted-substituters = ["https://hyprland.cachix.org"];
    trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
    ];
  };
}
