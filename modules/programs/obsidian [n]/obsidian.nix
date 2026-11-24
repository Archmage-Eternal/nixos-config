# Obsidian note-taking (home-manager), one declarative zettelkasten vault.
# Obsidian is unfree (host needs `allow-unfree`). Stylix themes it via
# `stylix.targets.obsidian.vaultNames` (set in the theming aspect).
#
# Config files under <vault>/.obsidian are read-only store symlinks, so
# settings changed in the Obsidian UI do not persist: change them here.
# Plugins are installed by listing packages below. Obsidian may still show
# its "turn on community plugins" prompt on first open.
{
  flake.modules.homeManager.obsidian = {
    programs.obsidian = {
      enable = true;

      # Shared by every vault (a vault's own `settings.*` overrides these).
      defaultSettings = {
        # Community plugins: add a package whose root holds the plugin's
        # manifest.json, main.js and styles.css (e.g. a derivation fetching a
        # GitHub release), or `{ pkg = ...; settings = {...}; }` to also write
        # its data.json. The plugin id is read from manifest.json.
        communityPlugins = [];
      };

      # Vault path is relative to $HOME.
      vaults.zettelkasten.target = "Zettelkasten";
    };
  };
}
