# Screenshot and screen-recording helpers (home-manager), compositor-agnostic
# (grim/slurp/wf-recorder work on Hyprland and mango). Each script is a small
# command with its tools on PATH; the keys live in the user's keybinds.nix.
#   screenshot <copy-area|save-area|save-screen>  -> ~/Pictures/Screenshots
#   record <toggle-area|toggle-screen|stop>       -> ~/Videos/Recordings
{
  flake.modules.homeManager.capture = {pkgs, ...}: {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "screenshot";
        runtimeInputs = with pkgs; [grim slurp wl-clipboard libnotify coreutils];
        text = builtins.readFile ./screenshot.sh;
      })
      (pkgs.writeShellApplication {
        name = "record";
        runtimeInputs = with pkgs; [wf-recorder slurp libnotify coreutils];
        text = builtins.readFile ./record.sh;
      })
    ];
  };
}
