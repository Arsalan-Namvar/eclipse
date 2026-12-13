# Eclipse verification record

This records observed development-environment checks, not acceptance of a
complete laptop installation. No host packages, login services, boot settings,
network profiles, or live desktop configuration were changed for these checks.
Disposable fixtures and a private nested Hyprland session were used.

## Checks exercised

| Area | Observed evidence | Limits |
| --- | --- | --- |
| Repository syntax | `./setup check`: Python, Lua, Bash, JSON and TOML passed | Does not validate QML, TypeScript, external app setup or hardware |
| Backend regression | `/usr/bin/python3 -m unittest discover -s tests -v`: 18 tests passed (GitHub, VPN import, app-service preservation, login rollback, OMP snapshot boundaries) | Controlled boundary tests, not full laptop acceptance |
| Keyboard migration | `lua tests/test_keymap.lua` passed: inherited defaults, explicit unbound, custom precedence, retired actions, version and first-boot TSV | Saved QML profiles and effective key comfort also require runtime testing |
| Keyboard/workspaces | Real nested Hyprland 0.56.2: two disposable Kitty windows; transfer moved one window to destination's active workspace, other stayed; local workspace 3 on monitor two was internal 13; scratchpad send/show and retrieval to local 2/internal 12 worked | Callbacks dispatched in private compositor; not every physical shortcut/layout/monitor arrangement tested |
| Bash/ble.sh/Starship | Isolated interactive PTY loaded ble.sh `0.4.0-devel4+d81fd54f` and rendered Starship; `y` and zoxide functions present; noninteractive source emitted no UI | fnm not installed in development PATH; full helper interaction and Kitty glyph appearance still need target testing |
| LazyVim | Fresh temporary HOME downloaded real lazy.nvim/LazyVim plugins. Actual Neovim loaded LazyVim, wrote/reopened sample text including Persian and emitted `LAZYVIM_EDIT_PASS` | First-launch asynchronous Mason installs were interrupted on exit (stylua); not a completed LazyHealth or language tooling check |
| GitHub API and UI | Actual panel/backend returned paginated repos/orgs including private access; keyboard Down/Return drill-down and Escape/back worked; filters/empty/permission errors and rapid view changes passed. Selecting public PR opened exact GitHub URL in real isolated Zen, confirmed through Marionette URL/title | No private names/content published. Auth expiry/rate-limit/network-fault injection and laptop integration remain unverified |
| GitHub/VPN/Input QML | Actual components loaded in isolated Qt/Quickshell; Input showed US + Persian Windows and Caps Lock/AltShift/None; rendered panel screenshots inspected | Offscreen run, not portal/authentication or real input typing proof |
| OMP | Actual isolated OMP 18.12.6 extension loaded after fixing compiled-runtime import. Collector read a real idle session snapshot; shutdown produced ended. Generated named custom theme appeared in active isolated theme directory. Native `/skill:eclipse-` autocomplete showed both Eclipse skills | No provider prompt/paid request. Token/cost changes during a model turn, full session selector/UI theme comparison remain to test. Unknown context capacity is now null rather than misleading 0% |
| WireGuard | Private user/network/mount/PID namespaces with private D-Bus/NM 1.58.1: imported WG profile and manually constructed libnm profile activated and pinged a controlled kernel peer; status/list/disconnect/delete passed | Graphical manual editor not exercised; DNS and real laptop transitions remain unverified |
| OpenVPN | Same private environment imported inline CA/cert/private key and saved manual-equivalent libnm profile; extracted key/cert files checked at 0600 | Actual activation blocked by namespace supplementary-group/tun restrictions, not passed; no host restrictions weakened |
| Edge surfaces/profiles | Real QML services: three note bodies, pin/select/reorder/merge/move/unpin, spectrum config/move/duplicate rejection, legacy filtering, malformed profile guard, profile switch/duplicate/export and process restart passed (`RESULT failures=0`, `RESTART RESULT failures=0`) | Mutation/drop geometry APIs rather than physical drag gestures; software rendering; no real audio animation because cava unavailable in verification environment |
| SDDM | `sddm-greeter-qt6 --test-mode` rendered Eclipse SVG wordmark on private compositor; screenshot inspected | Not PAM login, session startup, Ly cutover, or boot verification |
| Plymouth | Actual `plymouthd` + script.so/X11 software renderer in private namespaces exercised boot, status/diagnostics, dummy password masking/backspace/Return/normal, shutdown and quit. Actual screenshots stored under `.github/assets/eclipse-plymouth-*.png`; no script/image errors observed | Not actual boot/SDDM handoff, hardware/HiDPI or real encrypted-root verification; final artwork not approved |
| Sine staging | Actual pinned archives downloaded and checksums matched; all installed archive bytes matched upstream in disposable program/profile trees; existing prefs/styles/mod and backups/repeat merged prefs preserved | Process-presence check mocked only for disposable fake Zen because actual host Zen was running; no real browser Sine activation claimed |
| Telegram theme export | Native ZIP generated with 478 palette entries and valid 1280×800 JPEG wallpaper; official Telegram 7.3.3 launched isolated with networking off | Unauthenticated welcome screen cannot preview an account theme; actual import/Keep Changes/reapplication unverified |
| Strata chooser | Actual AUR 1.1.0 release verified against package SHA; supported portal installer exited 0 in isolated filesystem/DBus preserving Hyprland ScreenCast/Screenshot and GTK fallback; packaged FileManager1 path corrected; native FileChooser.OpenFile dialog visibly rendered | Systemd frontend reload warning in isolation; cancellation return, Zen/Telegram app integration, Save/multi/filter and real screen sharing still need target checks |
| Clipboard | Real graphical Copy/Paste/Cut transferred exact sample text. Kitty selected-text Copy and clipboard Paste worked using Ctrl+Shift+C/V even with a different primary selection; terminal Cut left selection intact and no SIGINT delivered | Graphical probe isolated from host Fcitx; application-specific and physical keyboard verification still required |
| Keyboard layouts | Real libxkbcommon compiled US + ir(winkeys), verified digits/punctuation/yeh/keheh/ZWNJ and Caps/AltShift/None behavior. Actual QML migration/picker/persistence checks passed in isolated processes | No claim of physical typing in every app or pre-login authentication input |
| Deployment | Full `setup sync` into disposable HOME copied configuration/skills/apps, repeat reported nothing to do; `setup system` copied SDDM/Plymouth/system files into an explicitly writable disposable root and left login manager unchanged | No real packages/services/boot changes or target installation; first missing-root attempt requested sudo and did not run |
| OMP installation | Actual pinned binary downloaded and checksum/version validated in disposable destination; mode 0755; repeat preserved binary. Dry-run preserved current mise OMP | Target install/provider setup remains explicit, no live auth or paid requests |

## Settings control-centre handoff and BUG-01

The owner's laptop report remains authoritative: Settings → Control Centre →
Panel → Edit attempted a transition and crashed. That exact laptop failure
cannot be diagnosed without its original runtime evidence.

A related failure was exercised in the full nested desktop: invoking the real
Edit handler closed Settings and immediately dismissed arrangement mode
(`settings:false, editing:false, panel:""`). This was not visible in the earlier
offscreen component-only harness.

The implementation now routes the request to persistent SettingsWindow. It
closes/unloads Settings first, then queues enabling arrangement and opening
controls from the surviving window. Actual nested-runtime checks then reported
`settings:false, editing:true, panel:"controls"`, remained stable, and passed
repeat close/open/edit. A real compositor screenshot showed the grid/catalogue.
After user-configuration deployment and a subsequent owner reboot, SSH checks
confirmed Hyprland and Quickshell running, working Eclipse status IPC and no
Hyprland configuration errors. The owner then physically exercised the requested
Settings → Control Centre → Panel → Edit path and reported: “yes I did it, and
it works well.” BUG-01's reported crash is closed by affected-laptop confirmation.
The owner then completed the requested block move/save, close/reopen persistence,
Escape exit and Settings reopening checks and reported “its works good”. These
editor acceptance checks are passed by owner observation on the target laptop.

## Concrete fixes found while verifying

- Compiled OMP runtime did not resolve a runtime package import. The extension
  now uses the supported injected coding-agent API to locate active theme dirs.
- PATH-selected Python lacked GI; VPN runtime now uses the system Python.
- GitHub remote titles/descriptions render as plain text, merged-filter state
  is normalized on Issues navigation, and keyboard focus reaches results.
- OpenVPN `ncp-disable` is explicitly preserved instead of importer omission.
- Edge profile changes cancel stale saves and flush outgoing edits before
  snapshots, preventing both incoming overwrite and outgoing edit loss.
- Neovim migration preserves checkout-backed links, rejects unsupported config
  roots before mutation, and simulates actual replacement in dry-run output.
- Imported edge-layout objects/numbers are ignored safely rather than throwing.
- Strata FileManager1 template path now matches actual strata-bin packaging
  under `/usr/share/dbus-1/services/`; competing per-user providers are backed
  up while unrelated service files and repeat setup are preserved.

## Dedicated laptop: initial SSH inspection

Password-authenticated SSH to `arsalan@192.168.4.74` succeeded. The credential
is not recorded here or in project configuration. Read-only inspection found:

- Arch Linux, kernel `7.2.11-arch1-1`; Hyprland `0.56.2`, Quickshell `0.3.2`
  (Arch build), NetworkManager `1.58.1`.
- SDDM is already active and enabled. Ly remains installed; a service cutover
  must not be performed merely because the historical plan mentioned Ly.
- Running Hyprland and Quickshell use the installed Impasto configuration.
  `~/impasto` remains at starting commit
  `1a2ce200f4494aca9b5d3e17ea00f807c6086231`; its README has local edits.
  Preserve that checkout rather than repurpose it as Eclipse.
- Installed SettingsWindow matches the original Impasto source, not the new
  deferred-handoff implementation. No Quickshell/qs core dumps were returned
  by coredumpctl; this does not invalidate the owner's crash report.
- AC power connected; approximately 838 GiB available on root and 848 MiB on
  `/boot`. Bash, Git, Kitty, Neovim, Zen, gh, OMP, Lua and yay are available.
  Strata and Telegram were not found in the inspected command PATH.

No deployment, package installation, service change, desktop reload, or remote
credential persistence was performed during this inspection. Next agree the
backup/staging scope before modifying the installed desktop. SSH access is now
available; target acceptance checks remain pending.

## Dedicated laptop: user-configuration deployment

Following the owner's instruction to continue, Eclipse was staged in
`~/Projects/eclipse` from the fork plus a checksum-verified snapshot of the
current development tree. The existing `~/impasto` checkout was left intact.

- Verified rollback archives are in
  `~/eclipse-backups/pre-eclipse-20261028-153701/`: `desktop.tar.gz`,
  `user-config-complete.tar.gz`, and `managed-data.tar.gz`. The directory is
  private; archives cover configuration, managed app data, and editor state.
- Target `./setup check`, all 18 Python regressions, and Lua keyboard-migration
  checks passed before deployment. `setup sync --dry-run` was reviewed first.
- `setup sync` deployed user files; it preserved the locally edited Kitty file
  and wrote the candidate as `.new`. Existing Neovim config/data/state/cache
  were preserved under the installer's timestamped `backups/.../lazyvim` tree.
  Repeated sync reported `nothing to do`.
- Hyprland reload succeeded and `hyprctl configerrors` returned empty.
  Live IPC status answered; screenshots showed the control centre and branded
  Settings window. File-copy reloads briefly logged unavailable QML types;
  subsequent full reloads reported `Configuration Loaded`.
- Installed `bash-completion` 2.18.0, Telegram Desktop 7.3.3, Strata 1.1.0 and
  ble.sh `0.4.0-devel4+cb9c2c37`. A real interactive SSH PTY rendered Starship,
  reported that ble.sh version and `EDITOR=nvim`, and resolved fnm/zoxide.
- Strata launched and was visually inspected. `setup strata` completed;
  `inode/directory` selects `io.github.lgse.Strata.desktop`; per-user portal
  configuration selects Strata for FileChooser without overriding other APIs.
  Actual app chooser and screen-sharing flows remain unverified.
- Target packaging exposed a Telegram executable mismatch: Arch ships
  `/usr/bin/Telegram`. Corrected the setup preflight and Hyprland messenger
  command to use it, reran syntax checks and sync, generated the native theme,
  and visually observed Telegram's welcome screen. Account theme import is not
  yet verified.
- SDDM remains active/enabled. No system deployment, PAM modification,
  Plymouth activation, bootloader change, plugin build, or reboot occurred.

The owner subsequently confirmed the original Edit transition works on the
affected laptop after reboot; see BUG-01 above. The runtime has inherited
IPC-property warnings; an empty Hyprland error list is not a claim of a
warning-free shell or full desktop acceptance.

## Owner feedback: physical shortcut check

The owner completed the requested shortcut/input batch and reported that every
keybinding works as expected. Record the exercised shortcut batch as passed,
not blanket acceptance of every hardware/multi-monitor binding. Additional
observations and preferences are tracked in DESIGN's target follow-up table:
Strata does not dynamically follow the palette, Dolphin theming should be tried,
the Persian layout differs from the development laptop, and Settings should
prefer Super + comma. No live changes were made for this feedback. The Persian
layout is not accepted merely because switching layouts works.

## Owner acceptance: single-display workspaces and scratchpad

Read-only SSH inspection found one active built-in display (`eDP-1`) and no
Hyprland configuration errors. The owner completed the seven-step physical
workspace/scratchpad batch and reported “works correctly”: open Kitty on local
workspace 1; move it to 2 and follow; switch away/back with placement preserved;
send to scratchpad; show/hide/show with the same window alive; switch workspace
to hide it; show and retrieve onto normal workspace 1, where scratchpad toggling
no longer hides that window. These single-display behaviors pass by owner
observation. Multi-monitor independence and transfer remain untested on target.

## Owner acceptance: lock and password unlock

The owner completed the requested physical lock/unlock batch and reported “it
works correctly”: Super + Ctrl + L renders the lock screen, the desktop beneath
cannot be interacted with, an incorrect password leaves the session locked and
permits retry, the correct password restores the existing session/windows, and
a second lock/unlock succeeds. These checks pass by owner observation. This
does not verify face authentication, suspend/resume, or login-manager PAM.

## Owner acceptance: explicit suspend and resume

With AC connected and the lid open, the owner completed the requested session
menu Suspend test and reported “it works correctly”: suspend, wake after about
15 seconds, return to a protected lock screen, successful password unlock,
existing windows intact, Wi-Fi recovery and responsive bar/control centre.
These checks pass by owner observation. Before the test, read-only inspection
found the shell's lock-before-sleep delay inhibitor active; CanSuspend returned
`challenge`. No conclusion about whether authorization was actually prompted
is inferred. Lid-triggered behavior was subsequently checked below; battery
operation remains unverified.

## Owner acceptance: lid-close sleep and wake

The owner completed the requested AC-powered lid-close test with no external
display and reported “it works correctly”: close the lid, wait about 15 seconds,
open/wake, return to the lock screen, unlock successfully, normal display
resolution, preserved window, recovered Wi-Fi and responsive bar. These checks
pass by owner observation. Whether lid opening alone woke the machine or a
brief power-button press was needed is not separately established. Battery
operation and external-monitor lid policy remain unverified.

## Owner acceptance: audio controls and playback

After the sleep/wake checks, read-only SSH inspection found PipeWire,
pipewire-pulse and WirePlumber active and a default output at 43% volume. The
owner completed the requested audio-control/playback batch and reported “it
works good”: volume-key level changes and indicator, mute/unmute and indicator,
control-centre volume agreement, and pause/resume playback. These checks pass
by owner observation. Optional wired-headphone switching was not separately
confirmed and remains unverified; microphone/Bluetooth audio and edge spectrum
animation are not covered by this result.

## Owner acceptance: display brightness

The owner completed the requested brightness-key and control-centre slider
batch and reported “it works well”: physical screen brightness changes and
on-screen indicators/percentage agree. This passes by owner observation; the
latest remote brightness query timed out, so no fresh device reading is claimed.

## Session handoff — owner stopping for the day

The owner plans to shut down and continue tomorrow. Do not interpret the
expected SSH loss as a crash or reconnect/deploy while the laptop is off.
Local records are current; the latest audio/brightness entries have not been
confirmed copied to the target because the last remote command timed out.

Resume by re-establishing the target's LAN address and authenticated SSH, then
continue remaining acceptance checks. Completed target batches: control-centre
Edit/save/persistence/Escape/reopen, exercised launch shortcuts, single-display
workspaces/scratchpad, lock/password retry/repeated unlock, AC explicit suspend
and lid sleep/wake, audio controls/playback, and display brightness.

Deferred GitHub follow-ups: [Settings shortcut #1](https://github.com/Arsalan-Namvar/eclipse/issues/1),
[Dolphin theming #2](https://github.com/Arsalan-Namvar/eclipse/issues/2),
[Persian layout #3](https://github.com/Arsalan-Namvar/eclipse/issues/3), and
[Strata dynamic theme #4](https://github.com/Arsalan-Namvar/eclipse/issues/4).
Next suggested physical batch: retained notes/task board and edge surfaces,
before account-dependent app flows and controlled VPN checks. No further live
change, shutdown command or deployment was performed for this handoff.

## Resumed target testing: notes persistence

The owner reports the laptop is back online at the same LAN address with sshd
active. SSH initially answered but the authentication attempt stalled; later
connection attempts timed out, so no resumed authenticated runtime inspection
or deployment is claimed. Network reachability remains unresolved.

The owner completed the physical Notes batch and reported “notes work well”:
create the `Eclipse acceptance` note with title and two body lines, leave and
reopen with content intact, edit a line and reopen with the edit preserved.
These checks pass by owner observation. Edge pinning/deck behavior and task
board acceptance are separate checks, not implied by note persistence.

## Screen-edge Edit handoff: issue #6

Owner report: Screen edges → Edit crashes/closes Settings like the former
control-centre issue. Accept this as target evidence; no request to repeat the
crash merely for confirmation. The owner also reported the separate inherited
empty-workspace bounce, tracked in [#5](https://github.com/Arsalan-Namvar/eclipse/issues/5).

In a disposable HOME with a full Eclipse shell on nested Hyprland 0.56.2 and
Quickshell 0.3.2 (Omarchy build), a temporary probe navigated the actual
SettingsPanel and invoked the actual Edit button handler. Before the fix,
settled state was `shown:false, editing:false, screen:""`. No native crash
was reproduced locally. The patch removes editor activation from the transient
WidgetsSection, forwards its request through SettingsPanel and lets surviving
SettingsWindow close first and activate the edge focus grab via Qt.callLater.

After the fix, the same full-runtime probe reported
`shown:false, editing:true, screen:"WAYLAND-1"`; repeated entry stayed active.
Injected Escape exited (`editing:false`). The actual edge configuration surface
was captured via grabToImage and visually inspected, showing its edge choices,
Notes/Spectrum actions and Done button. The unchanged control-centre handler
also passed (`controls:true`, Settings hidden). `./setup check` passed.

No permanent source-text/wiring test was added; temporary instrumentation was
confined to the disposable tree. Nested screencopy timed out before a separate
syntax-check invocation; the successful visual capture used the real QML
surface instead. SSH initially timed out, but LAN reachability subsequently
returned (no causal attribution to VPN/router changes is established).

After authenticated reconnection, created and verified the target rollback
archive `~/eclipse-backups/edge-edit-20261029-104936/settings.tar.gz`, containing
the three live Settings files and home manifest. Confirmed target source/live
files matched before staging. Transferred only SettingsPanel.qml,
SettingsWindow.qml and WidgetsSection.qml to the target checkout. Dry-run and
actual `setup sync` each listed exactly those three updates; target
`./setup check` passed and the shell logged Configuration Loaded. Initial IPC
queried during reload reported not ready; settled status subsequently returned
`ok:true`, including the owner's persisted note. Repeat sync preview reported
nothing to do. No system, network, workspace or keyboard configuration changed.

The owner then physically tested Screen edges → Edit, confirmed that Settings
closes while the configuration card stays visible, exited with Escape and
reopened/reentered successfully, reporting “it works well”. Target acceptance
of the entry/exit handoff passes by owner observation. Subsequent deck/spectrum
checks below also passed; issue
[#6](https://github.com/Arsalan-Namvar/eclipse/issues/6) is resolved on the target.
The patch is deployed, but not yet pushed to GitHub.

The owner subsequently completed the physical note-deck batch and reported “it
works well”: set notes visibility to Over the windows to avoid inherited empty
workspace bounce; add a right-edge deck; exit editing; hover to reveal tabs and
preview; click to open the note in the island; reenter editing and move the
deck to the left; exit with content intact. These checks pass by owner
observation. Physical tab dragging and multi-note ordering are not implied by
this result.

The owner then completed the physical spectrum batch and reported “it works
well”: add a bottom spectrum during playback, observe audio-responsive bars,
change Look/Fill and size controls, move to the right edge, pause/resume with
bars settling/reacting, exit and reopen with placement/appearance preserved.
These checks pass by owner observation. Together with editor entry/reentry and
note-deck checks, this completes issue #6's target acceptance. Empty-workspace
stability remains the separate inherited issue #5; no drag-gesture, multi-monitor
or every-style-combination acceptance is inferred.

## Owner acceptance: task board

The owner completed the disposable-task batch and reported “it works well”:
open via Super + Shift + K, create `Eclipse acceptance task` with a note, return
to the board, drag To do → Doing → Done, close/reopen with lane/text/note intact,
use the task editor's lane selector to return to To do, reopen with that change
preserved, then delete only the test task. These checks pass by owner observation.
No acceptance of due-date/calendar behavior or restart persistence is inferred.

## Owner acceptance: clipboard cut, history and terminal safety

The owner completed all four requested disposable-text checks and reported “it
works well”: graphical Super + X removes selected text and Super + V restores
it exactly; clipboard history can select the older of two copied entries for
subsequent paste; Kitty selected-output Super + C / Super + V transfers the
selection; Super + X at a typed, unexecuted terminal prompt leaves text intact
without executing it. These checks pass by owner observation. Clipboard images,
lock-time history wiping and every application-specific path remain unverified.

## Owner acceptance: Zen local file selection

The initial instructions incorrectly assumed the browser launch binding and
Zen's Ctrl + O shortcut. Live Hyprland inspection found the effective browser
binding was Super + Shift + Enter, not the shared map's default. The owner also
reported the in-Zen shortcut incorrect; no browser shortcut change was made.

A temporary local HTML page used a file input and File.text() to display only
the selected disposable text file, with no network requests or uploads. It was
opened through eclipse-browser; the actual Zen window title was observed as
Eclipse file chooser check. The owner completed the cancel/reopen/select/display
batch and reported “it works well”, then explicitly confirmed “it was strata”.
Zen → Strata single-file selection, cancellation, reopening and selected-file
delivery pass by owner observation. Save/multiple-file/filter and screen-sharing
flows are not covered. Temporary fixture files were removed after this check;
no browser preferences were changed.

## Owner acceptance: Zen Strata Save dialog

The owner completed the browser-menu Save Page As batch and reported “it works
well”: Strata Save dialog, cancel/reopen, save a harmless public page under a
recognizable name in Downloads, and confirm the resulting file in Strata.
These checks pass by owner observation. Overwrite handling and every save-format
option are not covered by this result.

## Owner acceptance: Zen Strata multiple-file selection and filtering

The owner completed the local multiple-file batch and reported “it works well”:
the text filter permits first.txt/second.txt and hides or disables excluded.csv,
both text files can be selected together, and the local page receives/displays
both filenames and their expected contents. These checks pass by owner
observation. No uploads/network requests were made by the fixture; temporary
files were removed afterward. This does not establish every MIME/filter case.

## Owner acceptance: Zen screen-sharing portal

The owner completed the local getDisplayMedia preview batch and reported “it
works well”: cancel screen/window selection, reopen and select a harmless
source, observe a live updating preview, stop with the preview cleared and
active-sharing indicator gone, then start/stop again successfully. These checks
pass by owner observation. The page made no uploads, recordings or network
requests and requested video only (no microphone/audio). The exact selected
source type was not separately identified; neither every source type nor actual
call-app transmission is inferred. Temporary page files were removed afterward.

## Owner acceptance: reduced-effects Game mode

The owner completed the Appearance → Motion Game mode batch and reported “it
works well”: enabling makes motion immediate, the island solid without shadows,
and spectrum animation stop; launcher/control centre remain usable; disabling
restores the previous appearance, animations and spectrum response. These checks
pass by owner observation. Subsequent read-only SSH confirmed `game:false`,
animations and blur enabled, and no Hyprland configuration errors. No game
performance, frame-rate or every material combination acceptance is inferred.

## Owner acceptance: notifications and Focus

After clarifying that Focus means Do Not Disturb (Notifying = off, Silenced =
on), the owner completed the notification batch and reported “it works well”:
normal notification appears in the island and history; with Focus enabled a
normal notification is retained in history without interrupting; a critical
notification bypasses Focus and can be dismissed manually. The requested final
state was Focus off. These checks pass by owner observation; action buttons,
history persistence across restart and every sender/urgency combination remain
unverified. Existing notification history was not requested to be cleared.

## Owner acceptance: graphical Night light controls

The owner initially could not find Night light or its small dim toggle. Remote
inspection found hyprsunset installed, Night light off and a saved temperature
of 4000 K; opening the existing detail panel via IPC rendered it correctly.
The owner confirmed warmth changes worked, but required a graphical access
path rather than terminal commands. After instructions to select Night light
in the control-centre toggle block's editor and use the tile/expansion arrow,
the owner reported “ok found it it works as it should”. Graphical discovery,
toggle and temperature controls pass by owner observation. The exact final
temperature/on-off state was not independently checked. No automatic schedule,
external-display or restart acceptance is inferred.

## Owner acceptance: region screenshot capture

Live Hyprland bindings were inspected before the test: Print Screen and
Super + Ctrl + C open capture. The owner completed the physical capture batch
and reported “it works well”: Escape cancels without saving; Photo → Region →
Save captures on drag release; a filename notification appears; the saved image
can be found/opened in Strata and contains the selected region rather than the
whole screen or capture controls. These checks pass by owner observation.
Window/full-screen modes, image clipboard, annotation/OCR and recording are
not covered by this result.

## Owner acceptance: silent region recording

The owner completed the short recording batch and reported “it works well”:
Video → Region → No sound starts on selection, the island recording indicator
appears, stopping removes it, and the saved video opens/plays the changing
selected region without audio. These checks pass by owner observation. The
active Super + Ctrl + R recording binding and wf-recorder/ffprobe availability
were inspected beforehand. Whether the island control or shortcut stopped this
take was not separately identified. Audio recording, long takes and other
capture geometries remain unverified.

## Owner acceptance: OMP desktop lifecycle; visual refinement pending

Target OMP 18.12.6 was observed installed, and the desktop Oh My Pi panel was
opened via IPC. The owner completed the no-model-request lifecycle batch and
reported functionality works: launch in ~/Work without extension error, refresh
and explicitly select the idle session, then exit and observe ended/disconnected
rather than live status. These checks pass by owner observation. No paid turn,
provider authentication change or live token/cost progression is claimed.

Visual acceptance is not passed: the owner reports excessive empty space and
an overall design that is not sleek. This is tracked in
[#7](https://github.com/Arsalan-Namvar/eclipse/issues/7) for focused layout and
hierarchy refinement with actual-state visual review. No redesign was applied
while recording this feedback; preserve working lifecycle/selection semantics.

## GitHub navigator revision after owner feedback

Owner decisions: remove the unwanted contribution page (not implement private
contribution retrieval), cache navigation data, update every ten minutes, retain
manual Refresh, and improve the panel design. The public contribution service,
fetcher/grid, username preference/control and unused palette/translation entries
were removed. The authenticated navigator now starts on repositories.

The service caches pages in shell memory across panel openings; filtering is
local to fetched rows. Fresh cached pages avoid API requests, stale pages remain
visible while updating, Refresh forces a fetch, and a 600000 ms timer refreshes
the current view after first use even with the panel closed. Local credential
fingerprints scope the cache; account changes or authentication/permission
failures clear it. Transient network failures retain last-good rows with an
error. No private-content disk cache or token persistence was added.

Observed smoke: actual GithubPanel and service loaded in a disposable fixture
against real authenticated GitHub API data. A wrapper counted operation names
only. Initial repository fetch returned 30 rows; reopening added an identity
check without a repository fetch, cached Back returned immediately, and local
filtering found Eclipse without another request. Public issue navigation
returned six issues; manual Refresh made another API fetch. The actual timer
was accelerated to one second in the disposable instance and produced updates;
its production interval was restored to 600000 ms. A full ten-minute wall-clock
wait was not exercised. Controlled network failure retained 30 cached rows and
an error; simulated signed-out identity cleared all rows/cache. Recovery to real
authentication loaded data again. Actual repository/issue UI captures were
visually inspected: compact rows, segmented navigation/status filters, account,
breadcrumb, update time, bounded content-dependent height and pagination.

`./setup check`, 19 Python regression tests (including credential identity
boundaries), and Lua keyboard migration checks passed. Source checks found no
remaining contribution runtime callers. The smoke fixture's missing Settings
files produced fixture-only warnings. SSH initially timed out, then access was
restored and the owner authorized deployment as recorded below. The cache is
intentionally cold after shell restart; it does not persist to disk.

### Target deployment after reconnection

Verified target rollback archive:
`~/eclipse-backups/github-revision-20261031-103122/before.tar.gz`, covering live
Quickshell, its source checkout tree and the home manifest. Staged the current
shell and removed the three retired contribution source files. Target syntax
checks passed; the reviewed preview and actual sync listed eleven GitHub-related
updates (panel, service/backend, registrations, settings and removed styling/
translations) and three contribution file removals. No packages, system services,
boot settings or other open-issue fixes were deployed.

The shell logged Configuration Loaded and status IPC returned ok. Opening the
GitHub panel through live IPC showed the real repository list, including private
access, with the contribution tab gone. An actual target screenshot was visually
inspected: compact rows, account context, update time, navigation and pagination
fit inside the island. No private screenshot/content was published to GitHub.
Repeat sync preview reported nothing to do. Existing IPC-property warnings and
transient PrivacyService warnings during reload were observed; no claim of a
warning-free desktop. Owner visual/navigation acceptance and a real ten-minute
target refresh observation remain pending; source is not pushed yet.

### Complete snapshot cutover inspired by omarchy-github

The owner rejected the first revision as still slow/incomplete and requested
the fetch/cache/presentation architecture of robzolkos/omarchy-github. Source
review found complete GraphQL cursor pagination, aggregate repository counts,
credential-scoped private disk cache and local complete-list filtering/sorting.
Eclipse adopts these patterns for the accepted read-only navigator, not the
reference's contributions, notification mutations or Omarchy-specific launchers.
Reference attribution/license is retained in `licenses/omarchy-github.txt`.

The backend now fetches every repository/organization page in two concurrent
streams, with issue/PR/star counts. Repository issue and PR streams are fetched
completely on demand. Complete snapshots are atomically cached under
`~/.cache/eclipse/github`, bound to the exact credential fingerprint and request
shape; tokens are not cached. Cache reads never wait for the network-refresh
lock. Partial/failed pagination never replaces a complete list with truncation.
This supersedes the memory-only page cache documented in the prior revision.
Shell startup loads cached data before background refresh; opening the panel
does not start a request or clear its rows. Search, state/metric filters and
sorting operate locally over every fetched item. Background TTL is ten minutes;
manual Refresh bypasses freshness. Repository data remains on-demand, not an
unbounded eager scan of every repository's history.

Observed local real-account smoke: complete snapshot fetched 32 repositories
and one organization in 2.326 seconds; persisted cache read in 0.088 seconds.
Actual QML service/panel reported all 32 rows, filtered Eclipse without a fetch,
loaded complete issue/PR snapshot and switched tabs without network work.
`./setup check`, 39 Python regressions and Lua keyboard migration checks passed;
coverage includes >100-row pagination, cursor failures, cache TTL/forced refresh,
concurrency/nonblocking reads, credential isolation and partial failure handling.

Target rollback archive:
`~/eclipse-backups/github-snapshots-20261031-105745/before.tar.gz`.
Target checks passed; preview and actual sync updated only shell.qml,
GithubBrowserService.qml, GithubPanel.qml and github_browser.py. Configuration
Loaded and status IPC succeeded; repeat preview reported nothing to do. Target
cached snapshot returned 32 repositories/one organization in 0.150 seconds;
Eclipse's complete issue/PR fetch returned eight issues/zero PRs in 2.394 seconds,
then the same cached snapshot in 0.158 seconds. Cache directory 0700 and JSON
files 0600 observed. Actual target screenshot visually inspected: all-item count,
metric/search/sort controls and scrollable rows fit the island. No private
screenshot/content published to GitHub. These are individual measurements, not
a performance guarantee. Cold network fetch remains dependent on GitHub/network.
Full ten-minute wall-clock observation and owner acceptance of responsiveness,
completeness and revised design remain pending. Source remains unpushed.

### Owner rejection and complete feature removal

The owner reports the snapshot revision is still too slow and has unusable UX.
This is failed target acceptance; backend timings above do not override it.
Source review identified remaining cold-entry costs (all issue/PR history and
bodies before display; serialized refreshes) and a drill-down flow unlike the
reference dashboard. Offered clean removal versus a new dashboard, the owner
explicitly selected Remove it. No further navigator patch is in scope.

Removed panel, service/backend, QML registrations, startup work, control-centre/
launcher/bar/IPC entry points, obsolete backend tests and now-unused reference
license (no adapted code remains). GitHub CLI stays in the package manifest for
terminal/development use. Existing saved layout filtering drops retired entries
without resetting the owner's layout. Dedicated cache removal targets only
`~/.cache/eclipse/github`; credentials and unrelated caches are preserved.

`./setup check`, the remaining 12 Python regressions and Lua migration checks
passed. Target rollback archive:
`~/eclipse-backups/github-removal-20261031-113421/before.tar.gz`. Target checks
passed; reviewed preview and actual sync showed six wiring updates/three runtime
file removals. Shell logged Configuration Loaded; status IPC works; panel list
omits GitHub; actual control-centre screenshot visually inspected. Target
dedicated cache absent, gh authentication available before/after, repeat preview
reports nothing to do. No packages/services/boot settings or repository remotes
changed. Historical backups still contain prior source, not restored active code.
Issue #8 is superseded by explicit feature removal, not a successful UX fix.

## Inherited empty-workspace bounce: issue #5

Before the fix, an actual target event-socket trace showed workspace 2 become
active, then return to occupied workspace 1 within roughly 0.1–0.7 seconds.
The note layer mapped in between, but keeping it mapped did not fix the bounce;
that experimental change was reverted. With shell execution paused, the empty
workspace stayed selected. Temporary tracing then identified MonitorService's
repeated apply/settle/rescue cycle: the saved panel rule requested VRR=1 while
hyprctl reported active VRR=false. Comparing requested policy with activity
caused repeated applications, and rescue explicitly focused an occupied
workspace whenever the current one was empty.

MonitorService now records successfully applied VRR policy separately from
reported activity, invalidating that record on reload/hotplug. Workspace rescue
only moves occupied workspaces stranded on absent/disabled outputs; it never
chooses another workspace just because the user selected an empty one. No
keyboard binding, deck visibility preference or monitor profile was changed.

Observed target after fix: empty workspace stable for eight seconds; three
switch-away/back cycles passed; compositor reload on empty workspace preserved
selection; a disposable Kitty mapped there, then closing the last window left
the workspace selected for five seconds. Hyprland configerrors was empty. A
target screenshot showed the empty desktop and bar; original workspace restored.
An isolated actual-QML MonitorService smoke additionally checked no command for
ordinary empty workspace, stranded workspace movement without focus dispatch,
VRR on/automatic accepted without reapply, changed policy and reload reassertion.
The smoke used fake command boundaries, not physical external-monitor hotplug.
No permanent source-text regression was added; this runtime harness was disposable.

Final target source/live files matched for all temporarily instrumented paths;
one shell instance remained, status IPC worked, repeat sync said nothing to do.
Local/target syntax checks, 12 existing Python regressions and Lua migration
passed. Final permanent runtime change is MonitorService.qml only. The owner
then physically confirmed “it works well”; issue #5 is resolved. Physical
external-monitor recovery remains unverified.

Diagnostic caveat: `qs kill` during isolation produced a Quickshell crash/restart
dialog (crashed pid 98800), so that stop did not isolate the shell. The diagnostic
duplicate instance and crash dialog were removed, clean services restored, and
a process-level self-restoring pause/clean restart established shell involvement.
No claim that the kill-time crash is fixed; its crash artifacts remain on target.
Initial rollback archive at `~/eclipse-backups/workspace-deck-20261031-114718/`
preserves deck/manifest; the earlier GitHub-removal full-shell backup preserves
the pre-fix monitor service. Temporary instrumentation was removed.

## Independent workspace and scratchpad animations

Owner request: Settings → Bar → Workspaces gets a separate animation selector,
also applied to scratchpad show/hide. Added a profile-scoped
workspaceAnimationPreset with Glide/Brisk/Calm/Bounce/None previews. Window and
workspace curves/leaves are generated independently; explicit workspaces/In/Out
and specialWorkspace/In/Out leaves share the workspace preset. Windows None
does not globally suppress enabled workspace animation, and workspace None does
not suppress window animation. Game mode still temporarily disables both.

Actual QML smoke loaded legacy settings with animationPreset=smooth and no new
field; both resolved to smooth. Legacy imported profile completion adopted its
old window choice; an explicit independent choice was preserved. Saving windows
off/workspaces snappy wrote both values and survived a process restart. The
actual Bar Workspaces section rendered with its five selector previews and was
visually inspected. No permanent source-text/wiring test added; disposable
actual-component smoke exercised these transitions.

Generated Lua was applied to the actual target compositor and animations JSON
inspected for four cases: windows off/workspaces Brisk; windows Calm/workspaces
off; windows Bounce/workspaces Calm; Game mode on. All six normal/special
workspace leaves matched the independent enabled state/curve; window leaves
matched their own choice. This proves configuration behavior, not subjective
physical animation comfort. Original combined Calm state restored afterward.

Verified backup: ~/eclipse-backups/workspace-animation-20261031-142150/.
Reviewed deployment updated Motion, SettingsService, CompositorService,
BarSection and MotionPreview, followed by translations/Settings search terms.
Target migrated its saved Calm preset to independent Calm/Calm. Actual Game mode
on disabled windows/workspaces/specialWorkspace; off restored separate curves
and workspace/scratchpad fade. Target reload/configerrors/status and repeat
preview passed. Local/target syntax checks and 12 Python regressions passed.
Selector visual smoke and persistence fixtures were isolated from live main
desktop settings. The owner accepted independent motion, then requested the
scratchpad enter from below instead of matching horizontal workspace slides.

### Scratchpad bottom-up refinement

Split normal workspace and special-workspace style generation while retaining
the same selected curve/speed/enabled state. Hyprland 0.56.2 source inspection
confirmed `slidevert bottom` enters from positive Y and `slidevert top` on Out
exits toward positive Y. Target accepted these explicit In/Out styles while
normal workspaces remained `slide`. None/Game mode still disable special leaves.

Verified target backup: ~/eclipse-backups/scratchpad-direction-20261031-144558/.
Preview/deployment changed only Motion.qml; target syntax/configerrors passed.
A disposable Kitty in a separately named special workspace was shown and hidden;
target monitor state and transition screenshots confirmed bottom-up entry and
downward exit. The existing user scratchpad and saved preset were not moved or
changed. Test window and screenshots were removed afterward. The owner then
physically checked show/hide and confirmed “it works well”. Scratchpad direction
and the independent workspace animation refinement are accepted on target.

## Persian layout matching and Settings shortcut version 2

Read-only main-laptop inspection found compositor US layout, with Persian
provided by Fcitx's keyboard-ir-winkeys profile. Target had us,ir with an empty
variant, so it used plain ir. Changed only the target's saved kb_variant to
,winkeys, preserving layouts, Caps Lock switching and other preferences. No
main-laptop config or input-method deployment changed. Actual libxkbcommon
comparison matched 180 alphanumeric key/level combinations between standalone
ir(winkeys) and the target's second us,ir group. Fcitx-specific composition and
physical typing comfort are not established by that comparison.

Keymap version 2 sets Settings to Super + comma and retires the previous default
Super + Ctrl + S. Lua/QML migration removes only the old Settings default from
version-1 overrides, preserves unrelated v1 customized chords, explicit unbound
and custom Settings actions, and honors comma collisions. Actual Lua regression
and isolated QML migration checks passed. Existing default ir(winkeys) already
matches the desired mapping; no broad input migration was imposed on profiles.

Verified target backup: ~/eclipse-backups/input-settings-20261031-152255/.
Saved input update was guarded by comparison to the backed-up original. Preview
and deployment updated keymap.tsv, keymap.lua, keybinds.lua and SettingsService.
Target persisted map version 2, reported kb_variant=,winkeys and an effective
modmask=64/key=comma Settings binding with no custom Settings override. Reload
and configerrors passed; status IPC and repeat sync were healthy. Local syntax,
Lua keymap regressions and 12 Python regressions passed.

Synthetic shortcut attempts were inconclusive: named sendshortcut is unavailable
with this Lua compositor configuration; transient virtual-keyboard injection did
not open Settings. This is not a verified physical-key result. The registered
Settings global action was separately invoked. The owner subsequently completed
the physical English/Persian Super + comma and familiar Persian typing/digits/
punctuation/ZWNJ batch and reported “it works well”. These checks pass by owner
observation; issues #1 and #3 are resolved. Temporary keyboard binary/settings
copy and QML fixtures were removed after verification.

## Strata live palette and Dolphin theme evaluation

Strata 1.1.0 deliberately resets generic GTK user styling above the user-provider
priority. Release-source inspection confirmed its supported custom TOML token
themes are directory-watched and the selected theme is reapplied after changes.
Eclipse now atomically writes ~/.config/strata/themes/eclipse.toml on every
palette push. Explicit prepare-strata (also invoked by setup strata) selects
mode=theme/theme=eclipse while Strata is closed, backs up the previous settings,
and preserves unrelated root/nested preferences. It does not write Omarchy state
paths, replace style.css or require a watcher process of our own.

The initial restart-only evaluation (superseded by the live-style cutover below)
used generated XDG_DATA_HOME/color-schemes/Impasto.colors and
dolphinrc [UiSettings] ColorScheme=Impasto, preserving other settings. The
internal scheme ID follows the existing Qt/KDE theme convention, not a broad
rename. qt6ct palette/config replacement now triggers its directory watcher.
Upstream inspection found a three-second debounce, but Dolphin's explicit
KColorSchemeManager palette is app-owned and is not live-managed by qt6ct.
There is no inspected supported external reload endpoint for this combination;
no invented D-Bus signal, invalid scheme workaround or automatic restart added.
Close/reopen Dolphin to apply a changed palette.

Target backup: ~/eclipse-backups/file-manager-theme-20261031-163421/.
Target already had Strata 1.1.0, Dolphin 26.08.2 and qt6ct 0.11; no packages were
installed. Generated/selected the native Strata theme while both file managers
were closed, then launched test windows. Using the real desktop palette IPC,
switched Catppuccin Mocha → Latte and restored Adaptive. Screenshots visually
confirmed Strata changed dark → light → adaptive in the same PID (165171).
Dolphin kept its previous colors live, then picked up light/adaptive after
closing/reopening the test process. Both apps' surfaces/text/selection/icon
colors were inspected; not every widget or document syntax theme is covered.

Default inode/directory remains io.github.lgse.Strata.desktop. Portal routes
were byte-compared against the backup and remained unchanged. No file-manager
association/portal setup command was run for this theme-only deployment. The
owner's adaptive palette was restored. Regression coverage checks preference
preservation, absent-Dolphin behavior, malformed KDE config protection and live
Strata token replacement without rewriting settings. Final local/target syntax,
17 Python regressions and Lua keyboard migration passed; settled shell status
and repeat preview were healthy. Owner visual acceptance remains pending in #2/#4.

## Native file-manager live style and materials — 2026-11-01

Focused target backup: `~/eclipse-backups/native-material-final-20261101/before.tar.gz`;
earlier material backup: `~/eclipse-backups/native-material-20261031-173352/`.
Backed up user shell/input/application config, Strata config, Dolphin preferences,
activation files and compiled style before staging the focused changes. No
system packages, boot files or development-workstation desktop config changed.

Built and installed the Qt6 Widgets style through `setup dolphin` on the dedicated
Arch laptop (Dolphin 26.08.2, Strata 1.1.0, GTK 4.24.1, Hyprland 0.56.2).
The build completed; optional Vulkan headers were absent, not required by this
Widgets plugin. Removed temporary style diagnostic code before the final build.
Repaired and exercised both installed desktop entries through gtk-launch;
GLib's key-file escaping had previously rejected them and used the packaged
unstyled entries instead. One initial reopen loaded the plugin.

Actual desktop palette IPC switched Mocha → Latte in the same Dolphin PID 4206
and Strata PID 4227. Captures showed live dark/light surfaces, text/selection and
accent-following rounded Dolphin folders, with inherited document/device icons.
Atomic state replacements were consumed by the already running style.
No application restart was used for these transitions.

Rendered the actual AppearanceSection files tab in a disposable QML window using
the repository's relative-import scanner. Its actual SettingsService changed
Classic → Liquid → Classic → Glass, with saved material state and the main shell
propagating it to both running apps. Settled captures showed opaque Classic and
blurred Liquid backgrounds with opaque content; Glass was also visually inspected.
Game mode on kept effective material Classic despite selecting Glass; off restored
Glass. Restored Adaptive palette, Glass material and Game mode off. Strata remains
the inode/directory default. Portal provider selection was not changed; only its
per-user activation environment was scoped to the GTK blur opt-out. Existing
chooser flows were not repeated in this pass, so their material appearance is not
claimed as verified. Optical refraction and every Dolphin dialog are not covered.

During direct file deployment, executable modes were initially lost on two scripts;
restored source modes before successful end-to-end palette checks. Production
setup's atomic put already preserves source modes. Removed the disposable QML
smoke after use. Local and target `setup check` passed. System Python ran all 19
Python regressions successfully; Lua keymap migration passed. The mise Python
test run lacked PyGObject (`gi`), so that environment cannot run the VPN tests.
Owner visual acceptance is still pending; these observations do not close the
unrelated full-desktop/hardware gates below.

## Dolphin removed by owner decision — 2026-11-01

The owner rejected Dolphin after the live-style trial and selected removal,
not optional support. Removed its Qt plugin sources/metadata, state writer,
launcher/desktop entry, setup verb/extras build and generated icon dependency.
Removed Dolphin-only scheme generation and regression cases while retaining
shared KDE/qt6ct palette generation and preference-preservation coverage.
Settings now says File manager and describes Strata only; saved Ground values
and Strata's native theme, CSS and GTK blur opt-out are unchanged.

Target recovery archive: `~/eclipse-backups/dolphin-removal-20261101/before.tar.gz`.
The package-removal preview contained only Dolphin. Noninteractive polkit
authorization was unavailable, so a visible sudo/pacman terminal was opened on
the target. Subsequent pacman query confirmed Dolphin absent; no recursive
dependency removal was requested. Removed the dedicated compiled style, build
cache, generated soft icon themes, named scheme, style state, Dolphin preferences
and application cache/data after backing them up. Shared KDE/Qt packages remain.

Deployed the focused Strata-only changes to the target checkout and user shell.
Strata remained running as PID 4227, changed to Latte through actual desktop IPC,
and was visually inspected with blur and opaque text/icons after removal.
Restored Adaptive afterward. Local and target `setup check` passed, as did all
16 remaining Python regressions under system Python. Prior Dolphin trial
sections above are historical evidence, not current support requirements.

## Plugin source download refinement — 2026-11-01

Owner's plugin retry remained at 0/5 cloning Hyprland. Inspected actual Kitty
surface and Git children: about 42 MB received, with 112 KiB growth over a ten
second sample, not compilation or a password prompt. The original clone later
failed with curl 56 connection reset/early EOF. The owner's command saved output
to `~/eclips-plugin-install.log` (without the second e), which was inspected.

Pinned hyprpm 0.56.2 source confirms release branches bypass its shallow-clone
optimization and subprocess output is buffered until completion. Eclipse now
prepares the exact installed/running commit with depth=1 and pinned shallow
submodules, exposing Git progress directly. The supported --hl-url points
hyprpm at that local cache; child-only Git URL mappings keep submodule copies
local. Installed/running ABI/revision mismatches stop before fetching.
No global Git changes, unchecked mirrors or disabled TLS verification.

Real local Git regression ran on both development machine and target: requested
older commit instead of newer upstream HEAD, confirmed depth=1, moved root and
module upstreams offline, reused cache and recursively cloned/reset the pinned
root/module through the same operations hyprpm uses. Invalid revision rejected
before tree creation. All 18 local Python regressions and local/target syntax
checks passed. Setup dry-run also ran. This proves source preparation/handoff,
not completed plugin compilation/loading.

Backed up target setup as `~/eclipse-backups/plugin-setup-before-20261101` and
staged the focused helper/setup/docs/tests in the target checkout. A real GitHub
shallow source download on target still failed with a TLS unexpected-EOF/curl 56
error. Reduced transfer volume and visibility do not establish repaired network
throughput. No new privileged header/plugin build was started during this check;
plugin loading and effects remain unverified.
An additional child-scoped HTTP/1.1 fetch did not complete within four minutes;
stopped that diagnostic Git process tree explicitly after the SSH timeout left
it running. No HTTP version override was adopted. This is not proof that HTTP/2
caused the failures. The exact target commit was still absent afterward.
A real exact-source preparation on the development machine also failed to
complete within five minutes. No completed upstream snapshot or plugin build
is claimed. The deterministic real-Git fixtures establish the code path's
correctness, while live GitHub throughput remains an external blocker.

### Successful installation after network change — 2026-11-02

Owner reports installation completed on a phone hotspot, then returned the
laptop to the previous network. Reconnected and observed hyprpm list with both
dynamic-cursors and HyprGlass enabled. The current Hyprland session's plugin
list shows dynamic-cursors 0.1 and hyprglass 0.11.0 loaded; configerrors is empty.
Shell status is healthy with Adaptive palette and Game mode off. Saved settings
have shakeToFind=true and windowGlass=false. No effect preference was changed.
Installation/loading now passes on target; physical shake-to-find and visual
refraction acceptance remain separate. Network change success supports a
network-path contribution but does not isolate Wi-Fi/router/ISP/GitHub cause.

The owner enabled Refraction in Settings → Windows and reported that it works
very well. Visual refraction is accepted by owner observation on the target.
This does not establish physical shake-to-find acceptance.

## Unified application and Quickshell materials — 2026-11-02

Owner selected exactly two material domains and explicitly accepted whole-window
fading for applications. Implemented two Appearance → Materials selectors and
removed terminal/file-manager/bar material controls and conflicting window
opacity/blur/refraction controls. Native Kitty background is 1; Strata root paint
is opaque; retired per-app generated state is removed on initialization.

Actual isolated SettingsService QML smoke exercised migration precedence for
explicit new values, old refraction, terminal, file manager, empty/frosted and
defaults; startup migrated legacy payload, preserved blur size, removed conflicting
opacity overrides and serialized only canonical keys. Saved Classic apps/Liquid
shell persisted without retired fields. No source-text/wiring tests added.

Target backup: `~/eclipse-backups/unified-materials-20261102/before.tar.gz`.
Focused QML/backend/Kitty/Hyprland files deployed with original modes and atomic
file replacement. Laptop's previous Liquid app preferences/refraction migrated
to windowMaterial=liquid while surfaceStyle=classic stayed unchanged. Actual
Materials section rendered with exactly two selectors. Native Settings inspected
with Liquid shell; class exclusion/tag observed in actual clients. Captures
showed opaque Classic Strata/Zen and shared Liquid Strata/Zen, plus Liquid Kitty.
Glass apps and independent Liquid shell were inspected. Native shell Liquid is
frosting, not HyprGlass refraction. Capture/deck chrome changed but full interaction
coverage of every shell overlay and arbitrary third-party app is not claimed.

With only the main shell writing settings, Game mode on disabled HyprGlass;
off restored Liquid/refraction, and compositor reload restored it again.
An early dual-process SettingsService smoke caused competing writes; removed
the extra process before the sole-shell restoration checks. Final state restored
Liquid apps/Classic shell, Adaptive palette and Game mode off. Temporary QML
harness removed after use. Local setup check and all 18 Python regressions passed.

## Image defaults and media accuracy — 2026-11-02

Owner reports images opened in the browser and requests media not be affected
by the unified material. Target imv 5.0.1 and mpv 0.41 were already installed.
Common image formats had no explicit defaults in ~/.config/mimeapps.list;
xdg-mime resolved PNG/JPEG/GIF/WebP/SVG to firefox.desktop. Set explicit imv
associations for common supported image formats on target; expanded setup's
existing imv defaults list for fresh installations. Kept browser/other defaults.

Backup: `~/eclipse-backups/media-accuracy-20261102/before.tar.gz`.
Added modules/media.lua shared by static rules and each runtime material push.
It protects imv/imv-wayland, mpv, Satty, reported photo/video and true fullscreen
windows with opacity=1, no_blur/no_dim and HyprGlass exclusion tag. No extra UI
selector, package or generic browser exemption introduced.

Reproduced imv opacity .75 before editing under Liquid. After deployment,
actual xdg-open of generated PNG launched imv; observed opacity 1, no_blur=true,
no_dim=true and hyprglass_disabled tag. Inspected color-bar capture: red, green,
blue, white centers were exactly (255,0,0), (0,255,0), (0,0,255), (255,255,255).
Actual mpv image playback also reported opacity 1 and blur/dim exclusions.
Actual fullscreen state 2 transitioned to opacity 1/tag and returned to ordinary
material afterward. Game mode on/off exercised with the media viewer open.
These prove compositor rendering of the fixture, not display calibration, every
image codec or a decoded-video playback scenario. Normal browser embedded media
and PDF tabs cannot be selectively protected by compositor rules.

## Application verification checkpoint — 2026-11-03

Owner confirmed Sine appears and works after setup/cache restart in Zen's
`3b2fnfvi.Default (release)` profile (`/opt/zen-browser-bin/zen-bin`).
Generated the native Telegram archive successfully at
`~/.local/state/quickshell/eclipse.tdesktop-theme`. Owner cannot use Telegram
on the test laptop without VPN access and explicitly deferred its checks.
Theme import/reapplication and Telegram attachment/save dialog acceptance remain
unverified; do not treat generated output as successful application. No VPN
setup or network change is authorized by this deferral.

## LazyVim optional LuaRocks health — 2026-11-03

Owner's lazy.nvim 11.17.5 health output reported missing hererocks Lua/LuaRocks,
while explicitly confirming no selected plugins require rocks. Resolved target
plugin specs also showed no rockspec build/rocks requirements. Disabled the
unused optional integration with documented rocks.enabled=false instead of
installing a redundant Lua toolchain. Future rock-dependent plugins require
deliberate re-enablement/provisioning; no required dependency failure is hidden.
Reference: https://lazy.folke.io/configuration

Focused target backup: `~/eclipse-backups/lazy-rocks-20261103/lazy.lua`.
Deployed only lua/config/lazy.lua to target checkout and installed config.
Actual target :checkhealth lazy returned all OK, including luarocks disabled.
Actual Neovim wrote/reopened English/Persian lines successfully. Local setup
check passed. Initial short smoke exit interrupted Mason's stylua download;
formatter provisioning is separate from the LuaRocks health correction.
Mason log then identified missing unzip as the StyLua extraction failure.
unzip was already in Eclipse's required editor manifest but absent on target;
installed only unzip through the target's package manager (successful transaction).
After waiting for Mason's installation lifecycle and actual executable rather
than its early installed state, StyLua 2.6.0 completed and formatted a Lua sample
successfully. Final target :checkhealth lazy remained all OK. Temporary formatter
smoke script removed. This is not a complete all-language LazyHealth acceptance.

## Kitty reference cursor trail and live accent — 2026-11-03

Compared actual parsed Kitty configs on both machines. Reference: beam/no blink,
trail 10, default threshold 2 and decay .1/.4; Eclipse: block/default blink,
threshold 0 and decay .01/.05. Matched reference settings in repo and target.
Backed up target files at `~/eclipse-backups/kitty-cursor-20261103/` and deployed
only Kitty config/theme_manager.py. Reloaded open Kitty via supported load-config.
Existing shell process may retain a prior cursor-shape escape until a new prompt
session starts; new sessions have shell_integration=no-cursor as on reference.

Generated cursor/cursor_text_color in the existing live palette push. Actual
running Kitty colors changed Adaptive #977846 → Mocha #89b4fa → Adaptive #977846
without process restart. Launched actual Kitty moving-cursor preview; capture
showed accent-colored beam/trail. Parsed target options match reference timing.
Removed disposable preview script and restored Adaptive. Local/target setup
checks passed. Owner subsequently confirmed the result is good.

## Compact OMP panel — 2026-11-03

Owner approved refining the oversized panel. Previous host reserved 560×620
even with no sessions; new shared OmpService dimensions use width 520 and grow
from 164 empty to 216 choose-one, 446 selected-one, and 566 selected with three
visible rows (additional rows scroll). Errors add a separate message allowance.
Updated island and module hosts; preserved selection/polling semantics. Grouped
context and session counters with explicit unknown/historical labeling. No new
data source, account telemetry or billing inference introduced.

Target backup: `~/eclipse-backups/omp-panel-20261103/before.tar.gz`.
Actual target OMP 18.12.6 TUI launched without prompt/tools/title/session saving,
using the installed Eclipse extension and temporary cwd. Observed real idle
snapshot with zero session counters and reported context estimate; selected it
explicitly in a disposable actual-panel QML surface. Normal Ctrl+D shutdown
published ended, and the selected detail stayed pinned. Removed only that test
instance's snapshot: panel became disconnected with the same last observation.
No provider turn or paid model request occurred.

Separate in-memory, clearly labeled visual fixtures exercised working state,
four sessions with three visible rows, long names/paths, and unavailable capacity,
tokens and cost. These are UI scenarios, not evidence of a real working turn or
usage accumulation. Captures inspected real idle, ended, disconnected, working
fixture, unknown fixture and final empty actual island. Measured content height
to keep footer visible; fixed numeric grouping to avoid decimal token counts.
Initial QML inline components failed scanner resolution; replaced them with
file-scoped OmpLabel/OmpMetric, then observed Configuration Loaded successfully.
Temporary surface/status fixture removed and no fixture data written to the
production snapshot directory. Owner subsequently confirmed the deployed panel
is good; visual layout acceptance for #7 is complete. Provider-turn usage
accumulation remains outside these checks.
Final local/target setup check and the private-snapshot lifecycle/boundary
regression passed; compositor configerrors empty and actual shell status healthy.

## Owner VPN verification — 2026-11-03

Owner reports having checked VPN while a usable configuration was available
and confirms it worked. Accept the exercised everyday VPN workflow by owner
observation; do not require repeating it solely for assistant observation.
Protocol, import/manual path, DNS and routing scenarios were not specified,
so this confirmation does not establish every protocol/path or leak protection.
No credentials, private keys or live network inspection requested.

## Rounded geometric wordmark selection — 2026-11-03

Owner kept the original celestial emblem, dark background and pale-gold colors,
and selected lettering option 1 after comparing rounded geometry and C059 Roman.
Updated canonical wordmark SVG and identical Quickshell/SDDM copies, regenerated
Plymouth wordmark.png (1200×187) with librsvg, and rebuilt the static splash
composition with rounded letters. Inspected the rendered 1920×1080 composition.
Only lettering changed; original emblem assets and Plymouth behavior untouched.
Historical Plymouth renderer captures still show angular letters and are labeled
as historical in SPLASH.md. No live boot theme/default, SDDM files, initramfs,
bootloader or running development desktop modified. Actual target boot and
login-screen acceptance remain pending.

## Login preview identity and authentication-state correction — 2026-11-03

Owner reported missing selected background/emblem, misplaced lettering and a
spinner after submitting a real password in test mode. Actual target capture
showed the inherited painting and top-pinned wordmark; no emblem existed in
the theme. This was a missing login-theme cutover, not failed image decoding.
SDDM GreeterProxy sends login to a daemon socket; test mode has no valid socket
and therefore no login success/failure reply to clear the old theme's spinner.

Replaced inherited painting with selected dark gradient; added original emblem,
grouped rounded wordmark below it and reduced/repositioned clock to avoid
collision. Fixed dark/pale-gold greeter tokens. Removed obsolete painting asset.
Test mode is detected through Qt.application.arguments: banner warns of preview,
password submission clears input with explanation and never starts authenticating
or calls SDDM login. Power controls disabled; real login remains SDDM-owned.
Socket disconnect clears busy state and password. Informational messages are
muted rather than authentication-error red.

Target checkout backup: `~/eclipse-backups/login-preview-20261103/checkout-theme.tar.gz`.
Updated only checkout theme, not installed /usr/share/sddm or any service/boot
configuration. Restarted actual sddm-greeter-qt6 --test-mode in the live laptop
desktop. Captures showed gradient/emblem/wordmark at rest and awake. Injected
dummy letter/Return through Hyprland: explanatory preview message appeared,
field cleared and no loading spinner. No real password used by assistant.
Preview logs had no QML load/missing identity errors; absent user face uses its
existing initials fallback. Local/target setup checks passed. Actual PAM login,
wrong-password behavior and session startup remain unverified by this preview.
Owner subsequently confirmed the corrected preview is good. Login visual
acceptance is complete; this is not authorization or evidence of live deployment.

## Approved login-theme-only deployment — 2026-11-03

Owner explicitly authorized only the login-theme deployment. Target SDDM already
active with /etc/sddm.conf.d/10-impasto.conf selecting Current=impasto. Preserved
that internal path and configuration. Backed up installed theme/configuration at
`~/eclipse-backups/sddm-deploy-20261103/`; `theme/` is a full copy of the previous
theme, `replaced-theme/` is the old directory moved aside, sddm-config.tar.gz
preserves config, and service-before/after record the unchanged PID/state.

Prepared a root-owned 0755 directory with 0644 theme files, replaced only
/usr/share/sddm/themes/impasto, removing obsolete painting by directory cutover.
Byte-compared every installed file to approved checkout and configuration to
backup. Both passed. Actual test-mode greeter loaded from installed path and
rendered approved gradient/emblem/rounded wordmark; closed that preview afterward.
SDDM stayed ActiveState=active/MainPID=600. No PAM, session entries, bootloader,
Plymouth/initramfs or service enablement/restart commands used; no logout/reboot.
Manual wrong-password rejection, correct login and desktop startup remain pending.

Rollback if needed: from SSH or a text console, move the deployed theme aside
and restore the backup's `theme/` to /usr/share/sddm/themes/impasto as root. No
configuration rollback is needed because its bytes were unchanged. Do not
restart SDDM while an unsaved desktop session is active.

Owner subsequently reports the login works after accidentally restarting the
laptop. Accept successful real login/session return after reboot by owner
observation. Separate wrong-password rejection was not explicitly reported.
The restart explains the dropped SSH connection; it does not verify the new
Plymouth theme, which was not deployed in this login-only change.

## Selected Plymouth deployment — 2026-11-03

Owner authorized continuing with the selected splash. Inspected target: GRUB,
unencrypted ext4 root, vfat /boot, kernel 7.2.11-arch1-1, one linux default preset,
Plymouth impasto. Existing command line already has quiet splash; existing
impasto.conf drop-in inserts plymouth after udev. No hook/cmdline changes needed.

Recovery archives in `~/eclipse-backups/plymouth-review-20261103/`: before.tar.gz
contains old theme, config, working initramfs/kernel/microcode and GRUB output;
grub-inputs.tar.gz includes grub.d/default drop-ins. Preserved working initramfs
as `/boot/initramfs-linux-before-eclipse.img` and byte-compared before proceeding.
Installed only /usr/share/plymouth/themes/eclipse and selected Theme=eclipse.
Built with mkinitcpio -k /boot/vmlinuz-linux -g /boot/initramfs-linux-eclipse.new
--nopost using existing configuration. Build completed including plymouth hook.
Extracted new image and byte-compared descriptor, script, all runtime PNGs and
Plymouth config against selected sources before replacing the normal image.
Old image remained in place until those checks passed.

Final image SHA256 e6c6f458e183fcb369e51427c77f9be638965e97a392b447374c5b58284ede0f;
recovery SHA256 cb83849bb8b0455f287ee7efdc6751308c785c46c1a96a3e0a4b5a290200c501.
Both read-back checks passed. Kernel, GRUB output/defaults/drop-in, mkinitcpio
config/drop-in/preset hashes unchanged. /boot has about 720 MB free afterward.
No kernel/package update, GRUB regeneration, PAM/SDDM change, live Plymouth
daemon or reboot performed. Real splash/boot/login handoff acceptance pending.
Build log, extraction listing and checksums retained with recovery archives.
GRUB temporary recovery-image instructions are in SPLASH.md.

## Centered identity and continuous activity refinement — 2026-11-10

Owner requested removal of the login clock, a centered emblem and continuously
playing activity animation instead of progress-driven motion. Removed SDDM
clock/date component/timer and unused clock tokens. The emblem itself is at the
screen center with the selected wordmark below; account/session controls and
preview-only authentication handling remain. This does not remove the desktop
bar clock or change the shell lock screen.

Plymouth's emblem is centered at rest, with prompt elevation retained. Outer
meridians move/fade continuously from the refresh callback, independent of boot
progress; removed percentage-fill sprites/callback and obsolete progress assets.
Images are still scaled only at initialization. Shutdown/reboot uses the same
loop and a non-overlapping mode label. Regenerated the static composition.

Actual Plymouth script module rendered in Bubblewrap private network/PID/mount
namespaces with an extracted Xvfb binary, private PTY and software X11 renderer.
Frames 1.5 seconds apart differed without any boot-progress input; emblem stayed
centered. Visually inspected boot, shutdown and dummy-password layout with status
and diagnostic text. The dummy password client was canceled by daemon quit, not
submitted; no authentication pass is claimed. No theme runtime errors observed.
Actual SDDM test-mode greeter rendered on private Xvfb at 1280×720: clock absent,
centered emblem/wordmark, account controls below; dummy submission explained
preview-only authentication and returned control. Local setup check passed.

Target SSH at 192.168.4.74 timed out after reboot; these refinements are checkout
changes only. Installed laptop login/theme/initramfs still have the previous
version until reconnection and scoped deployment. No live development desktop,
Plymouth default/daemon, bootloader or initramfs was modified. Temporary renderer
scripts/extracted display binary were removed after verification.

### Target deployment after reconnection — 2026-11-10

User demonstrated normal SSH working. A subsequent interactive Bash SSH
connection succeeded; this does not establish the cause of earlier timeouts.
No SSH, VPN, firewall or routing configuration was changed for deployment.
Confirmed kernel and previous image/recovery hashes matched the earlier rollout.
Backed up installed SDDM/Plymouth themes and the then-current initramfs under
`~/eclipse-backups/centered-activity-20261110/` (root-owned, mode 0700).

Deployed only centered SDDM Main.qml/theme tokens and continuous-activity
Plymouth script/descriptor; removed obsolete clock/progress assets. Built the
same kernel into /boot/initramfs-linux-centered.new with existing configuration
and --nopost. Extracted it and byte-compared all runtime theme assets and
Plymouth config before replacing normal image. Build and all comparisons passed.
New image SHA256: 90e563880071c869cef95fb8ace1c486e4c614200444b37d60534255421d8be5.
Original recovery image remains cb83849bb8b0455f287ee7efdc6751308c785c46c1a96a3e0a4b5a290200c501.
Kernel, GRUB, recovery image, Plymouth selection, mkinitcpio inputs/preset and
SDDM configuration hashes unchanged. SDDM PID remained 573 throughout.
Installed QML/script match staged files; clock/progress assets absent. Target
setup check passed. No SDDM restart, logout or reboot performed. Manual real
boot/activity/login handoff verification of this revision remains pending.

## Larger login emblem and depth-layered orbital bands — 2026-11-10

Owner rejected the small login emblem and drifting/pulsing ring motion. After
review, requested orbital rings moving in front of and behind the emblem.
Increased centered SDDM emblem from 120 to 256 UI-scaled pixels and lettering
from 240 to 300, preserving account/control separation. Canonical emblem stays
unchanged. Replaced the two flat ring sprites with paired front/back projections
of two inclined precessing circular bands. Depth sign splits each segment at
the emblem's plane: far halves below the opaque emblem, near halves above it.

Original deterministic render-orbits.py generates 64 paired 400×400 PNG frames
with librsvg. Plymouth caches/scales them on initialization and swaps references
every six refresh callbacks; no refresh-time image rotation/allocation. Loop
wraps continuously, without progress input, drift or pulsing. Moved lettering
below the orbit canvas and elevated password state further to preserve spacing.
Removed superseded flat-ring sources/rasters and updated static splash artwork.

Actual Plymouth and SDDM test-mode rendered in private Bubblewrap namespaces,
private Xvfb/PTY and software renderer. Inspected four orbital frames one second
apart, password layout, enlarged login rest/awake and dummy submission. Near
bands cross the central disc; far bands are occluded. Dummy login returns the
preview explanation without authenticating. Both renderer processes completed
and local setup check passed; generator syntax also checked. No live workstation
configuration, service, network or boot image changed.

Deployment attempted through previously working SSH service, but it was already
in automatic reconnect and did not execute the preflight. Stopped the stale
reconnect loop; fresh interactive-Bash SSH also timed out. No part of this
revision reached the target. Installed laptop still uses the previous centered
small-emblem/drifting-ring revision. Enlarged identity/orbital revision is ready
in checkout; target deployment and owner animation acceptance remain pending.

Owner accepted the orbital preview and explicitly requested deployment. Two new
SSH attempts (multiplexed and normal interactive Bash, without root/network
changes) timed out before authentication. Prepared a self-contained transfer
bundle at /tmp/eclipse-orbit-deploy.tar.gz containing approved themes, payload
SHA256 manifest and a guarded deploy.sh. Script syntax and unprivileged --plan
passed; --apply has NOT run. Apply requires the designated root UUID, unchanged
kernel and known current/recovery image hashes; backs up installed state,
replaces only theme directories, builds/extracts a temporary initramfs, compares
every theme payload before cutover, and verifies configuration/recovery hashes
and SDDM PID remain unchanged. It never reboots or modifies SSH/network settings.
Target deployment and actual boot rendering remain pending manual handoff.

Regenerated handoff on 2026-11-12 at
`~/.cache/eclipse/orbit-deploy-20261112.tar.gz` after /tmp bundle disappeared.
Archive SHA256: c294096a76436d131d599226110f133f0dd9604c5a2bc98496678e6d99baa0b8.
Deployment script passed Bash syntax; read-only --plan verified payload checksums
both in the source bundle and after archive extraction. These checks do not
exercise privileged --apply. No target files changed; fresh target inspection is
required if its guarded identity/kernel/image checks no longer match.

After owner moved both machines to the same network, workstation Wi-Fi became
192.168.4.157/24 and 192.168.4.74 routed directly over Wi-Fi, not the VPN.
Authenticated target preflight matched designated root UUID, kernel 7.2.11-arch1-1,
known kernel/current/recovery image hashes. SDDM active, PID 564; /boot had 720 MiB
available. Copied approved archive and verified remote --plan successfully under
`/home/arsalan/eclipse-orbit-stage-h3Pz3ULc/orbit-deploy-20261112/`.
Two fresh SSH apply connections then timed out before authentication despite
a reachable neighbor entry. Submitted apply through the earlier authenticated
session as well; its completion is not yet observed. Do not infer deployment
success or blindly repeat apply: inspect session output/backup/image state first.

Existing authenticated session subsequently accepted sudo and completed apply:
`ORBIT_DEPTH_DEPLOYED`, backup
`/home/arsalan/eclipse-backups/orbit-depth-g42MjTv7`.
mkinitcpio built successfully; script extracted the temporary image and compared
every Plymouth payload file plus Plymouth config before atomic cutover. Kernel,
GRUB, original recovery image, mkinitcpio inputs/preset, Plymouth selection and
SDDM config all passed unchanged-hash checks. SDDM PID check passed (564).
No reboot/logout/service restart occurred. Local ./setup check passed all five
syntax phases. Actual new boot/shutdown motion and login acceptance remain owner
checks; previous isolated renderer evidence is not a real-boot observation.
Postcheck compared every installed SDDM payload file successfully; SDDM remained
active with PID 564. New normal image SHA256:
36005164b2b862052e10ba4ed88fa98161710b2d459e1e59266febbc18a71edf.
Recovery hash still cb83849bb8b0455f287ee7efdc6751308c785c46c1a96a3e0a4b5a290200c501.

Owner subsequently confirmed physical acceptance of this deployed revision:
orbital motion looks correct, larger login emblem looks correct, and login
returns to the desktop. This is owner-observed boot/login evidence, not a remote
renderer claim. Separate shutdown presentation and unrelated hardware scenarios
are not implied by that confirmation. SSH session later exited 255; no new
deployment failure was reported.

## Physical screen-edge acceptance — 2026-11-12

Owner confirmed on the test laptop that the note-deck editor opens without
crashing or leaving Settings stuck, and changed note content and placement persist
after reopening. Owner also confirmed that the edge audio spectrum responds to
playing audio and its placement controls work. No problems were reported.
These are physical owner-observed checks, complementing the earlier isolated
service and target deployment evidence; no multi-monitor behavior is implied.

## Idle action investigation — 2026-11-12

Owner clarified that automatic idle actions did not activate with no video or
input; this was not a report of video interruption. Target saved timers were
lock/screen/suspend 1/2/3 minutes. Actual shell was qs 0.3.2 PID 743; no protocol
initialization error was found. A harmless two-second IdleMonitor probe received
both input-only and inhibitor-respecting events on the target compositor.
Isolated production IdleService with inert power-action stubs registered all
three configured notifications, including after asynchronous settings loading.

Temporarily added a read-only idleProbe IPC target to installed Commands.qml;
this hot-reloaded the shell. Effective values were 60/120/180 seconds, enabled.
Subsequent live snapshot observed lock/screen monitors idle and LockService.locked
true. Owner confirmed the laptop then suspended and was woken/unlocked. System
journal confirms suspend at 10:01:47 and successful resume at 10:03:02. Actual
panel DPMS state was not captured; an idle screen monitor alone does not prove it.

Restored installed Commands.qml byte-for-byte to checkout (SHA256
f812d464ea8e423bff401c9b488a30c18a49d5ad57ff0181ca1e61b8cfc6469f), confirmed temporary
IPC absent and probe directory deleted. Removed local askpass helper. No timer,
network, power policy or permanent source change was made. Initial failure cause
remains unresolved; hot reload may have altered conditions. Do not claim a fix
or a clean-start verification. Playback inhibition remains unverified.

After owner provided an awake/unlocked test window, generated a silent synthetic
640×360 local test clip and launched mpv with --no-config, Wayland GPU output,
fullscreen and --stop-screensaver=yes. During a 74-second probe with no input,
input-only IdleMonitor became idle while inhibitor-respecting monitor did not.
mpv IPC reported core-idle=false at the end; playback continued beyond the saved
one-minute lock delay and monitor eDP-1 dpmsStatus remained true. This verifies
actual mpv Wayland inhibition, not Zen/portal behavior or waiting past every
configured delay. Player exited via cleanup; temporary video/probes were deleted.
Saved timers remained 1/2/3 minutes and the local askpass helper was removed.

Owner then explicitly confirmed a fresh-login check after reboot: with no media
or input, automatic lock at one minute, screen-off at two and suspend at three
all worked; wake/unlock succeeded. No diagnostic/reload was introduced during
that clean-session check. Close the reported idle investigation as currently
working with original cause unidentified, not as a code fix. No permanent
implementation change or regression test is warranted without an identified
defect. Zen/portal-specific inhibition is outside the mpv result above.

## Isolated home-file recovery scenario — 2026-11-12

Ran actual setup sync, sync --restore, files keep and uninstall against a copy
of current home/ and setup in a disposable Bubblewrap filesystem/network/PID
namespace. Only the case directory was writable; /usr and /etc were read-only,
no host home or runtime bus was mounted, /boot was absent, and IMPASTO_ROOT
pointed to the disposable system directory. No command stubs were used.

Behavioral assertions passed: pre-existing Kitty configuration backed up on
first sync; subsequent source update preserved an edited .bashrc and offered
incoming content as .new; user deletion respected until explicit --restore;
files keep removed the pending .new without losing the personal edit; uninstall
restored original Kitty configuration, retained edited .bashrc, removed unedited
shell files and removed the home manifest. Result: RECOVERY_SCENARIO_PASSED.

This is home-file deployment/update-conflict/recovery proof, not actual setup
update fetching, package transactions, full system installation or boot recovery.
No permanent code changes or host/target deployment occurred. Disposable scenario
and case files removed after recording results.

## Disposable VM preparation on test laptop — 2026-11-12

Owner requested VM testing on the test laptop rather than daily workstation and
approved downloads, new VM files, guest-only disk formatting/install/update and
recovery. Target has 15 GiB RAM, VT-x/KVM user access, about 835 GiB free, AC online
and QEMU 11.1.2/UEFI/graphical components already installed. No host package
installation is required or performed on either machine.

Created private directory
`~/.cache/eclipse/vm-validation/arch-install-4HjukhWt/` on the target with new
64 GiB sparse arch.qcow2 and private OVMF variables. Prepared 4-vCPU/4-GiB launcher
with user-mode NAT, guest SSH forwarding only on target localhost:22222 and no
physical disks, shared home/clipboard/USB, bridge or firewall changes. Per-VM SSH
key stays in that directory; no workstation/account credentials enter the guest.
Guest installer refuses formatting without matching VM UUID, KVM/QEMU detection,
virtual disk serial ECLIPSE_VM_DISK and exact 64 GiB size. Scripts pass Bash syntax
but have not run. Captured target boot-file hashes before any guest testing.

Official Arch 2026.11.01 ISO download initially timed out at about 76 MiB; resumed
from another official mirror with SHA256 and Arch keyring signature verification
required before boot. Verification/download outcome still pending at this record.
No VM boot, guest install or Eclipse system test is yet claimed. Existing target
Eclipse files, boot images, services and saved power timers remain unchanged.

Diskless QEMU/KVM smoke test started with the proposed 4 CPUs/4 GiB, queried
QMP query-kvm and returned enabled=true, present=true, then exited cleanly.
Transferred source-only Eclipse archive to the private VM directory and verified
SHA256 82a38b3f07838ec3a79004441fc9b18e9bfaa7e597aec7712165e145437c0d75.
This establishes emulator/source prerequisites, not installed guest behavior.

Owner approved a temporary sleep-blocking process for VM/download work, without
changing saved timers. Noninteractive user inhibitor was denied by logind;
authorized sudo invocation established Eclipse-VM-validation sleep:block inhibitor
PID 4563, bounded by timeout 14400 seconds. Locking remains enabled. Remove this
inhibitor when work stops; it is not a permanent power-policy change. Rechecked
all recorded host boot files: hashes unchanged.

ISO completed: SHA256 matched official
01bcdcf01af2f7d58f2794899c834770d25c9bfc945bd092b32bb66672a4a216.
Imported packaged armored Arch keys into a VM-private GPG home and obtained
VALIDSIG for official signing fingerprint
3E80CA1A8B89F69CBA57D98A76A5EF9054449A5C. Booted verified live image with KVM;
guest reports kvm, expected UUID and only the named 64 GiB vda plus ISO devices.
Initial serial guard stopped before formatting because sysfs serial path was
absent; corrected to observed lsblk SERIAL API. Guarded installer then partitioned
only guest vda and began actual pacstrap package transaction. Installation result
pending; not a passing full-install claim. Powered-off baseline/restore scripts
prepared but not run. No baseline snapshot exists yet.

First pacstrap transaction failed retrieving systemd package signature from
fastly (low-speed timeout); signature checks were not disabled. Prepared a
guest-only resume script verifying VM UUID, virtual disk serial and both mounted
guest partitions, without partition/format commands. Selected geo/rackspace
official mirrors inside live guest and resumed using cached package downloads.
Guest base transaction outcome remains pending. No Eclipse install has run yet.

Resumed pacstrap completed with package signature checks intact. Guest kernel
7.2.15, UEFI GRUB and initramfs installed; powered guest off and saved checked
baseline.qcow2 plus firmware variables. Installed guest then booted successfully,
NetworkManager/sshd active, expected VM UUID and /dev/vda2 root confirmed through
guest SSH. Live-installer and installed-system SSH host keys are recorded in
separate VM-private known-host files. Copied current Eclipse source into guest,
initialized its validation checkout, ran real full install --dry-run preview,
then started ./setup install --noconfirm with no skip flags. Outcome pending;
do not equate clean Arch baseline completion with Eclipse install success.

First full Eclipse install stopped in official-package retrieval: geo mirror
low-speed failures and rackspace HTTP 403 for sdl3. Package transaction did not
commit. Probed osbeck/moson/kernel.org mirrors from inside guest for failed
package paths; HTTP 206 range downloads succeeded. Changed only guest mirrorlist
and resumed unmodified full install, preserving cache/signature verification.
Install outcome still pending; no skip flags or disabled security checks used.

Resumed on 2026-11-14 after owner returned. Target VM was powered off; restored
the approved bounded temporary sleep hold and booted saved installed guest.
All recorded laptop kernel/initramfs/recovery/GRUB hashes still matched baseline.
Prior full install had installed official packages and most AUR packages but
failed spicetify-cli 2.46.4 in pnpm/esbuild postinstall: node: command not found.
Its AUR recipe declares go/pnpm but no Node runtime; fnm alone supplies no node
to the noninteractive build. Added explicit nodejs prerequisite in Eclipse's
pacman manifest, copied that manifest into guest and resumed full install without
skip flags. Local ./setup check passed all phases; actual build outcome pending.

Corrected full install completed successfully in the VM (exit 0, 5m59s):
nodejs supplied the missing runtime and spicetify-cli built/installed. User and
system files deployed; cursor seed built; verified OMP 18.12.6 installed; Eclipse
Plymouth selection, initramfs and GRUB rebuild succeeded. Installer correctly left
display-manager activation explicit, deferred plugins to graphical session and
reported Strata palette, Sine profile and Spotify first-use prerequisites rather
than claiming those integrations applied. No camera/IR devices exposed.
Subsequent guest postcheck could not start because host SSH timed out before
authentication. SDDM cutover, graphical boot, update and recovery are not yet
verified. VM and bounded temporary sleep inhibitor may still be running; inspect
and release the inhibitor when access is restored. Do not rerun installation
merely because the postcheck connection failed.

Guest post-install checks passed: setup check all phases, 775 installed packages,
Plymouth selection eclipse and all 128 orbital frames present in initramfs.
Explicit ./setup login --noconfirm enabled SDDM only inside guest. Rebooted guest;
SDDM greeter started successfully and actual X11 screenshot visually confirmed
installed Eclipse identity at 1280×800. QMP screendump on EGL scanout returned
no surface; captured through guest X display instead. This is real greeter boot,
not yet authenticated guest desktop login or plugin-build verification.

Controlled file:// fast-forward update scenario was correctly refused by the
installer's origin safeguard (Git resolves insteadOf before remote get-url).
Removed VM-local rewrite; actual HTTPS fork origin restored and fetch started.
No safeguard weakened and no upstream commits published. Prepared separate
same-kernel guest recovery kernel/initramfs and GRUB entry with command-line
marker; recovery boot still pending.

Authenticated disposable guest login through actual SDDM/PAM succeeded; journal
confirmed session opened, Hyprland PID 1342 and Quickshell PID 1382 from deployed
configuration. Inspected real grim desktop screenshot with bar/wallpaper and
first-session plugin terminal visibly downloading matching Hyprland sources.
Compositor configerrors empty. Deferred Strata setup then succeeded after the
first shell palette generation; portal/FileManager1 configured in guest only.
Plugin compilation/loading remains in progress, not passed. Initial timed-out
Git fetch survived its SSH caller and owned shallow.lock; did not delete its
live lock or start another writer after identifying it. Actual fetch completion
is being awaited before real-origin update testing.

Actual HTTPS upstream fetch completed (6e5cb0a, parent a7e014c). Separate guest
checkout based on upstream parent preserved current-source edits; setup update
performed real fast-forward, detected autostash conflicts and stopped before
deployment. Resolved only conflicted documentation to current-source copies,
confirmed no unmerged files and discarded the now-applied stash. Reran protected
setup update: HTTPS pull already up to date, all 98 official/10 AUR dependencies
satisfied, home/system repeat deployment reported nothing to do, exit 0. This
exercises actual pull, conflict protection, explicit recovery and install rerun;
it is not a mock local-origin success. Node v26.13.1 and Spicetify 2.46.7 execute
successfully in guest. VM-only recovery GRUB configuration passes grub-script-check.

First-session build completed and actual hyprctl plugin list showed both
dynamic-cursors and hyprglass loaded. Explicit grub-reboot recovery entry booted:
/proc/cmdline named recovery kernel and eclipse_validation_recovery=1; SDDM active.
Following ordinary boot succeeded without marker, but GRUB's automatic kernel
discovery chose the root-level backup kernel filename too. This VM-fixture naming
needs separating before claiming distinct normal/recovery paths. Guest powered
off; preserving full installed disk/firmware before baseline rollback test.
Physical laptop boot-file hashes still all match pre-VM baseline.

## Completed VM install/update/recovery verification — 2026-11-14

Moved guest recovery pair into /boot/validation-recovery to avoid GRUB automatic
kernel discovery. Confirmed distinct normal boot BOOT_IMAGE=/vmlinuz-linux with
SDDM active, then explicit recovery boot
BOOT_IMAGE=/validation-recovery/vmlinuz-linux with eclipse_validation_recovery=1
and SDDM active. Both used guest kernel 7.3.4 after real package upgrade.
This proves the recovery entry boots; no deliberately corrupted image was tested.

Powered guest off, preserved installed image/firmware, restored original clean
baseline and booted it: kernel 7.2.15, NetworkManager/sshd active, no installed
Quickshell package or deployed shell config. Restored baseline has a distinct
SSH host key, retained in separate baseline-known-hosts. Powered baseline off and
returned the retained installed guest disk/firmware to arch.qcow2/OVMF_VARS.fd.
qemu-img check passed. Installed guest remains powered off and preserved under
the recorded VM directory; clean baseline and tested baseline copy also retained.

Released approved temporary sleep-block inhibitor; systemd-inhibit list no longer
contains Eclipse-VM-validation. Removed workstation temporary authentication
helper. Physical laptop kernel, normal/recovery initramfs and GRUB hashes all
match pre-VM baseline. No workstation VM packages/config were installed.

VM slice complete: actual full package/system install (after explicit Node.js
build-prerequisite fix), graphical PAM login/Quickshell surface, both plugins,
actual HTTPS upstream update with safe conflict handling, distinct recovery boot
and clean-image rollback/boot. Local and guest setup checks passed. First-use
account/application steps and remaining physical scenarios retain their separately
recorded limits; VM results do not substitute for those.

## Browser and everyday panel acceptance — 2026-11-14

Owner confirmed fullscreen Zen video continued without automatic lock during
at least 75 seconds without keyboard/mouse input, past the enabled one-minute
lock threshold. This adds browser-specific playback evidence to the mpv result;
it does not claim every browser media/portal mode or every timeout was tested.

Owner also confirmed launcher, control centre, notifications, notes and task board
open/close correctly; a disposable task's changed status persisted after closing
and reopening. Test-task cleanup was included in the scenario. No failures or
additional observations were reported. These are owner-observed physical checks.

Owner subsequently selected no face-unlock requirement for this personal setup;
optional support remains implemented but unverified, not an acceptance gate.
Owner confirmed normal shutdown presentation looked correct, the laptop powered
off, and subsequent startup/login worked. No failures reported. Owner subsequently
explicitly excluded external-monitor workspace/transfer/hotplug/lid acceptance
from this milestone; support remains unchanged and unverified, not passed.

## Completed milestone and verification limits

1. Approved larger-emblem/depth-orbit revision is deployed and owner-accepted for
   boot, shutdown presentation, power-off and subsequent startup/login return.
   Rollback backup is recorded above. Do not change workstation networking or
   assume target state from older backups.
2. On 2026-11-12 owner explicitly omitted Telegram checks, real OMP provider-turn
   usage verification and broader VPN scenarios from remaining acceptance scope.
   These are intentionally unverified, not passed and no longer pending gates.
   This supersedes the earlier Telegram deferral; it does not remove any installed
   functionality. Sine, Neovim and OMP launch/status/layout evidence remains valid;
   everyday VPN use passed by owner report. Integrated GitHub navigation was
   removed by owner decision. Application and GitHub/VPN integration tasks are
   closed under the revised scope without claiming omitted checks succeeded.
4. Physical Persian mapping, Settings shortcut, note-deck editor/content/placement,
   spectrum, fresh-session idle actions, mpv and fullscreen Zen inhibition passed.
   Launcher/control-centre/notifications/notes/task-board open/close and task status
   persistence also passed by owner report. Multi-monitor scenarios are explicitly
   excluded from this milestone and unverified; these results do not prove them.
5. Current SDDM login/session return and depth-orbit boot presentation passed by
   owner report. On 2026-11-12 owner reported the test laptop battery is dead and
   it only operates on AC. Battery suspend/resume, low-battery and battery-drain
   scenarios are not applicable on this target in its current condition; do not
   unplug it for testing. This is a hardware limitation, not a passing battery
   test. Earlier AC suspend/resume and AC lid-close sleep/wake checks remain valid.
   Optional face auth was not selected by owner and is not an acceptance gate.
   Owner confirmed no external monitor is available and explicitly excluded
   multi-monitor workspace, window-transfer, hotplug and external-monitor lid
   acceptance from this milestone. Functionality is retained and unverified.
6. Identity choices and orbital preview are approved. Fantasy scene artwork remains
   deferred. Home-file recovery and full VM install/update/package transactions,
   separate recovery boot and clean baseline restoration passed as recorded above.

The implementation and testing milestone is complete under the owner's revised
personal acceptance scope. This closes the current project checklist, not a claim
that every supported hardware/account scenario is verified. Telegram, real OMP
provider-turn usage, broader VPN scenarios and external-monitor acceptance were
explicitly excluded. Battery scenarios are unavailable on this AC-only target;
face unlock was not selected, and fantasy scene artwork remains deferred.

## Four additional preset palettes — 2026-11-14

Added Everforest, Jade Horse, Miasma and Last Horizon using installed Omarchy
color definitions mapped to Eclipse's existing tokens. Ran actual AppearancePanel
carousel and ThemeService in a disposable Bubblewrap namespace with private HOME,
XDG config/data/state/cache/runtime, no network/session bus/Hyprland connection,
Qt offscreen software rendering. Production palette application/export code ran;
no live workstation configuration or target deployment changed.

Each preset selected successfully through ThemeService, actual panel centered on
its ID, and captured panel screenshots were visually inspected for names, daubs,
selected border/marker and text. Logs recorded expected backgrounds/accents for
all four and PALETTE_SURFACE_PASS. Final private state persisted last_horizon;
app-palette.json contained its expected tokens. Local ./setup check passed all
five syntax phases. This is isolated actual-component verification, not target
laptop deployment, physical material rendering or owner visual acceptance. No
permanent test fixture added; disposable renderer files removed after verification.

## Fresh-install OMP launcher and skill discovery — 2026-11-16

Owner reports desktop directory launch failing and Eclipse skills missing on
this fresh Arch laptop. Installed OMP reports 18.20.2. Installed launcher and
package matched the repository, but live Hyprland/Quickshell PATH omitted
`~/.local/bin`; plain `omp skill list --json` returned an empty skills list.
The launcher now resolves setup's local executable when absent from PATH.
Registered the installed package with upstream `omp plugin link` through the
new registration helper; live skill listing reports both Eclipse skills from
`omp-plugins:user`, with no warnings. No broad setup sync/install was executed.

On this laptop's actual Wayland desktop, launched real Kitty/OMP using an
isolated HOME/runtime, PATH=/usr/bin, no credentials, no tools/title/session
saving, and no submitted prompt. Observed terminal text and extension snapshots:
general launch selected the isolated `~/Work`, home launch selected `~/Work`,
and project launch preserved a directory containing spaces. Eclipse skill
autocomplete displayed both skills. Separately registered the isolated package
and launched plain OMP without `--extension`; its real TUI completion again
displayed `eclipse-desktop` and `eclipse-development`. Closed only the disposable
terminals and removed their temporary files. Kitty logged isolated-environment
D-Bus and APC warnings but all three cwd paths and skill completion were
observed. No model/provider request or authentication change was performed.

`python3 -m unittest discover -s tests -p 'test_omp_setup.py' -v`: two tests
passed, covering graphical executable lookup, cwd/argument preservation,
registration preview, existing disabled registration, and same-name collision
refusal. `./setup check`: Python/Lua/Bash/JSON/TOML syntax passed.
`./setup omp --dry-run`: retained installed OMP and registered package.
The setup source now registers after sync and after the OMP executable step,
including an already installed executable. No physical shortcut keypress or
paid-provider-turn acceptance is claimed by these checks.


## Window focus distinction — 2026-11-16

Changed SettingsService, CompositorService, WindowsSection, SettingsPanel and
WindowsPreview. Exercised actual WindowsSection in a disposable Quickshell
FloatingWindow on this laptop's Hyprland Wayland session, with isolated state.
QtTest pointer clicks exercised dimming off/on, window shadows and shadow
emphasis; slider moved signals exercised dimming 22%, opacity multiplier 80%
and inactive shadow strength 25%. Assertions passed. Observed the rendered
controls/preview in a desktop screenshot with all rows visible; no QML load
errors. The pointer-driven test was disposable, not a permanent test fixture.

Material calculations observed via the real service: Classic/Glass/Liquid at
80% inactive multiplier produced 80%/72%/60% effective inactive opacity. Game
mode produced 100% opacity and a chunk with dimming off and zero visible shadow
alpha; leaving game mode restored saved values. Profile snapshot/adopt returned
success and retained focus fields; isolated settings.json persisted them.
Hyprland readback showed dim_inactive=true, dim_strength=0.22 and distinct
active/inactive shadow alpha 0x80/0x20; configerrors was empty. These checks
exercise configuration and the rendered settings surface, not pixel-accurate
measurement of application alpha, a fullscreen video, or an actual profile UI
switch. No such unobserved outcomes are claimed.

Deployed only the five changed QML files on this laptop, preserving originals
in `~/eclipse-backups/window-focus-20261116-111317/`; no setup sync/install run.
Live shell reloaded successfully and its Settings window opened. Final compositor
readback showed the chosen default dimming enabled at 18%; additional opacity
reduction/shadow emphasis are off. Hyprland configerrors remained empty.
`./setup check` passed Python, Lua, Bash, JSON and TOML syntax. Existing unrelated
tray-icon/IPC-property/text-input warnings remain in the shell log. Removed the
temporary verification surface/state after closing its process.


## Scratchpad workspace indicator repair — 2026-11-16

Owner's two reported disappearance cases are the reproduction. Inspected real
Hyprland 0.57.2 JSON using a disposable Kitty moved to special:scratchpad:
the special workspace has no id field. Fixed HyprlandService's workspace
ingestion to exclude overlays from numbered named/occupied state.

Deployed only services/HyprlandService.qml; original preserved at
`~/eclipse-backups/scratchpad-indicator-20261116-113357/HyprlandService.qml`.
The live shell reloaded the changed file. Captured both bars with the test
scratchpad hidden and shown on each of HDMI-A-1 and eDP-1. Also rendered real
WorkspacesWidget instances on both physical monitors in a disposable Quickshell
surface; visually inspected both strips across those cases. State readback
remained finite (span 20), with HDMI-A-1 workspace 1 and eDP-1 workspace 11
throughout. Closed only the disposable Kitty and proof surface, hid scratchpad,
and restored focus to HDMI. No user windows moved or closed.

`python3 -m unittest discover -s tests -p test_workspace_state.py -v` passed.
This isolated real-QML regression covers special workspaces without numeric ids
on either monitor, legacy negative special ids, numbered occupancy and monitor
selection preservation, visibility and finite repeater span after removal.
It clears compositor IPC identity, uses offscreen rendering and temporary state;
it skips when Quickshell is absent. Initial harness attempts did not execute
the assertions; the final runner requires an explicit success marker and uses
the complete copied QML module tree so singleton discovery is real.
`./setup check` passed all syntax sections; Hyprland configerrors was empty.


## OMP ended-session list cleanup — 2026-11-16

Updated OmpService's report ingestion to filter ended rows and clear selection
and cached details only when the selected row explicitly reports ended. Removed
obsolete ended-state UI branches; disconnected-state historical display remains.
Updated the development skill's lifecycle guidance. Collector/extension storage
and provider configuration are unchanged.

`python3 -m unittest discover -s tests -p test_omp_sessions.py -v` passed.
Real-QML isolated regression covers previously ended rows, unselected shutdown,
selected shutdown, no automatic replacement, disconnected retention and final
row removal. `./setup check` passed all syntax sections.

Launched actual OmpPanel/OmpService in a disposable Wayland Quickshell surface
with isolated runtime snapshots (clearly named Verification sessions; no model
requests). Selected first, marked its snapshot ended, and refreshed: readback
contained only second with empty selectedId/null details. Inspected the actual
rendered panel: first row/details absent, second retained, Select a session
shown. Ending second yielded empty list/null details and compact height 164.
This is controlled lifecycle evidence, not a newly launched provider session.
Closed the proof surface and removed only its temporary files.

Deployed only services/OmpService.qml and bar/island/OmpPanel.qml to the laptop;
originals preserved at `~/eclipse-backups/omp-ended-20261116-135124/`.


## Bluetooth blocked-radio repair — 2026-11-16

This laptop: BlueZ 5.88 active/enabled, Intel AX201 hci0 detected and firmware
load successful. rfkill showed ideapad_bluetooth and hci0 soft-blocked (neither
hard-blocked); bluetoothctl reported off-blocked and an explicit power-on failed.
The active user's existing /dev/rfkill ACL grants write access; no permission
or group changes were needed.

Exercised real BluetoothService/BluetoothDetail in a disposable Wayland window:
initial blocked=true/enabled=false; new explicit on cleared both software blocks
and powered /org/bluez/hci0. Fixed scan sequencing after observing the first
power-on succeeded but scanning waited incorrectly for a running process. With
onBusyChanged synchronization, observed powered/enabled true, blocked false,
discovering true, and dozens of discovered devices. Power-off/on repeated
successfully; scan followed completion. Inspected actual rendered device list.
No device paired, trusted, connected or forgotten; audio/peripheral acceptance
requires the owner's chosen device and is not claimed.

Four tests in `test_bluetooth_power.py` passed (Bluetooth-only unblock before
selected-adapter power, off without rfkill mutation, failure short-circuit and
adapter-path rejection). Final `./setup check` passed all syntax sections.
Deployed BluetoothService.qml, BluetoothDetail.qml and bluetooth_power.py only;
original QML files backed up at
`~/eclipse-backups/bluetooth-power-20261116-141851/`. Installed shell reloaded,
opened actual island Bluetooth panel and observed Discovering=yes. Closed panel
after verification; Bluetooth remains on. No full setup sync/install run.


## Bluetooth pairing persistence workflow — 2026-11-17

Owner reports pairings not saved. Read-only BlueZ metadata for connected WF-C500:
Paired=yes, Bonded=no, Trusted=no. Root filesystem rw, /var/lib/bluetooth mode
0700 root:root, no pairing/storage failures in current service journal. No key
files read. Existing code only toggled connected; upstream Quickshell source
confirms Connect does not call Pair and its pair() refuses already Paired.
BlueZ 5.88 Device1.Pair checks Bonded rather than Paired, permitting the needed
explicit bonding attempt without RemoveDevice. Implemented that path with a
selected-device application pairing agent, post-pair Bonded verification, trust
verification and connect. No automatic forgetting or privileged storage edits.

Seven tests in test_bluetooth_pair.py passed: temporary Paired-but-not-Bonded
workflow, saved reconnect, missing-bond refusal, pairing failure, trust failure,
numeric confirmation rejection/acceptance, PIN/passkey validation. ./setup check
passed all syntax sections. A throwaway private D-Bus BlueZ simulator exercised
the real Gio helper/Agent1 callback protocol: requested passkey confirmation,
received explicit approval, then verified Bonded/Trusted/Connected=true. This is
protocol simulation, not evidence of hardware bonding or disk persistence.

Rendered actual BluetoothDetail with live read-only device state in a disposable
Wayland surface. Inspected WF-C500 as Connected · Temporary pairing with a
non-overlapping Save pairing button and other discovery entries with the same
explicit action. No QML load error. Deployed BluetoothService.qml,
BluetoothDetail.qml and bluetooth_pair.py only; originals backed up at
~/eclipse-backups/bluetooth-pairing-20261117-093155/. Opened installed island
Bluetooth panel successfully. Headphones remain connected, Paired=yes,
Bonded=no, Trusted=no: no physical re-pair, disconnect, trust change or reboot
performed. Physical saved-bond/reconnect-after-reboot remains unverified until
the owner invokes Save pairing with the device ready. Removed disposable proof
files and surface after verification.


## Rejected custom pairing workflow; native correction — 2026-11-17

Owner explicitly reports the prior workflow failed and was overcomplicated.
Its simulated D-Bus tests did not prove a hardware fix. Removed the custom
bluetooth_pair.py and its tests, Kitty pairing process, Save pairing buttons,
and extra labels. Replaced with native Quickshell pair/trust/connect sequencing.
Live controller was powered but Pairable=no and not bondable in btmgmt info.
After opening the corrected installed panel: Pairable=yes, Discovering=yes,
and kernel management settings included bondable. No device keys were read,
pairings removed, or headphones disconnected. Headphones were not currently
available; hardware pairing/persistence remains unverified.

test_bluetooth_pairing.py passed using the actual QML service with a controlled
device object and inaccessible system D-Bus: successful asynchronous pairing,
trust/connect only after bond, disconnect preserving bond, saved reconnect,
failed pairing refusing trust/connect and immediate rejection releasing pending
UI state. This tests lifecycle policy, not real pairing hardware or a PIN agent.
./setup check passed all syntax sections. Actual BluetoothDetail rendered without
Save pairing controls; visually inspected on Wayland. Deployed only the two QML
files, retaining originals under
~/eclipse-backups/bluetooth-native-20261117-100341/. Removed the installed custom
helper as obsolete. No broad sync/install, package/service changes or reboot.


## bluetui management cutover — 2026-11-17

bluetui 0.8.2-1 was already installed on this laptop; no package installation or
privileged operation required. Added bluetui to packages/pacman.txt for future
setup runs. Replaced BluetoothService's pairing/discovery controls with a Kitty
launch action; BluetoothDetail now shows read-only connected devices and the
power toggle plus Manage Bluetooth. Removed obsolete native pairing test files.

Actual QML button received a QtTest pointer click and invoked management. A
persistent real-surface run opened actual bluetui with WF-C500 shown trusted
and connected; inspected both TUI and simplified panel visually, including
connected battery display. Final detached launch was separately exercised:
the launching disposable shell exited while Kitty/bluetui remained visible.
WF-C500 remained connected throughout; no pairing, trust, remove, disconnect or
power action performed. This verifies UI launch/status, not a new bond/reboot
persistence test. Shell no longer competes for discovery/pairable state.

./setup check passed all syntax sections; four bluetooth_power regression tests
passed. Deployed only BluetoothService.qml and BluetoothDetail.qml, originals
under ~/eclipse-backups/bluetui-integration-20261117-103921/. Installed island
opened successfully with new connected status/Manage action. Closed only the
disposable manager windows and proof surfaces and removed temporary files.
No broad setup sync/install or commit/push executed for this cutover.


## Bluetooth paired-device quick controls — 2026-11-19

Owner selected the quick-controls scope: paired devices remain visible while
disconnected; add connect/disconnect but retain bluetui for advanced management.
BluetoothService now filters paired/bonded/connected devices, sorts connected
first, retains unnamed bonds, reports Connecting/Disconnecting, guards duplicate
actions and displays generic connection-failure guidance. No pairing/trust or
discovery/pairable mutations introduced. Panel uses this list and explicit buttons.

Real WF-C500 was Paired=yes, Bonded=yes, Connected=no. Actual panel displayed it
as Paired · disconnected with Connect; screenshot inspected on Wayland. Native
connect action reached BlueZ and showed Connecting, then BlueZ returned
br-connection-page-timeout. Device remained paired/bonded and listed; successful
hardware connection/disconnection not claimed. Added visible failure guidance
after this observation. Isolated real-QML regression passed for disconnected
paired and unnamed bonded devices, nearby exclusion, ordering/non-mutating sort,
transition status and failed-connect versus successful-disconnect handling.
Final ./setup check passed all syntax sections.

Deployed only BluetoothService.qml and BluetoothDetail.qml, originals under
~/eclipse-backups/bluetooth-quick-20261119-092015/. No full sync/install, pairing
reset or key-file access. Temporary surface/files removed. No commit/push.

## OMP scrollback reset — 2026-11-24

On arsalan, OMP 19.1.1 in Kitty 0.51.1 repeatedly rewrote the installed
Eclipse theme every two seconds while the exported source theme stayed unchanged.
An isolated HOME/PTY session using the real OMP theme API returned
`colors.btwMode must be a string or a number (was missing)`. Each rejected
theme application fell back to dark and repainted; the extension recorded its
theme timestamp only on success, so every status heartbeat retried it.

Added btwMode to the generator's existing blue color group. Record the attempted
theme timestamp before applying it, so a rejection is reported once and another
attempt requires a changed source file. Status publishing and subsequent desktop
theme changes remain enabled. Applied the focused generator/extension changes
and the missing generated color on this machine; the running session recovered
without restart. No broad setup deployment or OMP binary/config change.

`node --test tests/test_omp_theme.mjs` passed both regressions: generator color
coverage and rejected-theme heartbeat/change recovery. `./setup check` passed
all five syntax sections. Used Kitty remote control to scroll the actual OMP
window up two pages: its visible text stayed identical over six seconds (three
heartbeats), and the installed theme mtime stayed unchanged. Restored the live
view to the bottom afterward. No provider prompt or account/session database
reads. Originals: `~/eclipse-backups/omp-scroll-reset-20261124/`.

Rollback: restore the backed-up installed generator and extension; restart OMP
to reload extension code. Restoring the old exported theme also restores the
known incompatibility, so do not restore it during ordinary recovery.

## Notification history actions after popup timeout — 2026-12-09

Verified on the separate Eclipse test laptop using Quickshell 0.3.2. Popup
timeout now hides listed notifications without closing their default action.
Transient notifications still expire, and explicit removal closes notifications.

`python3 -m unittest discover -s tests -p test_notification_history.py -v`
passed the isolated real-QML/D-Bus regression for timeout, history action,
transient expiry, clear and individual removal. `./setup check` passed all five
syntax sections. Quickshell warned that its build used Qt 6.12.0 while the
laptop has Qt 6.12.1; no package changes were made.

Deployed only `services/NotificationService.qml`, retaining the original under
`~/.local/state/impasto/notification-timeout-backup.phzIZVqe/`. Inspected the
actual history panel after timeout. A real pointer click on its row delivered
the sender's `default` action and closed the panel. Repeated with
`notify-send --action=default=Open --expire-time=0`; stdout reported `default`.
`hyprctl configerrors` was empty. Removed the disposable notifications and input
helpers afterward. The daily-use workstation's installed configuration was not
changed.

Rollback: restore the backed-up service file and reload the laptop shell.

## Fullscreen volume and brightness readouts — 2026-12-09

Verified on the separate Eclipse test laptop. Readouts appear above a fullscreen
Kitty window with the clock and side capsules hidden. Inspected screenshots of
volume at 79%, brightness at 97%, and the fullscreen window after the readout
disappeared. Restored volume to 80%, brightness to 100%, and exited fullscreen.

The real-bar regression covers stacking, exit animation, interruptions by panels
and notifications, and authentication priority. The fullscreen-state regression
covers the initial client query without edge widgets and fullscreen entry/exit.
`python3 -m unittest discover -s tests -p 'test_fullscreen*.py' -v` passed both
tests; `./setup check` passed all five syntax sections. `hyprctl configerrors`
was empty. Initial smoke commands issued during shell reload returned
`Not ready to accept queries yet`; repeated volume after IPC was ready and
visually confirmed the readout. No CLI readiness fix is claimed.

Deployed only `bar/Bar.qml` and `services/HyprlandService.qml`. Originals are in
`~/.local/state/impasto/fullscreen-readout-backup.PbY0tPMb/`. Removed the temporary
live probe. No broad sync/install, package changes, or daily-use desktop changes.

Rollback: restore those two backed-up files to their respective installed
locations and reload the laptop shell.

## Microphone selection in Sound — 2026-12-09

Integrated upstream `b899690` on the separate Eclipse test laptop. Sound shows
input choices below outputs and reserves their height. A focused real-panel
pointer regression exercises input arrival, selection/checkmark changes,
removal, and unchanged output/volume/mute using isolated device fixtures.

The live test exposed a pre-existing discovery cycle: non-default inputs were
filtered on properties that only arrive after tracking, while only accepted
inputs were tracked. A temporary PipeWire remapped source was present but
untracked with empty properties. Filtering by `PwNodeType.AudioSource` removes
that cycle. A real-panel pointer click then changed PipeWire's default source
to the temporary input and updated its checkmark; output, volume and mute
remained unchanged. Restored the original default source and unloaded the
temporary module. No microphone audio was recorded or saved.

`python3 -m unittest discover -s tests -p test_sound_inputs.py -v` passed;
`./setup check` passed all five syntax sections. Inspected the installed Sound
panel with its built-in input and output selected. The laptop retains its
existing Qt 6.12.0 build / Qt 6.12.1 runtime warning; no package changes.

Deployed only `services/AudioService.qml` and `bar/island/SoundDetail.qml`;
originals are in `~/.local/state/impasto/sound-input-backup.ymfMJE96/`. No broad
sync/install or daily-use desktop changes. Rollback: restore those two files
to their respective installed directories and reload the laptop shell.

## Control-centre media and weather navigation — 2026-12-09

Integrated upstream `eb03fd9` on the separate Eclipse test laptop. A pointer
regression exercises the real cards, block signal forwarding, island and module
routing with isolated media/weather readings. It verifies cover and weather
navigation, unavailable weather leaving controls open, playback/track actions
without navigation, and disabled cards rejecting clicks.

`python3 -m unittest discover -s tests -p test_card_navigation.py -v` passed;
`python3 -m unittest discover -s tests -p test_fullscreen_bar.py -v` passed.
`./setup check` passed all five syntax sections. The installed control centre
was visually inspected, including its initial unavailable states. A temporary
silent MPRIS service supplied a media card; a real pointer click on its cover
opened the existing player detail. The weather service subsequently obtained a
real reading, and a real pointer click on that card opened the forecast detail.
Inspected screenshots of both details. Removed the temporary player and input
helpers; no packages or persistent input permissions were changed.

Deployed only `bar/island/controls/BlockFace.qml`, `MediaCard.qml`,
`WeatherCard.qml`, and `bar/widgets/DynamicIsland.qml`. Originals are under
`~/.local/state/impasto/card-navigation-backup.Ihag34j8/`, with matching relative
paths. `hyprctl configerrors` was empty. The existing Qt 6.12.0 build / Qt 6.12.1
runtime warning remains. No broad sync/install or daily-use desktop changes.

Rollback: restore those four backed-up files to their matching installed paths
and reload the laptop shell.

## Power profiles and launcher actions — 2026-12-09

Integrated upstream power-profile selection and Balanced resting tile behavior
(`d2a02f4`, `9f53c06`, `d555d24`), plain launcher arithmetic (`3050435`), and
explicit launcher action rows (`9c1fa48`, `f9754eb`) in the test laptop checkout.
Retained Eclipse's arithmetic/fallback opt-outs and existing launcher modes.

Focused checks passed after the final code/test edit:
`test_power_profiles.py`, `test_launcher_actions.py`, `test_launcher_camera.py`,
`test_backend_services.py`, and `test_card_navigation.py`, each invoked with
`python3 -m unittest discover -s tests -p <filename> -v`. `./setup check` passed
Python, Lua, Bash, JSON, and TOML syntax checks.

Power coverage uses real QML pointer interactions with an isolated power
transport: Balanced/Saver/Performance transitions, remembered target and invalid
target fallback, two/three supported profiles, external updates, daemon absence,
battery sizing, and segmented-control modes. Launcher coverage exercises real
result rendering and pointer activation, exact command argv, Unicode URL
encoding, addresses, arithmetic exclusions, blank queries, explicit/custom
prefixes, opt-outs, clipboard answer, application launch, and no execution from
typing alone. Its command-capture helper excludes the two unrelated optional-tool
startup probes rather than treating them as launcher activations.

Deployed only the affected Quickshell files, preserving installed originals in
`~/.local/state/impasto/power-launcher-backup.eX69gWF5/`. The `added-files` list
records new installed paths. No broad sync/install or daily-use desktop changes.
Hot reload initially failed to discover the new PowerDetail type. A shell
restart loaded it successfully; the existing supervisor also restarted its
instance, and the extra manually launched instance was stopped. The power page
then rendered all three profiles with Balanced selected. Compositor configuration
errors were empty. The laptop still has a Quickshell Qt 6.12.0 build against Qt
6.12.1 runtime; a crash reporter appeared during restart. No package rebuild or
claim that this compatibility warning is fixed.

Live pointer smoke switched Saver, Performance, then Balanced; `powerprofilesctl
get` confirmed each selection. The Power tile then toggled Balanced to remembered
Performance and back to Balanced; its chevron opened the profile list. Restored
Balanced. The installed launcher rendered `408` for `12 * 34`, and selecting the
answer copied `408` to the clipboard. `example.com` rendered all four address,
search, background-command, and held-terminal rows. Settings > Launcher > Results
rendered the arithmetic toggle and the beginning of the Fallbacks section.
No live arbitrary command or browser launch was needed: isolated activation tests
verify their exact argv without executing the supplied command. Battery-card
selector behavior was verified in the QML regression; the laptop's current bar
layout does not expose a battery chip. A temporary authentication lockout caused
by incorrectly formatted sudo input expired; SSH access recovered. Temporary
input helpers were removed. No persistent input permissions were changed.

Rollback: restore the backed-up files to matching paths under
`~/.config/quickshell/`, remove only paths listed in `added-files`, and restart
the laptop shell so its type cache is rebuilt.

## Capture filenames and weather units — 2026-12-09

Implemented and deployed only in the SSH test laptop's `~/eclipse` checkout and
matching installed files. The daily-use workstation's checkout and live desktop
were not changed. Target: Arch Linux 7.3.7, Quickshell 0.3.2, Wayland eDP-1.

Imported capture naming (`f978880`) and weather units (`2e32aa1`), retaining
the existing Celsius and `_impasto` defaults. Settings > Modules exposes both
selectors. Screenshot/editor, recording and camera-photo writers consume the
live suffix. Direct screen/text CLI capture queries the shell preference unless
an explicit environment override is present; it remains usable without a shell.
Weather refreshes pin each request's units and reject superseded-unit responses
before the existing queue requests the newest preference. Bluetooth pairing and
forgetting (`a0a654f`) remain excluded in favor of the accepted bluetui ownership.

After the final source/test edit, these focused unittest discovery files passed
(23 tests total): `test_capture_names.py`, `test_capture_cli.py`,
`test_camera_worker.py`, `test_launcher_camera.py`, `test_weather_units.py`,
`test_upstream_backends.py`, `test_backend_services.py`, and
`test_card_navigation.py`. `./setup check` passed Python, Lua, Bash, JSON and
TOML syntax. Weather coverage includes both units, missing fields, unavailable
readings, idle changes, repeated in-flight changes, stale-response rejection,
retained last readings and recovery. Capture coverage includes unset/default and
explicit-empty suffixes, editor saves, recording state, camera paths, shell
unavailability and CLI overrides. An initial regression-harness failure was a
stale asynchronous FileView reload; blocking subsequent log reads fixed it.

Live pointer smoke selected °F and Time alone and confirmed persistence plus an
empty `capture.options` suffix. Real `impasto capture screen` saves produced
`2026-12-09-153844.png` and `2026-12-09-153848_impasto.png` in an isolated
temporary directory. The Control Centre weather card visibly changed from 7°,
feels 3°, high/low 7°/3° to 44°, feels 37°, high/low 45°/37° after selecting °F.
A live Fahrenheit backend request also returned a valid reading. Restored °C
and Time and impasto; removed the temporary input helper and capture directory.
`hyprctl configerrors` was empty. Real recording and camera hardware captures
were not repeated in this batch; their filename paths have isolated regression
coverage instead.

Existing environment warning: Quickshell reports it was built against Qt 6.12.0
while Qt 6.12.1 is installed. No package changes were made in this batch.

Rollback files: `~/.local/state/impasto/capture-weather-backup.MlJpqiAC/`.
Restore its `quickshell/` paths under `~/.config/quickshell/` and `bin/impasto`
under `~/.local/bin/`, then reload the laptop shell. No other files need restoring.

## Network speed and wallpaper search — 2026-12-09

Implemented and deployed only in the SSH test laptop's `~/eclipse` checkout and
affected installed Quickshell files. Target: Arch Linux 7.3.7, Quickshell 0.3.2,
Wayland eDP-1 at 1920×1080. The daily-use checkout and desktop were not changed.

Adapted network speed (`9acc819`) to the retained module catalogue and resident
sampler. Rates and counters cover all non-loopback interfaces; counters describe
current interfaces since activation, not guaranteed totals since boot. The
separate IPv4 rows choose the lowest-metric usable default route and obtain its
local address without spawning a command. Missing IPv4 information does not
claim the machine is offline. No saved layout is changed by deployment.

Adapted wallpaper search (`ca56899`) without introducing collections or
favourites. Static and animated pages search names independently; the palette
page retains its own navigation. Search never applies merely from typing.

After the final source and translation edits, these commands passed:

- `python3 -m unittest discover -s tests -p test_network_speed.py -v`:
  five tests, 0.764 seconds. Includes rate/counter resets, non-loopback scope,
  route selection, missing route/address, actual service-stream ingest, detail
  rendering, existing stats consumer rendering and layout-editor placement.
- `python3 -m unittest discover -s tests -p test_wallpaper_search.py -v`:
  one production-QML regression, 1.723 seconds. Includes fuzzy/case-insensitive
  ranking, editor input, filtered navigation/Enter, no match, Escape clearing,
  page changes, palette separation, list refresh and asynchronous selection.
- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.

Live pointer smoke placed Network speed through Settings > Bar > Layout and
opened its card. The card visibly rendered download/upload rates and counters,
interface `wlp2s0`, IPv4 address and both history lines. Removed the temporary
bar entry through the layout editor; the original saved left/right lists were
confirmed restored.

Live keyboard smoke typed wallpaper searches, invoked Enter on a no-match
query without changing the current wallpaper, and applied the filtered
`0-black-moon.jpg` result with Enter. Switched pages using Down, then restored
the original `japanese-castle-full-moon.jpeg` through the wallpaper IPC. Full
static/animated/palette input edge coverage is in the isolated QML regression.
The disposable uinput helper was compiled with warnings enabled, used for real
pointer/keyboard events, and removed afterward; no persistent input permission
or package changes were made. `hyprctl configerrors` was empty.

Scoped deployment backup: `~/.local/state/impasto/network-search-backup.G5PQcZke/`.
Restore its `.config/quickshell/` paths under the matching home paths and remove
only paths listed in `added-files`, then reload the shell. Hot reload loaded
this batch successfully; no shell restart was needed. Existing IPC QVariant
warnings and clipboard watcher warning remain; this batch does not fix them
or the previously recorded Qt build/runtime compatibility warning.

## Launcher alphabet and media-cover shape — 2026-12-09

Implemented and deployed only in the SSH test laptop's `~/eclipse` checkout and
affected installed Quickshell files. Target: Arch Linux, Quickshell 0.3.2,
Wayland eDP-1 at 1920×1080. The daily-use checkout and desktop were not changed.

Adapted the alphabetical launcher index (`824dca1`) to actual rendered overflow,
including fixed-height lists. The strip changes the existing selection rather
than launching an application. Case/accent-normalized sorting keeps letter
groups contiguous, with digits/non-Latin names grouped at the end under `#`.
Search, other launcher modes, short lists and By use order hide the strip.

Adapted media-cover shape (`e671e3b`) through one shared CoverArt component and
the existing Modules settings. Rectangle remains the default. Circle uses the
smaller slot dimension; transparent art and missing/loading/error fallbacks
retain each consumer's styling. Artwork does not add position-polling subscribers.
The compact media module's existing loudness ring is unchanged.

After final source and translation edits, all 14 tests passed across these
focused commands (`python3 -m unittest discover -s tests -p <file> -v`):

- `test_launcher_alphabet.py`: 1 test, 1.621 seconds; overflow/visibility, accents,
  case, pointer/keyboard selection, exact launches, last row, typing and refresh.
- `test_launcher_actions.py`: 1 test, 1.016 seconds.
- `test_launcher_camera.py`: 1 test, 3.026 seconds.
- `test_upstream_backends.py`: 8 tests, 0.041 seconds.
- `test_backend_services.py`: 1 test, 0.379 seconds.
- `test_media_cover.py`: 1 test, 3.056 seconds; saved/default preferences, rendered
  shapes including non-square slots, transparent/loading/broken/ready images,
  actual consumers, destruction and position-subscriber balance.
- `test_card_navigation.py`: 1 test, 5.065 seconds.
- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.

Live pointer/keyboard smoke selected alphabetical order, displayed the letter
strip, jumped to Z and typed a search to hide it. Media smoke used a disposable
MPRIS player with generated artwork, not real audio playback. Settings > Modules
changed Rectangle to Circle; the control-centre artwork visibly changed shape.
All retained artwork consumers and card navigation have isolated QML regression
coverage; this smoke does not claim each consumer was manually opened.

Restored launcher order `recent`, cover shape `rectangle`, bar style `island`
and the original left/right module lists. Stopped the disposable player and
removed the temporary input/player helpers. No packages, services or persistent
input permissions were changed. `hyprctl configerrors` was empty; hot reload
reported Configuration Loaded. Existing Qt 6.12.0/6.12.1 compatibility, IPC
QVariant and clipboard watcher warnings remain outside this batch.

Scoped deployment backup: `~/.local/state/impasto/alphabet-cover-backup.AAgO28Sa/`.
Restore its `.config/quickshell/` paths under the matching home paths and remove
only paths listed in `added-files`, then reload the laptop shell.

## Keyboard layout card and workspace number display — 2026-12-09

Implemented and deployed only in the SSH test laptop's `~/eclipse` checkout and
the nine affected installed Quickshell files. Target: Arch Linux, Quickshell
0.3.2, Wayland eDP-1 at 1920×1080. The daily-use checkout and desktop were not
changed. Added an optional Keyboard module and a machine-local workspace-number
display preference; existing bar layouts and workspace routing are unchanged.

After final source edits, `./setup check` passed Python, Lua, Bash, JSON and
TOML syntax. All 10 tests passed with
`python3 -m unittest discover -s tests -p <file> -v`:

- `test_keyboard_layout.py`: 1 test, 6.936 seconds. Exercises the production
  service/card/editor, missing/late main keyboard, variants and comma-containing
  names, duplicate names/index selection, reload/hotplug, in-flight event races,
  exact switch arguments, invalid selections, command failures, long lists,
  malformed device reports and no recurring polling after discovery settles.
- `test_workspace_numbers.py`: 1 test, 1.864 seconds. Exercises the real settings
  control, three-screen numbering, indicator glyphs, shared-mode locking,
  unchanged routing/focus/occupancy, profile isolation and durable reload.
- `test_workspace_state.py`: 1 test, 0.310 seconds; scratchpad/numbered-strip
  regression.
- `test_network_speed.py`: 5 tests, 0.738 seconds; existing module catalogue,
  service/card/editor and sampler consumers.
- `test_fullscreen_state.py`: 1 test, 0.543 seconds.
- `test_fullscreen_bar.py`: 1 test, 2.099 seconds.

Live pointer smoke placed Keyboard using Settings > Bar > Layout, opened its
card, selected Persian (Windows), and confirmed the compositor's main keyboard
reported active index 1. Selected English (US) and confirmed index 0. The card
visibly followed the selected layout. Settings > Bar > Workspaces changed the
numbering choice to Real and persisted it, then restored Per screen. Physical
multi-monitor numbering was not tested; three-screen behavior is covered by the
isolated QML regression. Removed the temporary Keyboard placement through the
editor and confirmed the original left/right module lists were restored.

`hyprctl configerrors` was empty. Hot reload reported Configuration Loaded.
Existing IPC QVariant and clipboard-watcher warnings remain outside this batch;
the shell log also retains an earlier crash/restart entry, not a crash during
this batch's final smoke. No packages, services or persistent input permissions
were changed. The disposable pointer helper was removed after smoke testing.

Scoped deployment backup: `~/.local/state/impasto/keyboard-numbers-backup.C4SMSXKv/`.
Restore its `.config/quickshell/` paths under the matching home paths and remove
only paths listed in `added-files`, then reload the laptop shell.

## Resting music and bar hover cards — 2026-12-10

Implemented and scoped-deployed on the SSH test laptop (Arch Linux,
1920×1080 eDP-1). The daily-use workstation's installed configuration was not
changed. Existing laptop source changes were preserved.

After the final QML change, `./setup check` passed Python, Lua, Bash, JSON and
TOML syntax. Focused Wayland regressions passed:

- `python3 -m unittest discover -s tests -p test_island_display.py -v`
  (1 test, 8.510 seconds): real Bar/BarChip/IslandRest components; grouped,
  spread, island and bezel cards; no chip widening; leave/dwell/click/mode
  cancellation; chip-to-chip ownership and position; long-label bounds;
  buttons without cards; music spectrum removal/recreation; pause/resume;
  unrelated spectrum subscriptions retained; analyser stop after linger;
  persisted settings.
- `python3 -m unittest discover -s tests -p test_fullscreen_bar.py -v`
  (1 test, 2.101 seconds): fullscreen readout and panel stacking.
- `python3 -m unittest discover -s tests -p test_media_cover.py -v`
  (1 test, 3.037 seconds): artwork pixels and shared consumer lifetimes.

Live settings opened through Super+Comma's compositor action. Visually inspected
the Island music toggle and switched it off/on, observing its persisted value.
Selected Figure > On hover and Pill in Bar > Layout, then hovered the installed
volume chip: the joined card displayed “Volume · 68%”. Repeated this visual
smoke after the final QML change. Original preferences were restored:
islandSpectrum=true, chipFigure=off, chipHover=widen. Settings was closed.

No live music playback or physical multi-monitor session was exercised; the
music analyser lifecycle was covered by isolated QML with controlled media state.
`hyprctl configerrors` was empty and shell reload logged Configuration Loaded.
Existing IPC QVariant and clipboard-watcher warnings remain outside this batch.
No packages, services or persistent input permissions changed; the disposable
uinput pointer was destroyed and its remote helper removed.

Scoped installed-file backup:
`~/.local/state/impasto/island-display-backup.twBrziJY/`.
Restore its `.config/quickshell/` files to the matching home paths and reload
the shell to roll back this deployment. No installed files were added.

## Temporary keep-awake and wallpaper lock — 2026-12-10

Implemented and scoped-deployed on the SSH test laptop only (Arch Linux,
1920×1080 eDP-1). The daily-use workstation's installed configuration was not
changed. Existing laptop source work was preserved.

After the final production-code edit:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `python3 -m unittest discover -s tests -p test_lock_idle.py -v`: passed,
  1 test in 2.142 seconds. Real lock state machine, idle monitors, controls
  catalogue and QuickTile with isolated authentication/transport. Covered all
  three idle monitors off/on, unchanged policy, zero timeouts, manual lock while
  inhibited, wallpaper latching/URL encoding, missing wallpaper without capture,
  unlock cleanup, desktop capture and nonpersistent keep-awake state.
- `test_power_profiles.py`: passed, 1 test in 2.651 seconds.
- `test_fullscreen_bar.py`: passed, 1 test in 2.101 seconds.
- `hyprctl configerrors`: empty.

Visually exercised the installed Background choices with music set to Off,
selected The wallpaper, locked through the existing IPC and inspected the real
lock surface. No runtime lock JPEGs were present. Focused the password pill and
authenticated successfully through PAM using disposable kernel input events.
Visually exercised Keep awake through the real optional-tile editor and live
second toggle page: active No idle lock, then inactive Idle as set.

Restored cover/lyrics, island bar style, original visible block placement,
2×3 toggle size and original six-toggle order. Keep awake is off and removed
from that custom list. During smoke an accidental block removal was repaired
through the existing tray; the replacement block has a new internal key and
explicitly stores the same six tiles. Settings and control centre were closed.

No physical multi-monitor session, real idle-duration suspend, or wake from an
idle-darkened panel was exercised. Missing-image privacy has isolated coverage;
the actual lock used the laptop's valid wallpaper. Existing IPC QVariant warnings
remain; the log also contained Bar.qml null-width warnings during reload/layout
transitions. No packages, services or persistent input permissions changed. The
disposable input device was destroyed and its remote helper removed.

Installed-file backup: `~/.local/state/impasto/lock-idle-backup.ZOZfXjeg/`.
Restore its `.config/quickshell/` paths under the matching home paths and reload
the laptop shell to roll back this batch. No installed paths were added.

## Lock keyboard feedback and password visibility — 2026-12-10

Implemented and scoped-deployed on the SSH test laptop only (Arch Linux,
1920×1080 eDP-1). The daily-use workstation's installed configuration was not
changed. Existing laptop source work was preserved.

After the final production-code and regression-test edits:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `python3 -m unittest discover -s tests -p test_lock_idle.py -v`: passed,
  1 test in 2.279 seconds. Extended the real lock-account harness to cover
  masked initial/new entries, reveal/hide clicks, keyboard focus, another
  surface remaining masked, clear/rest/authentication privacy, Caps warning
  priority, multiple/single layouts, missing main keyboard, malformed device
  reports, and lock-only keyboard polling. Existing wallpaper and idle cases
  also passed.
- `python3 -m unittest discover -s tests -p test_keyboard_layout.py -v`:
  passed, 1 test in 6.969 seconds; covers the keyboard service's existing bar
  consumer, layout switching, refresh ordering and hotplug behavior.

Visually exercised the installed eye button, layout feedback (English/Persian),
actual Caps Lock warning, and real PAM password unlock. The laptop normally
maps Caps Lock to layout switching (`grp:caps_toggle`); temporarily removed that
runtime option to exercise genuine Caps Lock, then restored it and reloaded
Hyprland. Earlier smoke attempts included a wrong-layout/password failure and
idle-rest gaps; contiguous input with the disposable keyboard explicitly set
to English completed authentication. The last screenshot shows the desktop.
Final `hyprctl configerrors` was empty after restoring compositor configuration.

No persistent keyboard settings, packages, services or input permissions were
changed. The disposable input device was destroyed and helper removed. Physical
multi-monitor hardware was not tested; reveal isolation used two real account
components in the isolated regression harness. The SDDM greeter was not changed.

Installed-file backup: `~/.local/state/impasto/lock-keyboard-backup.Xo2pArNL/`.
Restore its `.config/quickshell/` paths under the matching home paths and reload
the laptop shell to roll back this batch. No installed paths were added.

## Number-key quick controls and session navigation — 2026-12-10

Scoped source/deployment on the SSH test laptop, Arch Linux, Hyprland 0.57.2,
1920×1080 eDP-1. Changed only NetworkDetail, BluetoothDetail, SoundDetail and
SessionPanel in the installed shell; preserved other source and configuration.

After the final production-code and regression-test edits:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `test_panel_shortcuts.py`: 1 test passed in 3.848 s, actual QML key dispatch
  with isolated hardware/action services. Covers output/input independence,
  reordered/empty lists, missing rows, modifier guards, Wi-Fi active/saved/open/
  secured actions, radio/busy guards, focused password digits, submit/cancel/
  clearing, Bluetooth disabled/busy states, Tab/backtab/arrows, changing an
  armed session selection, double activation, Enter confirmation and expiry.
- `test_sound_inputs.py`: 1 test passed in 0.517 s.
- `test_bluetooth_devices.py`: 1 test passed in 0.279 s.
- `test_vpn.py`: 8 tests passed in 0.005 s.
- Final `hyprctl configerrors`: empty.

Visually inspected all four installed panels and their hints. Disposable kernel
keyboard input moved the real session selection with Tab and armed Log out with
3 without executing it. Selected the existing sole sound output with 1. Opened
the second, unknown secured Wi-Fi row with 2, typed a masked digit, then cancelled
with Escape without submitting or interrupting SSH. Bluetooth has no paired
hardware here: inspected its empty state and pressed 1 safely; real Bluetooth
connect/disconnect and switching distinct physical audio outputs remain untested.
Destructive actions were exercised only against isolated action recording.

Quickshell reports a pre-existing Qt build/runtime mismatch (6.12.0/6.12.1);
no package rebuild or upgrade was performed. No packages, services, persistent
input settings or permissions changed. Panels closed; disposable input device
destroyed and helper removed. Physical multi-monitor behavior was not tested.

Installed-file backup: `~/.local/state/impasto/panel-keys-backup.16xgRhU9/`.
Restore its `.config/quickshell/` paths under the matching home paths and reload
the laptop shell to roll back this batch. No installed paths were added.

## Weather icon styles and clock fallback — 2026-12-10

On the SSH test laptop, after the final code edit:

- `./setup check` passed Python, Lua, Bash, JSON and TOML syntax checks.
- `python3 -m unittest discover -s tests -p test_weather_units.py -v` passed
  all 5 tests, including the isolated real-QML service/card/detail fixture.
- `python3 -m unittest discover -s tests -p test_upstream_backends.py -v`
  passed all 10 tests.
- `python3 -m unittest discover -s tests -p test_backend_services.py -v`
  passed its consumer test.
- `python3 -m unittest discover -s tests -p test_card_navigation.py -v`
  passed its card-click/transport test.

Coverage includes Celsius/Fahrenheit refreshes and failed queries; day/night
boundaries; absent or malformed observation/sun times; automatic versus explicit
location clock fallback; unknown conditions; optional image loading and missing
images; and legacy reports without image names.

Deployed only the changed weather QML, backend, translations and registration,
plus the new `components/WeatherArt.qml`, with backups of existing installed
files. Live reload reported `WeatherArt is not a type`; restarting only the
laptop shell loaded the configuration successfully. Actual pointer checks and
screenshots confirmed the Icons selector in Modules, switching from themed
glyphs to colour artwork on the control-centre card, and current/hourly artwork
in the weather detail panel. Missing-image and report compatibility were checked
in the isolated QML fixture; live bar/glance rendering was not inspected separately.

Restored `weatherIcons` to `glyph`; location remains `tehran` and units `m`.
Panels closed, disposable input device destroyed and pointer helper removed.
`hyprctl configerrors` returned no errors. The pre-existing Quickshell Qt
build/runtime mismatch (6.12.0/6.12.1) and IPC warnings remain; no packages or
services were changed. No daily-use installation changes.

Installed-file backup: `~/.local/state/impasto/weather-art-backup.n8ihwd7t/`.
To roll back, restore its `.config/quickshell/` files to matching home paths,
remove the newly added `.config/quickshell/components/WeatherArt.qml`, then
restart the laptop shell.

## Notification delivery rules and temporary pictures — 2026-12-10

On the SSH test laptop, the isolated new policy fixture first failed on the old
service: `Unknown setting: notificationRules` and `Wrong popup policy at case 0`.
After the final code edit, all of these passed:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax.
- `python3 -m unittest discover -s tests -p test_notification_rules.py -v`:
  private-D-Bus delivery matrix, transient lifetime, critical/DND interactions,
  picture survival after source deletion, fresh-process restoration and cleanup.
- `python3 -m unittest discover -s tests -p test_notification_history.py -v`:
  history action after popup timeout, transient expiry and explicit removal.
- `python3 -m unittest discover -s tests -p test_fullscreen_bar.py -v`:
  real-Wayland notification/OSD stacking and interruption.

The first live settings load caught unsupported object-spread syntax in QML;
replaced it with the existing object-copy convention. Live pointer checks then
confirmed all four application selectors persist the expected rule and Default
removes it. Silent added an entry without a popup; Mute and Popup only did not
enter history. The control-centre history visibly retained a disposable picture
after deleting its original file. Clearing the three disposable entries removed
the copied picture. This also exposed a timer callback using an already-destroyed
timer; the fix clears the reference before destroying it, and both notification
tests now reject TypeError output. Repeated live expiry and history clearing after
the final reload produced no new lifecycle error.

Final state: empty `notificationRules`, Do not disturb false, panels closed,
disposable input helper removed and no retained test pictures. `hyprctl
configerrors` returned no errors. Existing Qt build/runtime mismatch and IPC
warnings remain; no package, permission or service changes. Daily-use installed
files were not changed.

Installed-file backup: `~/.local/state/impasto/notification-rules-backup.ll8CopJX/`.
Restore its five `.config/quickshell/` paths under the matching home paths and
reload the laptop shell to roll back. This batch added no installed source paths.

## Transient system-state feedback — 2026-12-10

After the final production-code edit, checks on the SSH test laptop passed:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax.
- `python3 -m unittest discover -s tests -p test_state_feedback.py -v`:
  startup silence, microphone state versus source replacement, device notices,
  radio coalescing, Keep awake/focus/Night light, Caps refresh and lock-screen
  suppression, three delivery modes, DND and transient history exclusion.
- `python3 -m unittest discover -s tests -p test_keyboard_layout.py -v`:
  production keyboard-module behavior.
- `python3 -m unittest discover -s tests -p test_fullscreen_bar.py -v`:
  real-Wayland readout stacking and interruption.
- `python3 -m unittest discover -s tests -p test_controls_readouts.py -v`:
  readouts and split-click behavior.
- `python3 -m unittest discover -s tests -p test_notification_rules.py -v`
  and `test_notification_history.py`: delivery policies and history lifecycle.

Live screenshots confirmed microphone feedback on the island, transient
notification delivery, DND suppression, Off-mode silence, and visible Do not
disturb/Night light island notices. Pointer interaction persisted each delivery
mode. A disposable uinput keyboard with the layout-switch option temporarily
cleared produced a real Caps Lock transition and visible “Caps Lock is on”.
The saved English/Persian Caps-to-layout mapping was not changed; the runtime
option was restored to `grp:caps_toggle`, with Caps Lock false afterwards.

Radio changes were not applied to the live SSH connection. Additional audio
hardware and a physical lock-screen cycle were not tested; those event paths
were covered by the isolated fixture. `hyprctl configerrors` was empty after
reload. Existing Qt build/runtime mismatch and IPC warnings remain.

Final state: microphone unmuted at its original volume, Do not disturb and
Night light false, `osdStyle` island, empty notification rules, panels closed.
Disposable input helpers were removed. No daily-use installation changes.

Installed-file backup: `~/.local/state/impasto/state-feedback-backup.0wnRncCG/`.
Restore its seven Quickshell files and `.config/hypr/modules/keybinds.lua` to
their matching home paths, then reload Hyprland and the shell to roll back.
This batch added no installed source paths.

## Optional panel and notification shortcuts — 2026-12-12

On the SSH test laptop (Hyprland 0.57.2, Quickshell 0.3.2), after the final
production-code edit, these checks passed:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax.
- `lua tests/test_keymap.lua`: migration, collision handling, unbound defaults
  for all five new actions and preservation of their customized combinations.
- `python3 -m unittest discover -s tests -p test_panel_shortcuts.py`: existing
  real-panel key dispatch and confirmation behavior.
- `python3 -m unittest discover -s tests -p test_notification_rules.py`:
  private-D-Bus delivery, lifetime, picture restoration and cleanup.

Hyprland registered all five global actions. Live global dispatch opened the
separate Wi-Fi, Bluetooth and Sound panels; screenshots inspected their actual
surfaces. Real pointer navigation to Settings → Keys → The shell's own showed
Media, Wi-Fi, Bluetooth, Sound and Dismiss notification, all unbound. No saved
shortcut was changed, and physical assignment of a chord was not exercised.

A disposable MPRIS sender exposed a paused track: Media opened its existing
detail and a second activation closed it. Without a player the action left the
island collapsed. A disposable critical notification disappeared on dismissal;
its D-Bus sender received NotificationClosed reason 2. Empty dismissal was inert,
and dismissal while Sound was open left that panel visible. History retained the
single disposable entry, then its Clear button removed it. Live lyrics fetching
was not exercised; the existing media-detail route remains unchanged.

Final state: panels and Settings closed, test history entry cleared, no player
or disposable input device left running. Throwaway helpers and transfer payload
removed. `hyprctl configerrors` was empty. Existing Qt build/runtime mismatch
(6.12.0/6.12.1), IPC QVariant and portal-registration warnings remain. No packages,
permissions, services, radio connections or audio levels changed. No daily-use
installation or daily-use checkout source changes.

Backup: `~/.local/state/impasto/backups/batch25-20261212-091248/`. Restore its
`installed/` paths under the matching home paths and reload the laptop shell and
Hyprland to roll back. `source/` holds the previous focused checkout files.

## Active-workspace icons and custom Hyprland modules — 2026-12-12

Implemented in `/home/arsalan/eclipse` and deployed only to the SSH test laptop,
running Hyprland 0.57.2 and Quickshell 0.3.2. No daily-use checkout or installed
desktop changes. Source and installed backups:
`~/.local/state/impasto/backups/batch26-20261212-114321/`.

`./setup check` passed Python, Lua, Bash, JSON and TOML syntax. Focused unittest
discovery passed `test_hypr_custom.py`, `test_workspace_apps.py`,
`test_workspace_numbers.py`, `test_workspace_state.py`, `test_fullscreen_state.py`
and `test_fullscreen_bar.py` (six tests). The icon regression uses the real
settings switch and widget with private state: all seven styles, rendered icon
bounds, disabled mode, duplicate and case-variant classes, initial-class fallback,
unknown application fallback, four-icon cap, foreign workspace exclusion, empty
workspaces and opening/closing windows. Lua coverage exercises missing overrides,
post-module order, value override and removal with the real entrypoint.

Live pointer input opened Bar → Workspaces and enabled Applications. Screenshots
showed all seven updated style previews, real icons in Dots and Numbers, and one
terminal icon for two disposable terminals sharing a class. Clicking workspace 2
switched to an empty workspace, with no icons; clicking workspace 1 returned.
Only the laptop's single panel was available; physical multi-monitor behavior was
not exercised. Settings classes use the existing theme lookup; unrecognized
classes render a generic application icon.

A temporary `custom/input.lua` set `input:repeat_rate` to 30. After `hyprctl reload`,
`hyprctl getoption input:repeat_rate -j` reported 30; removing the file and reloading
restored the original 40. `hyprctl configerrors` was empty. This observes the
compositor option, not physical key-repeat timing. The temporary override was
removed. Dots and Applications off were restored through Settings, Settings and
the two disposable terminals were closed, and transfer/input helpers removed.

Existing Qt 6.12.0/6.12.1 build/runtime mismatch, QVariant IPC, portal-registration,
bar-reload width warning and clipboard-watcher warning remain outside this batch.
No package, permission, service, network or audio changes were made.

Rollback: restore this backup's `source/` paths in the laptop checkout and
`installed/` paths beneath the laptop home, remove the three added test files,
then reload the laptop shell and Hyprland. The custom override directory remains
unmanaged by deployment; no permanent override was installed.

## Standalone key reference and personal groups — 2026-12-12

Implemented in `/home/arsalan/eclipse` and deployed only to the SSH test laptop,
running Hyprland 0.57.2 and Quickshell 0.3.2. The daily-use checkout and desktop
were not changed. Focused source/installed backup:
`~/.local/state/impasto/backups/batch27-20261212-123841/`.

Final `./setup check` passed Python, Lua, Bash, JSON and TOML syntax.
`lua tests/test_keymap.lua` passed migration/custom-precedence coverage.
Focused unittest discovery passed `test_key_sheet.py` (one test, 0.848 seconds)
and `test_panel_shortcuts.py` (one test, 3.880 seconds). The new test exercises
the real ShortcutService, KeysPanel and KeysWindow with private state and a
controlled bind provider: single-kind/mixed/empty lists, same-category separation,
uncategorized personal binds, folded workspace digits, key/action search,
unbound/switch exclusion, both surfaces' results, Escape clear/close, reopening
and compositor-style visibility closure. It uses Qt offscreen so the desktop's
physical focus/layout cannot interfere; live rendering was checked separately.

Live screenshots showed grouped cards, Eclipse/Yours tabs, personal bindings,
search filtering, search clearing and the retained island sheet. Two temporary
custom binds exercised actual Super+Alt+F12/F11 input, including opening the
window from an island panel. The window floated at 1240×820; resizing through
Hyprland to 800×700 showed two columns. Settings → Keys → search `window`
showed Keys in a window as unbound, and its assignment editor opened. No new
profile binding was saved. The custom bind file and input helpers were removed,
Settings/the reference windows closed, and `hyprctl configerrors` was empty.

The first isolated run caught a nonexistent material helper, corrected to use
SettingsWindow's existing material pattern. A live auto-reload during file
transfer briefly reported KeysWindow unavailable before its file/registration
arrived; the subsequent complete reload loaded successfully. Existing Qt build/
runtime mismatch and QVariant IPC warnings remain outside this batch. No package,
permission, service, network or audio changes were made.

Rollback: restore this backup's `source/` and `installed/` paths, remove the new
KeysWindow.qml and its two test files, then reload the laptop shell and Hyprland.

## Optional Super tap and workspace-number reveal — 2026-12-12

Implemented and deployed only in `/home/arsalan/eclipse` and the matching user
configuration on SSH test laptop `192.168.2.82`. The daily-use checkout and live
configuration were not changed. Focused source/installed backups are under
`~/.local/state/impasto/backups/batch28-20261212-131720/`.

Verification on the laptop, Quickshell 0.3.2:

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `lua tests/test_keymap.lua`: migration and custom-key precedence passed.
- Focused unittest discovery for `test_workspace_apps.py`,
  `test_workspace_numbers.py` and `test_key_sheet.py`: one passing test each.
  Workspace coverage additionally exercises disabled reveal, numbers while
  held, selected-style preservation, release restoration, preview independence
  and disabling reveal during a hold.
- Reloaded laptop Hyprland and Quickshell; `hyprctl configerrors` was empty.
- Viewed both new Settings rows. Disposable uinput key events exercised the
  actual compositor shortcuts: disabled 120 ms bare tap did nothing; enabled
  120 ms bare tap opened the launcher; 800 ms hold and 5 ms synthetic tap did
  not; existing Super+Space still opened the launcher.
- With the reveal option on, a screenshot during a 1.5-second Super hold showed
  workspace numbers; after release the bar returned to dots. Settings previews
  kept their individual styles. Both new options were returned to off.

The runtime log still reports QVariant IPC warnings and a clipboard watcher
warning. These paths were not modified in this batch. No package, service,
network, authentication or audio configuration was changed.

Rollback: restore this backup's `source/` and `installed/` paths, then reload
the laptop shell and Hyprland. The two settings can also be disabled independently.

## Top-edge bar reveal and input ownership — 2026-12-12

Scope: SSH test laptop only, checkout `/home/arsalan/eclipse` and its installed
Quickshell files. Daily-use workstation checkout and desktop were not deployed.
Backup: `~/.local/state/impasto/backups/batch29-20261212-133822/`, with focused
`source/` and `installed/` copies.

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `test_fullscreen_bar.py`: passed on the laptop Wayland session. Exercises
  fullscreen OSD stacking and interruption, reveal/retract state in all four
  styles, zero reserved space during reveal, panel-close animation, island-only
  readouts, manual zen, edge editing, lock, unpainted bars, fullscreen and restoring
  normal reserved space. Lifecycle states are driven in the isolated QML harness;
  this does not represent a physical lock or multi-monitor hardware test.
- `test_fullscreen_state.py` and `test_workspace_apps.py`: passed.
- Cold-restarted only the laptop Quickshell process after hot reload retained an
  older Settings component. The fresh process displayed the new toggle without
  the transient undefined-setting warning seen during sequential file deployment.
- Actual laptop UI: enabled the toggle in Settings → Bar → Style → Shape.
  Screenshots showed the resting bar hidden with the pointer away and visible
  with the pointer at the top edge. Opening Control Centre kept the panel visible
  with the pointer away. Returned the toggle to off and observed the normal bar.
- `hyprctl configerrors`: empty. The live log still reports QVariant IPC warnings.
  Quickshell also warns that it was built against Qt 6.12.0 while runtime Qt is
  6.12.1; no package rebuild or upgrade was performed in this batch.

Rollback: disable Hide until pointed at, or restore this backup's focused source
and installed files and restart the laptop Quickshell process.

## Optional wide media player — 2026-12-12

Scope: SSH test laptop only, checkout `/home/arsalan/eclipse` and its installed
Quickshell files. No deployment or source changes on the daily-use workstation.
Backup: `~/.local/state/impasto/backups/batch30-20261212-141239/`, with focused
`source/` and `installed/` copies. New files are the MediaPanel component and
the `test_media_player.py` / `media_player.qml` regression fixtures.

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- `test_media_player.py`: passed against two real, isolated MPRIS D-Bus players
  in the laptop Wayland session. Covers Card/Panel routing, paused-player choice,
  Space play/pause, five-second arrow seeks, track-boundary seek clamping,
  removed-player fallback, Escape, selection cleanup, balanced subscriptions,
  idle polling, and visible lyrics-column width.
- `test_media_cover.py`: passed with old/default and saved-circle preferences;
  covers artwork pixels, missing/loading/broken/transparent sources, profile
  switching, subscription lifetime, rotation, pause/resume, game-mode motion
  suppression and upright rectangles. Guarded the fixture's timer against
  nested phase execution during QtTest image grabs and event-loop waits.
- `test_card_navigation.py` and `test_panel_shortcuts.py`: passed.
- Actual laptop UI: opened Settings with Super+comma, selected Modules, changed
  Media player → Design to Panel, and opened it from the bar's media chip.
  Screenshot inspection caught and corrected a collapsed lyrics column.
  The final panel showed cover fallback, transport, both player chips and the
  lyrics status side by side. Clicking the second chip selected its paused
  track, confirmed by `impasto media`. Restored Card through Settings.
- Empty-player and populated-panel screenshots inspected. Temporary fixture
  media supplied the tracks; no claim of audible playback or real-song timed
  lyrics verification. Artwork motion was exercised by the pixel/UI harness.
- `hyprctl configerrors`: empty. Successful shell reloads followed a transient
  missing-component error during sequential file deployment. Existing QVariant
  IPC and clipboard-watcher warnings remain. Quickshell still warns of its
  Qt 6.12.0 build versus Qt 6.12.1 runtime; no package rebuild performed.

Rollback: select Card, or restore this backup's focused source and installed
files, remove the new component/fixtures listed above, and reload laptop
Quickshell. Do not restore unrelated preferences or user content.

## Scratchpad tiles in Overview — 2026-12-12

Scope: SSH test laptop only, checkout `/home/arsalan/eclipse` and matching
installed Quickshell files. Daily-use workstation checkout/live configuration
were not changed. Focused source/installed backup:
`~/.local/state/impasto/backups/batch31-20261212-144420/`.

- `./setup check`: Python, Lua, Bash, JSON and TOML syntax passed.
- Focused unittest discovery: `test_workspace_state.py`,
  `test_workspace_apps.py`, `test_workspace_numbers.py`,
  `test_fullscreen_state.py`, `test_fullscreen_bar.py`,
  `test_launcher_actions.py`, `test_launcher_alphabet.py`,
  `test_launcher_camera.py`, `test_capture_cli.py`, `test_capture_names.py`:
  14 tests passed. State coverage includes special workspaces with missing and
  negative IDs, unmapped-window exclusion, numbered-client isolation, title
  changes containing commas, occupied named pads and the empty default target.
- Actual laptop UI: inspected empty/default and occupied/named tile layouts.
  Native uinput mouse motion dragged a disposable Kitty thumbnail onto the
  default tile. `hyprctl clients -j` confirmed `special:scratchpad` and
  `activeworkspace` remained workspace 1. The count changed to one.
- Clicked the default tile to show and hide the overlay; monitor state confirmed
  both transitions. A screenshot showed its accent outline while shown.
  Moved the disposable window to a named special workspace, observed its tile,
  clicked it and confirmed that named overlay was shown. Closed only the
  disposable window; its named tile disappeared and the default count became zero.
- Initial compositor-warp pointer motion did not start a Qt drag; native
  relative mouse events exercised the real drag successfully, without a code
  change. Reload/open first returned not-ready; opening after startup succeeded.
- `hyprctl configerrors` reported unknown key
  `plugin.dynamic_cursors.shake.enabled`. This batch does not modify compositor
  configuration. Existing QVariant IPC and clipboard-watcher warnings remain.
  No multi-monitor hardware test, package change or service change was performed.

Rollback: restore this backup's focused source and installed files, then reload
laptop Quickshell. Preserve unrelated preferences and user windows/content.

## Retained upstream correction pass — 2026-12-13

Environment: SSH test laptop only, checkout `/home/arsalan/eclipse`, accumulated
uncommitted branch `upstream/small-backend-fixes`. Daily workstation untouched.

After the final source edit, `./setup check` passed Python/Lua/Bash/JSON/TOML.
28 tests passed across connection language, notification history/rules, Control
Centre readouts/dragging, recent recordings, card navigation, key sheet, lock/idle,
capture names/CLI, state feedback, media, weather units, wallpaper collection/search,
tray icons, launcher actions and device-battery surfaces. Notification coverage
includes restart identity/ID reuse, default action priority, exact sender lookup,
focus-versus-launch and special workspaces. Open-list recording growth and live
English/Spanish label/date changes were exercised. No whole-suite run.

Focused deployment copied 70 Quickshell files. Installed backup:
`/tmp/eclipse-residual-installed-ydNXI7/installed.tar` and `installed-paths.txt`.
Source backups: `/tmp/eclipse-residual-parent-before`,
`/tmp/eclipse-notification-originals-7gw7vZ`,
`/tmp/eclipse-notification-discovery-originals-aqRKcb`.

Visual private-state preview showed English/Spanish timer action, date/month/day
names, notification history and arrangement editor. Hot reload retained the old
Tr singleton and produced `Tr.date is not a function`; targeted Quickshell restart
resolved it. Fresh installed Control Centre showed December/Sunday, normal cards
and no translation-method errors in its log. One shell instance remained.
`impasto status` responded; `hyprctl configerrors` was empty at this check.

Qt 6.12.0 build versus 6.12.1 runtime and QVariant IPC warnings remain. Notification
fallback uses isolated fixtures, not personal history. No physical multi-monitor,
HDR, camera/peripheral hardware or real recording-playback acceptance in this pass.
No package install, service change, full sync/install or compositor reload.

Detailed walkthrough: `UPSTREAM-CHANGES.md`; pinned 91-commit classification:
`UPSTREAM-COMMIT-AUDIT.md`. Historical evidence is labeled separately from this run.
Rollback must restore only focused files and restart laptop Quickshell for the
new singleton API; preserve preferences, user content and unrelated source edits.

## Remaining runtime repairs — 2026-12-13

Target remains SSH laptop `/home/arsalan/eclipse`; daily workstation untouched.

Reproduced hover-source clearing in the real bar fixture before editing:
`TypeError: Cannot read property 'width' of null`. IPC handlers also exported
unsupported QVariant arrays. Moved private lookup arrays to enclosing Scope;
placement now checks a snapshot of the current source, not a stale derived flag.
The existing fullscreen lifecycle regression exercises source clearing/destruction
and rejects TypeError/unsupported IPC properties. It now isolates runtime sockets
and watcher ownership from the live shell.

Controlled static 640x360 recording reproduced one H.264 packet, zero duration,
and mpv exit 2/no playable data. Animation of the same region played normally.
wf-recorder now receives supported `--no-damage`; wl-screenrec stays unchanged.
After correction, 2.5 seconds of static capture produced 165 packets, 164 decoded
frames, 2.7215 seconds and actual Wayland GPU mpv playback to EOF/exit 0.
Extra static-scene capture/encoding is the explicit tradeoff. Existing recordings
were preserved; synthetic windows/files/private state were removed.

Rebuilt unchanged official Arch quickshell 0.3.2-1 recipe at packaging commit
341378af3c7a59abd642842b61a2831f89220ae9 against installed Qt 6.12.1. Installed
only reviewed quickshell package, no install scripts/hooks/config payload. Missing
CLI11 build dependency was signed/verified and privately extracted, not installed.
Evidence, unsigned artifact and original signed rollback package:
`/home/arsalan/.cache/eclipse-quickshell-rebuild.z2uXNL/`.
Artifact SHA-256: e5409bd99509deb0f777a0a4e6e7a14d20d3850a944860289bf5a10f6be9b113.
`qs --private-check-compat` exit 0; private QML probe loaded/exited without ABI
warning. No Qt upgrade/downgrade. Same package version means repository reinstalls
can replace the locally rebuilt artifact.

After final code edit and package repair, `./setup check` passed all five syntax
categories. 13 focused tests passed across test_fullscreen_bar, test_capture_names,
test_capture_cli, test_recent_recordings, test_connection_language,
test_notification_history and test_notification_rules. No whole-suite run.

Deployed Commands.qml, bar/Bar.qml, scripts/record.py only. Installed backup:
`/home/arsalan/eclipse-runtime-installed-ep19Nw/`; source originals:
`/tmp/eclipse-runtime-source-before-FPEALb/` and
`/home/arsalan/eclipse-recording-backup-In7VcI/`.
Restarted laptop Quickshell only. One shell instance remained; fresh live log
showed Configuration Loaded without ABI, QVariant IPC or null-hover errors.
Settled installed Control Centre rendered normally. Panel enumeration/open worked;
invalid panel and task-state errors retained exact expected validation behavior.
`hyprctl configerrors` empty. One healthy wl-paste watcher remained; historical
watcher warning did not reproduce, so no retry policy was changed.

Hardware: one eDP-1 output, no /dev/video devices, only ADP1 mains power supply.
Camera, battery, HDR and physical multi-monitor acceptance unavailable. No claim
that every prior crash had the Qt mismatch as its cause. No compositor restart,
login change, unrelated package/service change, or daily-workstation deployment.
