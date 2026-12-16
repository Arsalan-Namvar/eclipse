# Eclipse

<p align="center"><img src=".github/assets/eclipse-wordmark.svg" alt="Eclipse" width="360"></p>

A personal Arch Linux desktop built on [Impasto](https://github.com/andreumassanet/impasto), using Hyprland and Quickshell, with selected Omarchy-inspired workflows. Eclipse is its own Impasto-based fork—not an Impasto shell layered onto an Omarchy installation.

- [Design and feature decisions](docs/DESIGN.md)
- [Keyboard map and migration notes](docs/KEYBINDINGS.md)
- [Splash, original identity assets, and artwork direction](docs/SPLASH.md)
- [Observed verification and remaining target gates](docs/VERIFICATION.md)

## Implemented scope

The island remains the shared home for the launcher, control centre, notifications, and detail panels. The shell retains configurable bar layouts, profiles, notes and tasks, screen-edge note decks and audio spectrum, media and lyrics, weather, capture/OCR/colour picking, screen time, and VM/server/package tools. The dock, general desktop widget grid, games, pets, and Markets have been removed.

Eclipse adds independent monitor-local numbered workspaces, directional movement, a shared application-window scratchpad, and a consistent clipboard/shortcut family. Settings → Keys manages profile bindings; see the complete [accepted map](docs/KEYBINDINGS.md), including migration of inherited bindings. Common defaults:

| Action | Binding |
| --- | --- |
| Terminal | Super + Enter |
| Launcher | Super + Space |
| Strata | Super + Shift + F |
| Zen | Super + Shift + Enter |
| Close window | Super + W |
| Scratchpad show/hide | Super + S |
| Send window to scratchpad | Super + Shift + S |
| Lock | Super + Ctrl + L |

The integrated GitHub navigator was removed after target testing failed its responsiveness and usability requirements. GitHub CLI remains available for terminal/development use; existing credentials and browser access are preserved. OMP quick access, local session status, theme integration and Eclipse-specific skills replace legacy agent integrations. VPN Settings supports OpenVPN/WireGuard import/manual creation through NetworkManager. Actual account, VPN and hardware acceptance is recorded in docs/VERIFICATION.md.

Application configuration selects Strata and its supported chooser integration, Kitty, Zen with explicit Sine setup, Neovim/LazyVim, Telegram native theme export/import, Spotify/Spicetify, and Bash with ble.sh and Starship. Browser/profile modifications and Telegram theme application have explicit setup/application steps rather than an assumption that copying files completes them.

Strata is the selected file manager and follows palette changes through its native **Eclipse** theme. First-login setup configures it as the file manager and file picker. Close Strata windows and file dialogs before retrying this step in `eclipse repair`.

Both preset and wallpaper-derived palettes, retained materials, fonts, animations, game mode, animated wallpapers, input controls, idle/night light, lock/SDDM, optional face unlock, and Plymouth remain in scope. Original geometric Eclipse SVG identity assets replace the visible Settings/greeter wordmark; Plymouth uses the celestial-seal direction. Final scene artwork is not approved.

**Settings → Appearance → Materials** has exactly two choices: **Application windows** and **Quickshell**, each with Classic / Glass / Liquid. Hyprland applies one whole-window material to Kitty, Strata, Zen and other ordinary apps (including text/media): Classic is opaque, Glass uses 90% opacity and blur, Liquid uses 75% opacity and refraction when hyprglass is loaded (otherwise blur). Native app backgrounds stay opaque to avoid double fading. Quickshell's bar, island, Settings and panel surfaces use their own shared native material, keeping text/icons opaque and excluding them from application refraction. Lock authentication remains opaque. Game mode temporarily makes both domains Classic, then restores their choices. No per-app or bar material selectors remain.

Media-accuracy exceptions keep imv, mpv, screenshot editing, fullscreen and client-reported photo/video surfaces opaque, undimmed and unrefracted. Common image files open in imv. Embedded images/video and PDF tabs in a normal browser window still share its material—Hyprland cannot exempt part of a window. Open media in its viewer or use fullscreen for protected viewing.

Workspace and scratchpad animations have their own selector in **Settings → Bar → Workspaces**, independent of window animation presets. Normal sliding workspaces move horizontally; the scratchpad rises from the bottom and returns downward using the selected workspace speed/curve. Game mode temporarily disables both without changing their saved choices.

## Install on Arch Linux

With Git and `base-devel` already installed, run as your desktop user, not root:

```bash
git clone https://github.com/Arsalan-Namvar/eclipse.git
cd eclipse
makepkg -si
eclipse install
```

`makepkg -si` installs the CLI and its payload; it does not configure your desktop. `eclipse install` installs dependencies and applies tracked user/system files, asking for administrator access where needed. A failing AUR app offers **Cancel**, **Skip**, or **Retry**. Skipped apps are listed at the end and can be restored using `eclipse repair`. Cancel leaves completed package installs in place; rerun `eclipse install` to resume.

The installer offers to reboot after deployment. Select **Hyprland** at the next login. A single first-login wizard sets up Strata, the Hyprland plugins, and Sine. For Sine, open Zen to `about:support`, copy the intended profile directory, then quit Zen before continuing. Deferred required steps reopen at the next login or can be resumed now with `eclipse first-login`. Optional integrations can be skipped. Telegram theme import is done in Telegram.

- **Repair:** run `eclipse repair`, pick the affected feature, and review the proposed action. Start it inside Hyprland if the feature needs the desktop session. To undo a login-manager switch, run `eclipse repair --restore` and choose **SDDM login manager**.
- **Update:** use `eclipse update` or **Settings → System**. Updates build from Eclipse's official `main` and apply the new package without touching the original clone. Edits to tracked files are preserved; review `.new` files for conflicts. Explicit app skips persist.
- **Desktop CLI:** run `eclipse help` for shell commands such as `eclipse status` and `eclipse open appearance`.
- **Development:** run `./setup check` in the checkout. See the [design and safety record](docs/DESIGN.md) before deploying to a test target.

OMP desktop launch (`Super + Shift + A` or the island) opens Kitty in `~/Work`.
For a project launch, run `bash ~/.config/quickshell/scripts/omp-launch.sh`
from that project; invoking this launcher from home also selects `~/Work`.
Plain `omp` keeps OMP's own working-directory behavior, not the Eclipse launcher's.
The launcher resolves the setup-installed `~/.local/bin/omp` even when the
graphical session's PATH omits that directory. Eclipse registers the deployed
OMP extension during installation and exposes registration in `eclipse repair`.
Registration uses upstream's local `omp plugin link` API, so plain
`omp` discovers `eclipse-desktop` and `eclipse-development` skills without extra
flags. Existing package enablement is preserved; a different same-named plugin
is not replaced. Restart OMP to refresh startup discovery. Provider login remains
separate; setup does not configure credentials or make model requests.

Settings → Windows → Focus distinction offers inactive dimming (18% by default),
material-relative inactive opacity, and optional shadow emphasis. A 100%
inactive opacity setting leaves the application material unchanged; lower values
multiply it and affect text/images too. Fullscreen retains the material's normal
opacity. Shadow emphasis requires window shadows; game mode suspends focus
effects without forgetting the profile's choices.

Bluetooth keeps BlueZ as its system service. Eclipse lists paired/bonded devices
even while disconnected, with Connect/Disconnect quick controls, connected
battery status and power/software-block recovery. **Manage Bluetooth** opens
`bluetui` in Kitty for scanning, pairing, trust, rename and removal. Setup installs
`bluetui`; Eclipse does not run a pairing agent or change discovery/pairable mode.


## Verification status

The current implementation and testing milestone is complete under the owner's revised personal acceptance scope. Physical laptop acceptance covers the single-display desktop, boot/login/shutdown, input/workspaces, notes/tasks/edge features, idle and media inhibition, capture and chooser workflows. A disposable VM on the test laptop passed full installation, authenticated graphical login, plugin loading, actual upstream update/conflict handling and boot/baseline recovery. Telegram verification, real OMP provider-turn usage, broader VPN scenarios and external-monitor acceptance were explicitly excluded—not passed or removed. Battery tests are unavailable on the AC-only target, face unlock was not selected, and fantasy scene artwork remains deferred. See [VERIFICATION](docs/VERIFICATION.md) for observed evidence and limits.

## Attribution and license

Eclipse derives from **Impasto by Andreu Massanet**. Preserve the upstream copyright notices and source headers. Impasto's original inspirations include [saneAspect](https://www.youtube.com/@saneAspect), [Tide-island](https://github.com/enhaoswen/Tide-island), [ChillPill-Shell](https://github.com/LUCKYS1NGHH/ChillPill-Shell), [k4](https://github.com/k4ditano/k4), and [diegoMalagrida/dotfiles](https://github.com/diegoMalagrida/dotfiles). Eclipse also draws selected workflow ideas from [Omarchy](https://omarchy.org).

Built on [Quickshell](https://quickshell.org) and [Hyprland](https://hypr.land). Retained assets and integrations include [Bibata](https://github.com/ful1e5/Bibata_Cursor), [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme), [Inter](https://rsms.me/inter/), [JetBrains Mono](https://www.jetbrains.com/lp/mono/), and palettes from [Catppuccin](https://catppuccin.com), [Tokyo Night](https://github.com/folke/tokyonight.nvim), [Gruvbox](https://github.com/morhetz/gruvbox), [Nord](https://www.nordtheme.com), and [Rosé Pine](https://rosepinetheme.com). Their own attribution/license requirements continue to apply.

Copyright © 2026 Andreu Massanet. Released under the [GNU GPL-3.0](LICENSE). Eclipse modifications remain GPL-covered; the original Eclipse SVG wordmark credits Eclipse contributors and is GPL-3.0-or-later. You may use, study, modify, and share the project under the license; distributed derivatives must preserve applicable notices and provide corresponding source as required by the GPL.
