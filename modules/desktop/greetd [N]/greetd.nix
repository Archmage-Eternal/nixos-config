# Login manager (NixOS): greetd + tuigreet. Sessions come from the system
# session files (stock menu); no autologin. The greeter runs as the
# unprivileged `greeter` user that the greetd module provides by default.
{
  flake.modules.nixos.greetd = {
    config,
    pkgs,
    ...
  }: let
    # Exactly this system's session files. Without --sessions tuigreet scans
    # its default data dirs, which listed every Hyprland entry twice.
    # Plain `hyprland.desktop` is hidden: uwsm owns the session (it starts
    # graphical-session.target, which caelestia/polkit need). Hidden here only;
    # the uwsm entry still finds hyprland.desktop by ID via XDG_DATA_DIRS.
    sessions = pkgs.runCommand "tuigreet-sessions" {} ''
      mkdir $out
      for f in ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions/*; do
        [ "$(basename "$f")" = hyprland.desktop ] || ln -s "$f" $out/
      done
    '';
  in {
    services.greetd = {
      enable = true;
      # tuigreet is a TUI: keeps systemd unit output off its TTY.
      useTextGreeter = true;
      settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${sessions}";
    };
  };
}
