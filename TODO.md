1. Understand mk-nixos.nix, and what it does. Seems like it could be sorted into a lib dir since it's a reused function; not a module/feature/aspect itself, or into hosts; since it's specific to hosts.
2. Create launch command string variables, along with flags, so that the var can just be passed to greetd/tuigreet as launchHyprland or launchMangoWM (var names pending review)
    - eg: launchHyprland = 'start-hyprland --flag1 --flag2' (just pseudo code)
    - Related: item 8. A registry of these commands could feed a generated tuigreet --sessions dir.
3. Decide on way to manage docs within the config
4. Leaner HM bundle for macOS/WSL machines. Current david bundle pulls
   Wayland compositor configs (hyprland, mangowm) that don't apply on non-NixOS
   desktops. Split a lean HM bundle (shell/editor/git) from the desktop bits.
   Low priority.
5. Standalone HM config (homeConfigurations.david) for non-NixOS Nix machines.
   Not literally "same module, zero code": needs a concrete pkgs/system, so
   ~5 lines wiring home-manager.lib.homeManagerConfiguration with a pinned system when such a machine exists. Low priority.
6. Formalized user declaration - a lib function to create users instead of
   hand-writing each. Low priority; will want it when building the home-lab config
7. Evaluate the `pipe-operators` experimental feature (|> language operator,
   seen in mightyiam's repo). Cost: it's a language-grammar change, so code
   using |> won't eval on stock Nix (tutorials won't use it, our code becomes
   non-portable). `lib.pipe` does the same thing today with no flag.
   Enable only if the syntax sugar proves worth the portability cost.
8. Duplicate Hyprland entries in the tuigreet menu. Look at the stock menu on
   the machine first, then decide.
   - Cause (verified by building services.displayManager.sessionData.desktops):
     the hyprland package itself ships both hyprland.desktop and
     hyprland-uwsm.desktop. programs.uwsm.waylandCompositors is empty, so
     nothing else adds them.
   - Candidate fix (tested in /tmp, works): pass tuigreet --sessions DIR, where
     DIR is the sessionData.desktops dir minus hyprland.desktop. Leaves
     hyprland-uwsm.desktop and mango.desktop.
   - Other candidate: generate the .desktop files from launch vars (item 2).
   - Unverified caveat: the uwsm entry runs `uwsm start -e -D Hyprland
     hyprland.desktop`, which refers to hyprland.desktop by ID. Hide the plain
     entry from the tuigreet menu dir only; do not remove it from
     services.displayManager.sessionPackages.
9. Evaluate mango under uwsm. Needs programs.uwsm.waylandCompositors.mango plus
   a `uwsm finalize` call in mango's autostart, or uwsm may hang waiting for
   the compositor. Worth it once HM systemd services tied to
   graphical-session.target (waybar, hypridle, ...) should run under mango;
   plain mango never starts that target. Already affected: caelestia and the
   polkit-agent (hyprpolkitagent) services, so neither runs under plain mango.
10. Launch keybind apps with `uwsm app --` so they run in their own systemd
    scopes instead of as children of the compositor. A plain exec from a
    keybind is still a child, even under uwsm.
11. When writing the boot/secureboot modules: set boot.consoleLogLevel = 0 and
    boot.initrd.verbose = false to keep kernel/initrd output off the tuigreet
    TTY (journalctl -b keeps the logs). useTextGreeter already covers systemd
    unit output. Also decide whether boot and secureboot need to be two modules.
12. Re-evaluate secureboot decisions once the daily-driver laptop is accessible
    (spec: .kiro/specs/secureboot-module). Decide with real hardware state:
    - autoEnrollKeys (keep on, or enroll manually with sbctl)
    - measured boot (pcrs [0 4 7], configurationLimit 4, systemd-pcrlock
      is-supported must print yes; pcrlock is experimental)
    - TPM2 LUKS enrollment (crypted-system / crypted-data via
      systemd-cryptenroll --tpm2-pcrlock) and the matching
      boot.initrd.luks.devices.<name>.crypttabExtraOpts = ["tpm2-device=auto"]
    - Hardware-only checks: Setup Mode bootstrap, sbctl status/verify, quiet
      greeter TTY, passphrase fallback, migration from legacy keys, boot time
      (3 cold boots, systemd-analyze).
13. Impermanence + sops-nix (only if/when impermanence is adopted). The secrets
    file is safe (in /nix store); the age key is not: the HM module reads
    ~/.config/sops/age/keys.txt, which a wiped $HOME loses, so sops-nix.service
    fails at login and nothing decrypts. Options:
    - Point sops.age.keyFile at the persisted file directly, e.g.
      /persist/home/david/.config/sops/age/keys.txt (sops-nix README
      recommends this). Prefer it over bind-mounting via home.persistence:
      user-level mounts can race with sops-nix.service at login.
    - Then the sops CLI no longer finds the key by default. Set
      SOPS_AGE_KEY_FILE to the same path (home.sessionVariables, and the dev
      shell), sharing one let-bound path with age.keyFile.
    - Or use age.sshKeyPaths with a persisted SSH key (host key
      /etc/ssh/ssh_host_ed25519_key for system secrets, a user key for HM);
      public half via ssh-to-age in .sops.yaml. Avoids a separate key file;
      fits system-level secrets (nixos.sops aspect) best.
    - Back up the key regardless; losing it makes secrets unrecoverable.
    - Update docs/secrets.md bootstrap step 2 with the persisted location.
14. Controller udev rules (hardware.steam-hardware.enable, DualSense/Xbox pad
    permissions) currently only arrive via programs.steam.enable. If a
    gaming-desktop host ever drops Steam, controllers (wine
    games) lose udev access with no obvious error. Split into its own aspect
    if/when that happens; not worth it while every gaming host runs Steam.
15. Millennium (steam client mod) is wired as its own aspect (gaming/millennium.nix
    + millennium input) but commented out of the gaming-desktop bundle. Its
    build runs `bun install` to fetch npm deps, which fails behind a
    TLS-intercepting proxy (SELF_SIGNED_CERT_IN_CHAIN) and has no binary cache.
    Re-enable the import and build on a network without the proxy. If it still
    fails, override the derivation to pass the CA bundle to bun, or drop it.
16. Hyprcursor cursors (investigate later). Today the cursor is XCursor
    (Bibata-Modern-Ice) via stylix.cursor + home.pointerCursor; the
    HYPRCURSOR_* env set by pointerCursor.hyprcursor does nothing for an
    XCursor-only theme. Evaluate switching to a hyprcursor-format theme:
    - Benefits to check: vector (SVG) cursors that stay sharp at any scale or
      per-monitor scale; fewer scaling artifacts than bitmap XCursor.
    - Drawbacks to check: Hyprland-only. mangowm (wlroots-based) and
      XWayland/GTK/Qt apps still use XCursor, so the cursor would differ
      between compositors unless the XCursor theme stays installed alongside.
      Small theme ecosystem and nixpkgs availability; confirm the fallback
      behavior when a hyprcursor theme is missing.
    - Compatibility: keep XCursor as the baseline for mango and everything
      non-Hyprland; hyprcursor would be an additive layer, not a replacement.
    - The hyprcursor flag was dropped. A hyprcursor theme also needs
      HYPRCURSOR_THEME/HYPRCURSOR_SIZE (home.pointerCursor.hyprcursor.enable)
      on top of the stylix cursor.
17. Hardware follow-ups on daedalus (check on the machine):
    - asusd vs power-profiles-daemon: ppd is off. asus-linux docs tie profile
      switching to ppd, but an asusctl issue reports ppd resetting EPP. Test
      `asusctl profile` and the desktop power toggle before enabling ppd.
    - supergfxd with nvidia prime offload + finegrained power management: confirm
      Hybrid mode behaves, and that Integrated mode isn't used by accident.
    - Logitech: only Solaar is set up. Add programs.solaar.userService.enable to
      apply settings at login (rides graphical-session.target, see item 9).
      services.ratbagd (+ Piper) only matters for gaming mice with onboard
      profiles; hardware.keyboard.qmk only for flashing QMK keyboards. Add if
      the hardware needs them.
    - File pickers: the GTK portal is installed and Hyprland ships its portal
      config; confirm the file chooser works in Zen under both compositors.
    - Lock/idle: Caelestia ships its own lock screen and idle monitors; confirm
      they lock on lid close/suspend before relying on them.
18. Stylix now themes everything with a target (autoEnable = true; opt out per
    app with stylix.targets.<app>.enable = false). Things to check on the machine:
    - Caelestia has no stylix target (Qt Quick shell with its own colour scheme),
      so the shell won't match the rest. Align its scheme by hand or via
      programs.caelestia.settings.
    - The qt target sets QT_QPA_PLATFORMTHEME=qt5ct and kvantum; it may touch
      Caelestia (Qt). If the shell looks off, override those in the shell's
      programs.caelestia.systemd.environment.
    - Font sizes were restored from the legacy config (desktop 12, applications
      15, terminal 17, popups 17); adjust if text is too large.
    - New apps are themed automatically; some targets warn when their app isn't
      installed (rofi did, now disabled). Disable noisy ones as they show up.
    - No wallpaper is set (stylix.image null); Caelestia manages wallpaper.
19. hephaestus (headless home server) is a scaffold. Before installing:
    - Disks: replace the placeholder in hosts/hephaestus/_disk-config.nix with
      the real /dev/disk/by-id values and decide on encryption/data disks.
    - hephaestus is currently a dev VM reached from the console, so
      users/smith `openssh.authorizedKeys.keys` is empty on purpose. sshd is
      key-only: add the key(s) of whichever machine will administer it before
      depending on remote login. Set a password for sudo at install
      (`passwd smith`) or move to a sops hashedPasswordFile.
    - Boot tuning (zen kernel, vm.max_map_count, ntfs, quiet console) now lives
      in the daedalus host as an override; `boot` is generic, so hephaestus gets
      the default LTS kernel and a normal console. With more desktops/laptops,
      lift the override into a shared aspect (e.g. `boot-desktop`); with more
      servers, the generic `boot` already fits.
    - stateVersion (26.11) must match the release it is first installed with.
    - Hardware left open: Intel NPU, any GPU/transcoding for Immich.
    - sops for this host: add its age key (ssh-to-age of the host key) to
      .sops.yaml once installed; then move secrets off the laptop-only key.
20. Internet access for hephaestus (design later). Opening ports on the router
    exposes the machine; prefer a tunnel/mesh (NetBird, WireGuard, or a
    Cloudflare Tunnel) for private services such as Immich, and expose only
    what must be public. For sshd on the open internet: key-only is already
    set; consider fail2ban, a non-default port, and dynamic DNS. Immich and
    game servers each want their own firewall rules and a reverse proxy
    (Caddy/nginx) with TLS. Reserve a fixed lease for the server on the router.
21. Lean home-manager bundle for servers (extends item 4): smith has none; add
    shell/git/editor only when needed, never the desktop bundle.
22. Redesign the `boot` aspect to cover server, laptop and plain-desktop hosts
    (design later; today the tuning is a daedalus-only override, see item 19).
    Three settings differ by machine kind:
    - Kernel: zen (daedalus) vs the default LTS (servers).
    - vm.max_map_count = 2147483642: a gaming need, not a boot need.
    - Console quietness: consoleLogLevel = 0 and initrd.verbose = false keep
      kernel text off the tuigreet TTY; only wanted on hosts with a greeter.
    Idea: drive them from options instead of per-host overrides, e.g.
    `boot.profile.gaming` (zen kernel + max_map_count) and
    `boot.profile.desktop` (quiet console), or equivalent flags, so a server
    sets neither, a laptop sets both, and a regular desktop can set just the
    ones it needs. Questions to settle:
    - Options inside `boot`, or put each setting in the aspect that causes it
      (max_map_count in gaming-desktop, quiet console in greetd, kernel in
      gaming-desktop), which removes the need for flags entirely? That fits
      "one aspect = one concern" better and keeps `boot` generic.
    - If flags stay: options on a NixOS module need a declared option (an
      aspect that declares options can only be imported once, see the import
      pitfall), and secureboot extends `boot`, so check it still composes.
    - Whether `ntfs` in supportedFilesystems is a flag too, or stays a host
      line.
    Known problem with putting the kernel in the aspect that wants it:
    `boot.kernelPackages` is a single-value option (type `raw`), so two aspects
    that each set it at the same priority fail evaluation with "defined
    multiple times", and modules cannot merge a kernel choice. E.g. if
    gaming-desktop sets zen and some other aspect (a server profile, a VM,
    secureboot) sets another, the host breaks. Options: a single owner for the
    kernel (the `boot` aspect, driven by a flag), or `lib.mkDefault` in the
    aspects plus an explicit host override. The `nvidia` aspect also reads
    `config.boot.kernelPackages.nvidiaPackages`, so the kernel choice changes
    which driver build the laptop gets. Keep the kernel decision in one place.
    Keep the host-level override until there is a third kind of host.
23. Bash line editing: ble.sh is in (bash aspect, blesh.nix) on top of readline.
    Open: simplify the mode indicator and re-enable ghostty's bash integration.
    Today readline prints the vi mode strings (cursor shape escapes) via
    `show-mode-in-prompt`, ble.sh also draws its own "-- INSERT --" line, and
    `programs.ghostty.enableBashIntegration = false` works around ghostty's
    integration misplacing readline's mode indicator (ghostty-org/ghostty#10953,
    a macOS report on Ghostty 1.3; the nixpkgs 1.4.0 script has no handling for
    it). That is the legacy combination. The price: no ghostty title, pwd
    reporting, prompt marks or sudo/ssh helpers in bash.
    Tested on this machine in a pty: ble.sh can set the cursor per vi mode
    itself (`ble-bind -m vi_imap --cursor 6`, `ble-bind -m vi_nmap --cursor 2`
    emit ESC[6 q / ESC[2 q on xterm-like terminals, nothing on TERM=linux).
    So an alternative is: drop `show-mode-in-prompt` and the two mode strings
    from readline, put the two `--cursor` lines in ~/.config/blesh/init.sh, and
    remove the ghostty workaround (the conflict is specific to
    show-mode-in-prompt). Trade-offs: other readline programs (psql, python,
    sqlite3) lose the mode indicator, and the ghostty integration with ble.sh
    is unverified on the real terminal (its 1.4.0 script has an explicit ble.sh
    branch; try it on the laptop). On the Linux console the raw `ESC[6 q` in
    the readline strings may leave a stray character (unverified).
    Facts checked while adding ble.sh: it imports ~/.inputrc (editing-mode vi,
    the C-p/C-n prefix search, mode strings), so readline config is still needed;
    ble.sh already binds C-l and C-x C-e itself in vi insert mode, but readline
    does not (C-l is self-insert there), so those two lines serve other
    readline apps. It loads and attaches under TERM=linux and xterm-ghostty,
    and starship hooks in through blehook (checked with the generated .bashrc).
    Not tested: the real Linux virtual console.
24. ssh and git still need porting as their own aspects (legacy put ssh inside
    the `shell` aspect; it needs the sops secret path). Port after the age key
    and secrets file exist. The legacy ssh.nix is the last file left in the
    legacy programs/shell dir.
25. Replace `networking.firewall.trustedInterfaces = ["wt0"]` on hephaestus
    (temporary, dev access only). Once Immich and game servers run, every
    NetBird peer would reach everything, including SSH and the photos.
    Goal: game players reach only the game, never Immich or the dev side.
    - Per-service firewall rules on wt0 (`networking.firewall.interfaces.wt0.
      allowedTCPPorts/UDPPorts`) instead of trusting the interface; SSH only
      for admin peers.
    - NetBird access control (dashboard, no Nix needed): groups + policies.
      A fresh account has a default "All to All" policy: delete it, then make
      policies like admins -> everything, players -> hephaestus game ports only.
      Players join via a setup key that auto-assigns them to the `players`
      group (setup keys have `auto_groups`). Check the policy model against
      the pinned 0.80.0 when doing this.
    - Alternative for players: no NetBird at all, forward only the game port
      on the router. Smaller trust surface, but exposes that port publicly.
    - Firewall is the backstop, policy the control: do both, test from a
      players-only peer that Immich/SSH ports are unreachable.
26. Close SSH to the WAN once NetBird works (hephaestus). Today sshd opens
    port 22 on every interface (`openssh` aspect, module default). It is only
    reachable from the internet if the router forwards 22: don't forward it.
    Then: `services.openssh.openFirewall = false` and allow 22 only on
    `wt0` (`networking.firewall.interfaces.wt0.allowedTCPPorts`),
    plus the LAN if wanted. Do this together with item 25 (that item removes
    the blanket trust, this one makes SSH an explicit exception). Keep the
    console/LAN path available until a NetBird login is confirmed, or you lock
    yourself out.
    Also here: a DuckDNS updater for hephaestus (systemd timer + sops token)
    so the NetBird server name follows the home IP; docs/bootstrap.md step 3.
