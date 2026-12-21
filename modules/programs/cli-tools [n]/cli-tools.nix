# CLI tools (home-manager): modern replacements for the classic Unix tools,
# plus a few utilities. eza has its own aspect.
{
  flake.modules.homeManager.cli-tools = {pkgs, ...}: {
    programs = {
      atuin = {
        enable = true;
        enableBashIntegration = true;
        enableNushellIntegration = true;
      };
      bat = {
        enable = true;
        config.pager = "less -FR";
        extraPackages = with pkgs.bat-extras; [batman batpipe batgrep];
      };
      btop = {
        enable = true;
        settings.update_ms = 500;
      };
      fd.enable = true;
      # atuin owns Ctrl-R (history); fzf keeps Ctrl-T and Alt-C.
      fzf = {
        enable = true;
        historyWidget.command = "";
      };
      jq.enable = true;
      jqp.enable = true;
      micro.enable = true;
      ripgrep.enable = true;
      ripgrep-all.enable = true;
      tealdeer = {
        enable = true;
        settings.display.use_pager = true;
        settings.updates.auto_update = true;
      };
      yazi = {
        enable = true;
        enableBashIntegration = true;
        enableNushellIntegration = true;
        shellWrapperName = "y";
        settings = {
          log.enabled = false;
          mgr = {
            show_hidden = false;
            sort_by = "natural";
            sort_dir_first = true;
            show_symlink = true;
            linemode = "none";
          };
          preview = {
            wrap = "yes";
            image_filter = "triangle";
          };
        };
      };
      zoxide = {
        enable = true;
        enableBashIntegration = true;
        enableNushellIntegration = true;
        options = ["--cmd" "cd"];
      };
    };
    home.packages = with pkgs; [
      aria2
      dysk
      file
      killall
      nvtopPackages.full
      ouch
      trash-cli
      wavemon
    ];
  };
}
