# The actual mod+key -> action list for `david`. One file, this user's data.
{
  flake.modules.homeManager.david = {
    lib,
    pkgs,
    ...
  }: let
    playerctl = lib.getExe pkgs.playerctl;
  in {
    keybinds.actions = {
      # Session
      "SUPER, Q" = {action = "closeWindow";};
      "SUPER SHIFT, Q" = {run = "uwsm stop";};
      "SUPER CTRL, L" = {run = "loginctl lock-session";};

      "SUPER, Return" = {app = "terminal";};
      "SUPER, B" = {app = "browser";};
      "SUPER, D" = {app = "launcher";};

      # Focus — vim hjkl
      "SUPER, H" = {
        action = "focusDirection";
        dir = "l";
      };
      "SUPER, J" = {
        action = "focusDirection";
        dir = "d";
      };
      "SUPER, K" = {
        action = "focusDirection";
        dir = "u";
      };
      "SUPER, L" = {
        action = "focusDirection";
        dir = "r";
      };

      # Move windows
      "SUPER SHIFT, H" = {
        action = "moveWindowDirection";
        dir = "l";
      };
      "SUPER SHIFT, J" = {
        action = "moveWindowDirection";
        dir = "d";
      };
      "SUPER SHIFT, K" = {
        action = "moveWindowDirection";
        dir = "u";
      };
      "SUPER SHIFT, L" = {
        action = "moveWindowDirection";
        dir = "r";
      };

      # Workspaces
      "SUPER CTRL, K" = {
        action = "workspaceRelative";
        delta = -1;
      };
      "SUPER CTRL, J" = {
        action = "workspaceRelative";
        delta = 1;
      };
      "SUPER CTRL SHIFT, K" = {
        action = "moveToWorkspaceRelative";
        delta = -1;
      };
      "SUPER CTRL SHIFT, J" = {
        action = "moveToWorkspaceRelative";
        delta = 1;
      };

      # Window state
      "SUPER, M" = {action = "toggleFullscreen";};
      "SUPER, F" = {action = "toggleFloating";};
      "SUPER, Space" = {action = "toggleFullscreen";};
      "SUPER ALT, Space" = {action = "toggleMaximize";};

      # Scrolling layout
      "SUPER, W" = {action = "cycleColumnWidth";};
      "SUPER ALT, H" = {
        action = "consumeOrExpel";
        dir = "l";
      };
      "SUPER ALT, L" = {
        action = "consumeOrExpel";
        dir = "r";
      };

      # Mouse
      "SUPER, mouse:272" = {action = "dragWindow";};
      "SUPER, mouse:273" = {action = "resizeWindow";};

      # Volume / media (no modifier)
      ", XF86AudioRaiseVolume" = {run = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";};
      ", XF86AudioLowerVolume" = {run = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";};
      ", XF86AudioMute" = {run = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";};
      ", XF86AudioPrev" = {run = "${playerctl} previous";};
      ", XF86AudioPlay" = {run = "${playerctl} play-pause";};
      ", XF86AudioNext" = {run = "${playerctl} next";};

      # Screenshots and recording (`capture` aspect)
      ", Print" = {run = "screenshot copy-area";};
      "SHIFT, Print" = {run = "screenshot save-area";};
      "CTRL, Print" = {run = "screenshot save-screen";};
      "SUPER, Print" = {run = "record toggle-area";};
      "SUPER SHIFT, Print" = {run = "record toggle-screen";};
      "SUPER CTRL, Print" = {run = "record stop";};
    };
  };
}
