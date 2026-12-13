# Eclipse: selectively integrated Impasto improvements

## Read this first

This guide describes **historically reported completed work on the test laptop**, organized by feature rather than development session. It is not a claim that every incoming Impasto commit was integrated.

The comparison was pinned to:

- Eclipse original HEAD: `a8895c0`.
- Common ancestor: `1a2ce200f4494aca9b5d3e17ea00f807c6086231`, Impasto v0.6.0.
- Upstream: `311b808afaef4f5eb729fbbd4df8ed7e1db77bdb`, Impasto v0.6.3.
- Incoming comparison: **91 upstream commits across 243 files**; Eclipse originally had 11 fork-specific commits.

[Open the pinned upstream comparison](https://github.com/andreumassanet/impasto/compare/1a2ce200f4494aca9b5d3e17ea00f807c6086231...311b808afaef4f5eb729fbbd4df8ed7e1db77bdb).

**Current availability and confidence:** SSH access is restored. The source checkout at `/home/arsalan/eclipse` is on `upstream/small-backend-fixes`, with the accumulated earlier batches still uncommitted. The residual corrections described below were completed and verified against that laptop source. Feature sections retain historical evidence unless explicitly covered by the new verification entry; the recovered checkout is not proof every older feature was re-tested.

**Safety boundary:** your daily-use workstation's checkout and running configuration remain untouched. Instructions below target the test laptop. No full install/sync, package installation, service change or account change is part of these corrections. Focused source backups precede laptop-only deployment.

### What stays recognizably Eclipse

- Wi-Fi, Bluetooth and Sound remain **separate panels**. There is no imported merged connections panel.
- **bluetui owns Bluetooth discovery, pairing, trust and forgetting.** Shell quick actions still handle supported saved-device connections and radio controls; use **Manage Bluetooth** for management.
- The removed dock, general desktop-widget grid, pets and games were **not restored**. Optional bar modules and scratchpad tiles are not the deleted desktop-widget system. Retained edge notes/spectrum remain distinct from that system.
- Existing Eclipse key assignments, workspace filtering/recovery, fork updater safeguards and settings conventions remain the intended boundaries. The upstream modifier-key philosophy was not adopted wholesale.
- Eclipse's OMP, Strata, Telegram and compositor-owned material policies are boundaries to preserve, not claims that the proposed upstream theme opt-out framework was completed.

### Finding your way around

- **Settings:** `Super+Comma`.
- **Control Centre:** `Super+C`; `impasto open controls` is the recorded CLI entry point. The UI label is **Control Centre**, **not “Controls.”**
- **Launcher:** `Super+Space`.
- **Overview:** `Super+Tab`.
- **Fullscreen:** `Super+F`.
- **Appearance:** `Super+Alt+W` or `impasto open appearance`.

These are the recorded Eclipse bindings; a saved personal binding may differ. New optional shortcuts described below start unbound. Reported “restored” settings describe the end of the relevant historical check, not a guarantee of today's saved state.

## 1. Launcher: complete results, useful indexing and explicit actions

### Applications no longer disappear because of repeated desktop-entry keys

**Old bug:** a duplicate key in a `.desktop` entry could discard the entry or fall back to a system copy. Parsing now accepts repeated keys with the **last value winning**, while retaining XDG user-override precedence.

**Try it:** open the launcher and search for an affected application. For an entry containing two `Name=` lines, expect the last name to be searchable. Ordinary application launching is unchanged. Demonstrating this exact fix requires such an entry; do not alter a real application just to test it.

**Behavior and evidence:** automatic fix, no new switch. Historical backend and QML consumer regressions covered duplicate keys and override precedence; the populated installed launcher was visually inspected.

### Every matching application is reachable

Previously, the configured visible-row limit also truncated the results. The launcher now keeps its bounded height while scrolling through **all** matches.

**Try it:** press `Super+Space`, leave the query empty, and continue pressing Down or scrolling beyond the first visible rows. Expect additional applications without a taller panel. Keyboard wrapping and empty/single-result cases were covered historically; a 12-result fixture and the installed panel were exercised.

### A–Z navigation

**Reach it:** **Settings → Launcher → Results → Order → Alphabetical**. Open an empty launcher with enough applications to overflow its visible list. Click an index letter, then use arrows or Enter.

**Expected:** the letter moves the selection; Enter launches that selected application. Typing a search hides the index. This is conditional on alphabetical order and overflow, not a permanently visible alphabet strip. The previous **By use** preference was restored after the historical check. Historical regressions included accented names, exact Enter activation and existing modes.

### Arithmetic without a prefix

**Reach it:** **Settings → Launcher → Results → Sums without a prefix**. With the option enabled, type `12 * 34` in the launcher and select the answer.

**Expected:** the first result is **408** and selecting it copies **408**. Bare numbers and application names are not treated as arithmetic. Existing launcher modes are retained. The retained report does not establish a universal fresh-install value for this toggle; inspect the saved option rather than assuming it.

**Historical verification:** actual laptop rendering and clipboard value were checked, alongside isolated launcher regressions.

### Open, web-search and command fallback rows

**Reach it:** **Settings → Launcher → Results**, then scroll to **Fallbacks** for action choices and the web-search address. Type `example.com` in the launcher to inspect **Open**, **Web search**, **Run**, and **Run in terminal** rows as enabled by those preferences. Application matches remain above them.

**Expected:** choosing a row performs its named action; merely typing does not execute anything. **Selecting Run or Run in terminal executes the entered text immediately.** Never select a command row for untrusted text. Settings are retained rather than replaced with unconditional upstream behavior; the history does not establish every fallback's fresh default.

**Historical verification:** action routing was covered with captured commands; rows and settings were inspected live. This is not a claim that arbitrary command contents or every browser/search configuration were tested.

## 2. Captures, filenames and the recent-recordings browser

### CLI capture finds the right Quickshell configuration

**Old bug:** capture commands ignored `QS_CONFIG_NAME`, failing to find a helper or using the default configuration's helper instead.

**Try it on the laptop:**

~~~bash
impasto capture screen
impasto capture text
~~~

The first should return a saved screenshot path; the second should return recognized text after capture. Named configurations use their existing `QS_CONFIG_NAME` environment; no configuration move or new switch is required.

**Historical verification:** default and temporary named configurations saved real screenshots; OCR returned text. Focused cases covered unset/empty names, spaces, custom roots and missing named scripts. Normal default-configuration behavior was preserved.

### Choose timestamp-only or branded filenames

**Reach it:** **Settings → Modules → Captures → File names**. Select **Time alone**, then take a screenshot or run `impasto capture screen`.

**Expected:** newly created files omit the `_impasto` suffix. **Time and impasto** keeps the existing style and was reported as the unchanged default and restored selection. The preference also applies to editor saves, recordings and camera photos; it does not rename existing files. CLI capture follows the live preference while remaining usable without the shell.

**Historical verification:** real screenshots used both styles; selectors saved correctly. Recording/camera naming paths and shell-unavailable CLI behavior were regression-tested, not freshly proven with camera hardware or repeated video captures.

### Browse the four newest recordings

**Reach it:** **Control Centre → Record tile's chevron**. If the tile is absent from a customized layout, the recorded direct entry point is:

~~~bash
qs ipc call panel open record
~~~

**Expected:** up to four newest recordings with dates and sizes, plus playback and folder actions. Selecting a recording launches the player with its path. Both filename styles are recognized; the browser handles startup files, deletion, changing sizes and a recording folder created after first use.

The browser follows the **desktop session's configured recording destination**. Historically the laptop used `~/Videos/Screencasts`, while an SSH command used `~/Videos`; a file saved elsewhere correctly does not appear. This is not evidence that the list is broken.

**Resolved static-screen defect:** the earlier smoke capture contained one packet and could not play. The remaining-runtime pass reproduced it on a genuinely unchanged synthetic region: wf-recorder's default damage-only mode produced zero duration. The wf-recorder path now uses supported `--no-damage`; wl-screenrec is unchanged. A new static capture produced 164 decoded frames over about 2.72 seconds, and actual Wayland mpv playback reached EOF with exit 0. This costs extra idle-scene encoding but makes unchanged-screen recordings playable. Existing damaged recordings are not repaired. Physical multi-monitor capture remains unverified.

## 3. Sound, microphones and connectivity panels

### Select the microphone from Sound

**Reach it:** `impasto open sound`, or open Sound from Control Centre. **Input** appears below **Output** when microphones exist. Connect another microphone/headset and click its input row.

**Expected:** the checkmark moves to the selected microphone without changing output selection, speaker volume or mute. The panel grows for inputs; the section disappears when none exist. The separate microphone page remains available for input volume/mute. Discovery now uses PipeWire's available node type, fixing hidden non-default inputs that lacked tracked properties.

**Historical verification:** an actual pointer click selected a temporary PipeWire input and marked it correctly; removal and independent output state were tested. The built-in microphone was restored. **No microphone audio was recorded**, and the temporary source was not a second physical microphone.

### Optional playback amplification to 150%

**Reach it:** **Settings → Control Centre → Sound → Volume above 100 %**. Enable it, open Sound and raise playback volume, use the volume-up key, or run:

~~~bash
impasto volume set 120
~~~

**Expected:** playback controls stop at **150%** when enabled, otherwise **100%**. The limit is consistent across the sound panel, bar sound card, Control Centre slider, mouse wheel, volume key, CLI and application playback sliders. **Microphones and recording streams remain capped at 100%.**

**Default/saved state:** amplification defaults off and was left off. Disabling it limits subsequent adjustments; it **does not immediately lower an already-amplified volume**. Reduce volume yourself before disabling if necessary. Amplification can distort sound; start quietly.

**Historical verification:** real UI, CLI and volume-key limits were checked; CLI rejected out-of-range values. Application-stream limits were tested in isolated QML, **not with a live playback application**. Output was restored to its prior 68% after that batch.

### Number-key actions in separate panels

Open a panel on the laptop and use its visible row numbers:

| Panel | Entry point | Action |
|---|---|---|
| Wi-Fi | `impasto open wifi` | **1–9** acts on that network position: disconnect active, connect saved/open, or open the secured network's password field. |
| Bluetooth | `impasto open bluetooth` | **1–9** connects/disconnects the corresponding saved device. Use **Manage Bluetooth** for bluetui management. |
| Sound | `impasto open sound` | **1–9** selects the corresponding output, not a microphone. |
| Session | `impasto open session` | **Tab/Shift+Tab** moves selection; **1–5** selects Lock, Suspend, Log out, Restart or Shut down. |

**Safety:** Wi-Fi password entry keeps digits; Enter submits and Escape cancels/clears. Do not select the active Wi-Fi row while depending on that link for SSH. **Lock and Suspend act immediately.** Log out, Restart and Shut down still require confirmation; moving to another tile clears old confirmation and holding a number cannot confirm.

These actions do not replace Eclipse's keymap or merge its panels. Historical live checks covered layout, Tab navigation, unexecuted logout confirmation, sound selection and masked password digits/cancellation. Actual power actions, live SSH disconnection, a paired Bluetooth peripheral and a second physical output were **not exercised**.

## 4. Control Centre and power profiles

### Open media and weather details directly

Open Control Centre. Click the **media cover** to open player details or the **weather card** to open the forecast. Playback buttons retain their playback actions without navigating. Weather with no reading stays non-interactive; disabled cards do not navigate while editing. These reuse the retained island details rather than duplicate state.

**Historical verification:** actual installed clicks opened both details; media used a temporary silent player and weather obtained a real reading. Unavailable/editing behavior was isolated-test coverage.

### Safer tile labels and optional top-row readouts

**Reach it:** **Control Centre → gear → Control Centre → Clicks, the clock and the battery**.

- **Menu on the label:** a Wi-Fi/Bluetooth label opens its menu; its icon remains the radio toggle. Tiles without menus still toggle normally.
- **Time in the top row:** adds a separate clock line above existing buttons, following the bar's format and seconds setting.
- **Battery in the top row:** available when a battery is detected; displays percentage without rearranging existing buttons.

All default off; previous preferences and left/right button placement were preserved. Historically the clock rendered and the Wi-Fi label opened details without disconnecting. Battery appearance/removal and percentages passed isolated tests, but **the laptop reported no battery device**, so physical battery behavior remains unverified.

### Saver, Balanced and Performance

**Reach it:** **Control Centre → Power tile's chevron**. Choose **Saver**, **Balanced**, or **Performance**; Performance appears only when supported. Battery details also gain profile buttons when that entry point is present.

The tile itself switches between **Balanced** and the remembered alternative; **Saver is the initial alternative**. Choose Performance in details, return, then click the tile to observe the remembered toggle. Balanced is the tile's resting state rather than a misleading active alternative.

**Historical verification:** real pointer clicks changed Saver → Performance → Balanced with `powerprofilesctl` confirming each; remembered toggling worked. Balanced was restored. The battery-card entry point passed isolated tests but was absent from the laptop's bar layout and was not checked live. Hardware support and service availability determine available profiles.

## 5. Notifications and state feedback

### History actions survive popup timeout

A disappearing popup no longer closes the underlying retained notification. Its history row can still invoke the sender's default action. Transient messages still expire, and removing history closes the corresponding notification.

**Try it:** run this on the laptop and leave the terminal command running:

~~~bash
notify-send --action=default=Open --expire-time=0 \
  "Try the history action" \
  "Wait for the popup to disappear, then click this history row."
~~~

After the popup disappears, open Control Centre and click its history row. Expect the panel to close and the terminal to print **default**. This depends on the sender providing an action; it is **not** a generic dock-based application-reopening feature.

**Historical verification:** that exact live interaction delivered the default action; D-Bus tests also covered timeout, transient expiry and individual/clear removal.

### Per-application delivery rules and retained pictures

**Reach it:** **Control Centre → gear → Island → Notifications → Per application**.

| Rule | Popup | History |
|---|---|---|
| Default | Normal delivery | Kept |
| Mute | None | Not kept |
| Silent | None | Kept |
| Popup only | Shown unless Do Not Disturb blocks it | Not kept |

**Try it:** send `notify-send -a "Notification demo" "Test" "Choose how this app notifies you"`, find **Notification demo**, select **Silent**, then send another message. Expect the new message in history with no popup. Restore Default afterward.

Rules affect **new messages**, not existing history. Explicit Mute and Silent also apply to critical notifications. Transient messages are never retained. File-backed pictures/icons are copied for history, survive deletion of the sender's temporary file and are removed when entries are cleared. Popup cleanup also fixes a timer-lifecycle error exposed by expiry followed by clearing history.

**Historical verification:** policy combinations, critical/DND/transient handling, picture persistence across a fresh shell and cleanup were tested; live settings, retained pictures and expiry/clear were inspected. Test rules were restored to Default. This does not claim delivery persistence for every external notification sender.

### System-state notices and Caps Lock feedback

**Reach it:** **Settings → Island → Notifications → Changes of state**. Choose **On the island**, **As a notification**, or **Off**. Toggle microphone mute, Keep awake or Night light in Control Centre to try it.

Notices cover microphone mute/live, audio-device switching, radios, Keep awake, Do Not Disturb and Night light. Startup remains silent; microphone switching does not falsely announce mute, and combined radio transitions coalesce into an airplane-mode notice.

Notification delivery is temporary, excluded from history and suppressed by Do Not Disturb. In notification mode, volume/brightness/battery readouts stay on the island. Off hides the feedback handled by this setting. The reported restored selection was **On the island**; the history does not independently establish a fresh-install default for every notice preference.

Caps Lock feedback follows **actual Caps Lock state** without consuming the key. Eclipse's English/Persian Caps-to-layout-switch mapping remains intact; pressing that mapped key normally changes layout rather than capitalization.

**Historical verification:** microphone, notification/DND/Off, Night light and an actual Caps Lock transition were inspected live. Radio/device-replacement and lock suppression were isolated tests, not live link disconnection, extra audio hardware or a physical lock cycle in that batch.

## 6. Keyboard shortcuts and reference views

### Saved custom chords win over conflicting defaults

A current-version profile could previously leave a custom chord and a default action active together because collision handling ran only in an old migration. Lua and the shell settings model now agree: **saved custom chords win**, conflicting defaults become unbound, explicit unbindings stay intact, and two explicitly saved assignments are preserved rather than silently rewritten.

**Try it:** **Settings → Keys**; assign an action a chord used only by another action's default and inspect both. Expect the saved assignment to remain and the default to become unbound. Restore your choice afterward. This is automatic resolution, not a reset of existing keys. Historical isolated Lua/QML checks and installed-binding inspection passed without changing saved user shortcuts.

### Five optional quick-access actions

**Reach it:** **Settings → Keys → The shell's own**. Assign a free chord to any of these **initially unbound** actions:

- **Media:** opens media details; press again to close. Does nothing without a player.
- **Wi-Fi**, **Bluetooth**, **Sound:** opens the existing panel without changing a connection, radio power or volume just by opening it.
- **Dismiss notification:** dismisses the visible notification without deleting retained history or closing an already open panel.

Historical live checks covered panels, a disposable player's open/close and dismissal signals/edge cases. Physical assignment of a personal chord for this particular batch and live lyrics fetching were not exercised. Existing bindings remain unchanged.

### Standalone Keys window and Eclipse/Yours grouping

**Reach it:** **Settings → Keys → The shell's own**; search **window**, choose a free shortcut beside **Keys in a window**, then **Apply**. The action starts **unbound**. Press your shortcut to open the floating, resizable reference window. Search an action or key name; **Escape clears search, then another Escape closes**. The original island Keys sheet remains available.

Both views group shipped-style descriptions as **Eclipse** (`Category · Action`) and personal-style descriptions as **Yours** (`Category: Action` or plain descriptions). This is a formatting heuristic, **not authoritative ownership**. Tabs are hidden when only one kind exists; after removal of test bindings, Yours may not appear.

**Historical verification:** real shortcut input, grouping, search, both Escape steps, island sheet and two-column layout at 800 px were observed. Temporary custom bindings were removed. The window uses Eclipse's existing material helpers rather than a separate material policy.

### Optional bare-Super launcher

**Reach it:** **Settings → Keys → The shell's own → Super alone → Tap Super for the launcher**. Enable it and briefly tap **left Super** to open/close the launcher. Holding Super or using another shortcut should not trigger it; Super+Space continues to work.

Defaults off and was left off. Historical live input covered enabled/disabled taps, long holds, a rejected 5 ms synthetic tap and the existing chord. This does not replace the accepted Eclipse modifier scheme.

## 7. Workspaces, Overview and compositor behavior

### Preview recovery after window resizing

**Old bug:** closing one of two tiled windows could leave its surviving neighbor's overview thumbnail black after screencopy failure. Captures now restart with bounded initial retries and preserve the last frame during recovery.

**Try it:** open two side-by-side terminals, press **Super+Tab**, and **right-click one terminal thumbnail to close it**. Expect the other preview to expand and recover instead of remaining black. Closing is real: use disposable windows. No new setting. Historical live reproduction and recovery were visually confirmed.

### Scratchpad tiles in Overview

Open a disposable window, press **Super+Tab**, and drag its thumbnail onto **Scratchpad · 0**. Expect count **1** without changing the active numbered workspace. Click the tile to show it; reopen Overview and click again to hide it. **Super+S** retains the existing scratchpad toggle.

Occupied named scratchpads appear separately; the default scratchpad remains even when empty. Tiles show counts and an accent outline while shown. Numbered-workspace lists remain separate so scratchpad windows do not leak into them. This batch **did not add named-scratchpad settings or new keybindings**.

**Historical verification:** native-pointer dragging, unchanged active workspace, show/hide, accent state, named tiles and cleanup were observed. Multi-monitor hardware was not tested.

### Workspace labels, applications and temporary number reveal

- **Numbering:** **Settings → Bar → Workspaces → Workspace numbers → Per screen / Real**. Select a numbered style to compare. Per screen uses local labels; Real uses underlying IDs. Shared mode always uses real numbers. Labels only—no shortcut, focus or routing changes. The single-display laptop usually shows no difference; three-monitor mapping was isolated-test coverage. Per screen was restored.
- **Application icons:** **Settings → Bar → Workspaces → Applications**. Shows up to four distinct application icons after the active mark; same-class windows share an icon and empty workspaces show none. Works across all seven styles without the dock. Defaults off; left disabled with Dots restored. Dots/Numbers, duplicate terminals and an empty workspace were inspected live.
- **Hold-Super numbers:** **Settings → Bar → Workspaces → Numbers while Super is held**. With it enabled, hold **left Super** to reveal numbers; release to restore the saved style. Previews and saved style are unchanged. Defaults off and was left off; live reveal/restoration was verified historically.

### Fresh fullscreen state and non-disruptive reloads

Fullscreen events now refresh the window model through the existing debounce, not polling. Startup initializes coverage even if the shell starts with a fullscreen app and no edge widgets. Retained edge notes/spectrum should follow coverage without waiting for focus/workspace changes.

**Try it:** with retained edge decorations placed, enter/exit fullscreen using Super+F. Historical live window state changed **false → true → false** without focus movement, but **no edge decorations were placed**, so their actual rendered hiding was not observed.

Eclipse already preserved an empty workspace during monitor reconciliation; no duplicate upstream patch was needed. Historical example: leave an app on workspace 1, switch to empty workspace 9, run `hyprctl reload` and stay on 9. Preserve Eclipse's existing special-workspace filtering and narrower monitor recovery rather than replacing them with weaker upstream logic.

### Automatic HDR switching disabled

`render.cm_auto_hdr = 0` avoids automatic mode changes on fullscreen entry; explicit HDR monitor configuration is unchanged. There is no new shell toggle documented for this change.

**Try it:** enter/exit fullscreen with Super+F, including SDR video if desired. Historically fullscreen rendered and the value survived reload. **The laptop display reported no HDR support**, so the HDR blackout fix itself is unverified on HDR hardware.

### Update-safe personal Hyprland overrides

Personal files can live at **`~/.config/hypr/custom/<module>.lua`** and load immediately after their shipped module. This is opt-in; no custom file means no personal override.

A recorded example was a new `custom/input.lua` containing `hl.config({ input = { repeat_rate = 30 } })`, followed by `hyprctl reload` and `hyprctl getoption input:repeat_rate`. **Do not overwrite an existing personal file.** Removing only that temporary example and reloading restored the shipped value. Shell-managed settings can still reassert policy.

**Historical verification:** live repeat rate changed **40 → 30 → 40**, and the example was removed. This is not permission to modify the daily-use machine.

## 8. Bar modules, visibility and fullscreen readouts

### Volume and brightness above fullscreen—not ordinary panels

With an app fullscreen, use the laptop's volume/brightness keys. Expect the indicator above the app, without the clock or side capsules, through its exit animation. Ordinary panels and notifications must not inherit overlay priority when interrupting a readout; authentication retains priority.

Automatic fix, no new preference. Historical real-bar tests and screenshots confirmed volume/brightness and the unobstructed fullscreen state afterward, including startup coverage. This adapts retained services rather than restoring DockService.

### Top-edge reveal

**Reach it:** **Settings → Bar → Style → Shape → Hide until pointed at**. Enable, move away, then move to the very top edge. The bar should hide/reveal and stay visible while Control Centre is open.

Defaults off and was left off. Hidden mode releases reserved space; revealing does not re-tile applications. Non-bezel gaps do not become invisible input areas. Fullscreen, manual zen, lock and screen-edge editing disable the reveal strip. Existing fullscreen readouts remain intact.

**Historical verification:** live hiding, edge reveal, open-panel retention and restoration were inspected; fullscreen/component regressions passed. Physical multi-monitor edge behavior is not established.

### Hover values without widening chips

**Reach it:** **Settings → Bar → Layout → Figure → On hover**, then **On hover → Pill**. Hover the volume chip: its name/percentage appears below instead of widening it. **Inline** restores widening chips. Leaving, clicking or changing mode clears the card; long labels stay within the screen.

Optional; original appearance preferences were restored. Historical live settings/volume-hover checks and isolated width, cancellation and long-label coverage passed. Physical multi-monitor behavior remains unverified.

### Network speed

**Reach it:** **Settings → Bar → Layout**, scroll to the module catalogue and add **Network speed**, then click its chip. To display rates directly on the bar, select that module in the layout preview and choose **Figure → Always**.

Shows download/upload rates, transferred totals and history using the existing sampler. **Counters aggregate all non-loopback interfaces**; route/address rows separately describe **IPv4**. Missing IPv4 is not labeled offline, and the total is not claimed to belong to one interface.

Opt-in; the original layout was restored. Historical live rates, totals, interface/address and history were observed, with focused counter tests. No exhaustive network-topology or IPv6 hardware claim is made.

### Keyboard layout

**Reach it:** **Settings → Bar → Layout → Keyboard** in the module catalogue; maximize Settings if needed. Click its chip and choose a configured layout. It shows the main keyboard's layout and does not invent new layouts. Failed switches display an error instead of false success.

Opt-in; the original layout and US keyboard were restored. Historical real switching between **English (US)** and **Persian (Windows)** was confirmed by both card and Hyprland; variants/index/failure paths were isolated coverage. Existing Caps-based layout switching is retained.

### Peripheral batteries

**Reach it:** **Settings → Bar → Layout → Devices**, add to either side, connect a battery-reporting mouse/keyboard/headset and click its chip. Expect names, percentages, optional rings and a scrollable all-readings card with available charging status.

A real **0%** is preserved, same-model-name devices stay distinct, and loss of the last device closes the card without a reactive loop. With no reporting devices, it draws nothing. Saved layouts were left unchanged; this is a bar module, **not a restored desktop widget**.

**Historical verification:** identity, zero, filtering, charging, scrolling and disconnect cleanup passed isolated tests; rings and charging were inspected with **simulated readings**. **No battery-reporting peripheral was connected**, so real hardware data remains unverified.

### Tray reliability and per-application visibility

Themed and application fallback images are now separate; a failed themed lookup no longer changes its own source and causes a binding loop. No switch is needed. A live visual fixture recovered from missing themed artwork; real changing network-applet activity was not exercised.

To hide an application icon without stopping the app: **Settings → Bar → Layout**, scroll to **Tray**, and toggle that application's switch. Hidden apps remain listed so they can be restored. Historical actual Settings hide/show was checked and the preference restored. This is a saved visibility preference, not application termination.

## 9. Media, lyrics and weather

### Better timed-lyrics lookup and cache recovery

Browser/video titles such as **Artist - Song ft. Someone** also query the credited artist and cleaned title. Plain lyrics refresh after one day and survive lookup failures.

**Try it:** play a music video exposing metadata, click the island's music display and watch its lyrics area. When LRCLIB has matching timed lyrics, expect highlighted lines as playback advances. There is no new control; missing provider coverage or metadata can still mean no lyrics.

**Historical verification:** deterministic offline provider/cache and QML consumer checks passed. This is **not verification of live LRCLIB coverage, real-song synchronization or audible playback**.

### Optional wide player, player switching and artwork

**Reach it:** **Settings → Modules → Media player → Design → Panel**. Play something and click the bar media chip, or use `impasto open player`. Artwork, playback controls and lyrics appear side by side. **Card remains the default** and was restored.

With multiple media apps, click their name chips to switch. Selection clears when the panel closes; a disappearing player falls back automatically. With focus in the panel, **Space** plays/pauses, **Left/Right** seeks five seconds and **Escape** closes, subject to player capability. Progress polling runs every 250 ms only while a subscribing view needs it.

**Settings → Modules → Media cover → Shape → Rectangle / Circle** controls shared artwork across retained media surfaces. Rectangle remains default and was restored. Circle rotates while playing, pauses with playback and stops in game mode. Missing/transparent artwork keeps fallbacks.

**Historical verification:** focused keyboard/lifecycle/artwork tests and live empty/populated views, media-chip navigation, player switching and corrected lyrics-column layout passed. Fixtures were removed. **Real-song timed lyrics and audible playback were not verified** in the wide-player batch.

### Still note instead of the resting spectrum

**Reach it:** **Settings → Island → Music on the resting island**. Switch off for a still music note; on restores moving bars. It releases only the resting island's audio-analyser subscription, leaving retained edge spectra/other subscribers intact.

The moving appearance was preserved by default and original preferences restored. Historical lifecycle coverage used controlled media state, **not live playback**; installed settings and related display behavior were inspected.

### Weather units, colour icons and correct night state

- **Units:** **Settings → Modules → Weather → Units → °F / °C**. Open Control Centre and its forecast: current, feels-like, high/low and hourly values should follow the selected unit. Celsius remains default and was restored. Changes during a request queue correctly; an old-unit response cannot overwrite the new choice. Historically the live card changed **7°C → 44°F** and persistence/request races passed tests.
- **Artwork:** **Settings → Modules → Weather → Icons → In colour** adds Breeze artwork to the retained card/forecast, falling back to glyphs if an image is unavailable. **The theme's** icons remain the preserved default and were restored. Setting/card/hourly images were visually inspected historically.
- **Nighttime correctness:** clear weather uses a moon at night; partly cloudy uses its night variant. The weather location's **reported observation time**, sunrise and sunset determine this—not necessarily the laptop clock. Some rain/overcast glyphs look identical day/night. Check after sunset at the weather location; a cached reading may wait for the normal approximately 15-minute subscribed refresh.
- **Missing time:** automatic location may fall back to the laptop clock when the provider omits observation time. An explicitly configured city does **not** borrow the laptop clock, avoiding another-time-zone errors. Missing sun-time data retains the existing day fallback. No new switch controls these fixes.

Historical weather tests used deterministic provider cases for time boundaries, missing data/artwork and unit races; some installed card/navigation checks obtained real weather. Neither constitutes exhaustive live provider verification.

## 10. Lock screen and temporary Keep awake

### Keep awake without rewriting timeouts

**Correct navigation:** **Super+Comma → Control Centre** in the sidebar under **THE SHELL**, below Island → beside **Arrange the control centre**, click **Edit** → select the block containing **Wi-Fi / Bluetooth** (not its small remove button) → check **Keep awake** → right-click the grid background to finish. Use the small arrow below those tiles to reach its page if needed.

Click Keep awake: **No idle lock** means active; **Idle as set** restores normal behavior. It suppresses automatic idle lock, screen-off and suspend without changing configured timers. Manual locking still works. **It resets when the shell restarts** and was left off; it is not a persistent change to your timeout values.

**Historical verification:** the installed toggle and manual lock interaction were exercised; isolated tests covered restoring all three timers. **Full idle-duration suspend, waking an already darkened panel and physical multi-monitor behavior were not verified.** Keep awake reduces automatic lock protection while enabled; use it deliberately.

### Wallpaper-only background

**Reach it:** **Settings → Session → Lock screen → Background → Behind it → The wallpaper**. Lock normally; expect wallpaper instead of a capture of open windows, including with lock music Off. **The cover** or **The desktop** restores those prior modes. Wallpaper is **opt-in**, not a new unconditional default; original lock preferences were restored.

The lock does not wait for a desktop screenshot, missing/loading wallpaper leaves an opaque background, and paths with spaces/#/% are handled without bringing back the general desktop service/widget grid.

**Historical verification:** a real wallpaper lock and PAM password unlock succeeded with no desktop-capture files created. Existing capture-background and missing-path cases were isolated coverage. Physical multi-monitor behavior remains unverified.

### Layout, actual Caps Lock and password reveal

With multiple configured layouts, the lock shows the current layout beneath the password pill. On the recorded laptop, **Caps Lock switches English/Persian**, so try that and expect the label to follow. A separate **Caps Lock is on** warning reflects real capitalization state; it is not falsely triggered by the layout mapping. Verification temporarily removed the mapping, then restored it.

Click the account pill, enter a few **non-sensitive demonstration characters**, and use the **eye** to reveal/hide. Escape clears the entry. New entries start masked; clearing, returning to rest or starting authentication masks them again. Revealing on one surface does not reveal another. Beware shoulder surfing; do not reveal your real password for a demonstration.

**Historical verification:** layout, warning, eye control and real PAM unlock were exercised. Privacy/reset and separate-surface behavior passed isolated tests; physical multi-monitor lock surfaces were not tested. No passwords or credentials are recorded in this guide.

## 11. Wallpaper collections and search

Eclipse retains **separate static, animated and palette pages**, rather than importing a wholesale picker replacement.

**Reach it:** **Super+Alt+W** or `impasto open appearance`. Place test images in a nested collection such as `~/.local/share/wallpapers/Landscapes/Night/` on the laptop. Open folder tiles with Enter or a click, select an image and press Enter to apply. **Backspace** or the **..** tile goes up.

Images and videos are discovered throughout `~/.local/share/wallpapers/`, including nested folders; videos are no longer limited to `wallpapers/animated/`. Hidden files/folders are excluded and symlink cycles cannot traverse indefinitely.

Typing performs case-insensitive fuzzy name search **across the collection on the current static or animated page**, not only the current folder. Left/Right selects a match; Enter applies it. Typing alone never changes wallpaper; Enter with no match leaves it unchanged. Escape clears the query first and closes on the next press. Up/Down switches pages and clears the query. Palette browsing remains separate.

No existing wallpaper is automatically replaced by receiving the improvements. Historical live checks navigated nested folders, applied a test image, searched from the root and checked no-match behavior. Animated navigation and symlink cycles were isolated-test coverage. The original wallpaper was restored and demo collections removed. **Wallpaper favorites were mentioned in initial upstream planning but are not established as a completed batch by the retained history.**

## 12. Camera safety and gesture processing

The virtual camera now starts **off for fresh settings or a missing key**, while an explicitly saved on/off choice is preserved. No preference reset is required.

Gesture recognition uses one worker with MediaPipe VIDEO mode. Frames arriving while recognition is busy are skipped rather than queued, while video processing continues, avoiding the leaking API path.

**Reach it:** `impasto open camera`. On an already configured camera system, the Virtual camera switch is at the bottom; enable it and a reaction such as Thumbs up to try it. Do not install dependencies or enable a camera merely to inspect the default.

**Historical limitation:** the laptop had **no exposed camera device, required models or camera-effects Python dependencies**. Its panel showed **No camera is plugged in / Not set up**, and the unavailable switch was hidden. Scheduling and saved/fresh preferences passed simulated/isolated tests; **live reactions, webcam memory behavior and hardware photos remain unverified**. No packages or camera dependencies were installed as a side effect.

## 13. Translations: broader coverage, not a fully translated shell

**Reach it:** **Settings → System → This machine → Language**. Select **Español**, open Wi-Fi, Bluetooth and Sound from Control Centre, then return to **English**. Labels should update without restart.

Reported completed coverage includes:

- Wi-Fi/VPN controls, password prompts, connection labels, empty states and number-key hints.
- Bluetooth quick controls, paired-device status, power/connection progress and shell-authored failure guidance. Management stays with **bluetui**.
- The Sound output-selection keyboard hint.
- Shared network/Bluetooth status on the bar and Control Centre.
- Corrected language help text, which previously claimed only Settings was translated.

**Do not infer whole-shell translation.** Untranslated text falls back to English. Network names, device names and external/backend diagnostics—including network/VPN diagnostics—remain verbatim. Choosing a language does not alter connections, audio levels or key assignments.

**Historical verification:** focused Spanish → English live switching and isolated visual previews were reported; affected Bluetooth, Sound, Control Centre and related regressions passed. The laptop's selected language and connections were left unchanged. This is not proof of completeness or linguistic quality in every locale/surface.

## Recovered-laptop correction pass

These changes are scoped to retained Eclipse code; they do not adopt every new Impasto feature.

- **Control Centre arrangement:** the insertion index is published before its side. The marker must never evaluate a row using an index left over from the tray. Try moving a top-row button between the two sides in Settings → Control Centre → Panel → Edit, then moving it back.
- **Weather artwork dependency:** `breeze-icons` is now declared in `packages/pacman.txt`. It was already installed on this laptop; no package installation was needed. This corrects fresh-install dependency coverage, not a new icon style or preference.
- **Recording history:** the existing folder-model revision binding already updates dates and sizes. The focused regression now keeps the detail open during file growth. Its date label follows the shell language; this does not establish video playback or multi-screen capture support.
- **Retained localization:** upstream translations/localized dates are adapted to the existing panels, modules, lock, capture, shared controls and services. A contextual translation distinguishes timer **Start → Iniciar** from layout **Start → Principio**. Dates and weekday initials follow English/Spanish selection. Existing Eclipse-specific labels without translations fall back to English; this is not a promise that every visible string is translated.
- **Notification history:** preserve the sender's desktop-entry identity independently of its picture. A live default action takes precedence; otherwise a recognized sender can be focused or launched through retained desktop/window APIs, without restoring the dock. A saved notification must not invoke a new session's unrelated notification merely because its numeric ID was reused.

The individual feature chapters above describe earlier batches. The final verification entry distinguishes checks rerun in this pass from their historical evidence.

### Fresh verification and deployment — 2026-12-13

- On the SSH test laptop, `./setup check` passed Python, Lua, Bash, JSON and TOML syntax checks after the final code edit.
- All **28 focused tests passed** across `test_connection_language.py`, `test_notification_history.py`, `test_notification_rules.py`, `test_controls_readouts.py`, `test_recent_recordings.py`, `test_card_navigation.py`, `test_key_sheet.py`, `test_lock_idle.py`, `test_capture_names.py`, `test_capture_cli.py`, `test_state_feedback.py`, `test_media_player.py`, `test_weather_units.py`, `test_wallpaper_collection.py`, `test_wallpaper_search.py`, `test_tray_icon.py`, `test_launcher_actions.py` and `test_device_batteries.py`. These cover affected components/callers, not the whole suite.
- The first notification regression exposed asynchronous desktop-entry discovery in its fixture and a real display-name-only lookup gap. The fixture now waits for discovery; sender resolution now includes an exact display-name fallback after explicit identity lookup. The final run passed restart/ID reuse, default-action priority, sender launch/focus, special-workspace and unknown-sender cases.
- Deployed 70 focused Quickshell files; the installed-file backup is `/tmp/eclipse-residual-installed-ydNXI7/installed.tar`, with `installed-paths.txt`. Source originals are under `/tmp/eclipse-residual-parent-before`, `/tmp/eclipse-notification-originals-7gw7vZ` and `/tmp/eclipse-notification-discovery-originals-aqRKcb`; these temporary backups are not permanent storage.
- Visual preview on the laptop displayed English and Spanish timer labels, calendar names/weekday initials, notification history and the arrangement editor. Timer Start displayed **Iniciar** in Spanish. Fixtures used private state and a private D-Bus; they did not change the laptop's selected language or notifications.
- Hot reload retained the old translation singleton: installed calendar headings initially failed with `Tr.date is not a function`. A targeted Quickshell process restart resolved the stale runtime type. The installed Control Centre then visibly displayed December/Sunday and normal cards; its fresh log showed no translation-method errors. One shell instance remained. This is a deployment restart requirement for this new helper, not a source-test failure.
- `impasto status` responded after deployment; `hyprctl configerrors` was empty at the check. The Qt 6.12.0/6.12.1 build mismatch and QVariant IPC warnings remain. No package/service changes, full sync/install, compositor reload or daily-workstation deployment occurred.
- Notification fallback activation was exercised in isolated regressions, not by opening personal notifications. Physical multi-monitor, HDR, camera/peripheral hardware and real recording playback remain unverified in this pass.

To inspect the installed result yourself: run `impasto open controls` on the laptop; check the calendar and notifications column. Use Settings → Control Centre → Panel → Edit for button arrangement. Select Spanish in the shell's language setting, then open Timer to see **Iniciar**, and return to your preferred language. The feature chapters below/above give the rest of the accumulated walkthroughs.

## Commit-by-commit coverage

[The companion audit covers all 91 upstream commits](UPSTREAM-COMMIT-AUDIT.md), including exact commit links and reasons for each disposition. Its counts classify historical evidence, not newly verified source: 55 historically implemented/adapted, 2 already covered, 6 conflicting exclusions, 13 new-feature/decision items and 15 requiring source audit.

The six retained-code audit leads were compared with recovered source and addressed in the correction pass above. The matrix counts remain the original historical classification, not a recomputed number of fully integrated commits. The later remaining-runtime repair pass below resolves the static-recording failure and Qt package mismatch; original audit counts are not retroactively recomputed.

## Remaining-runtime repair pass

Confirmed source corrections: private task-state/panel-name arrays now live outside
IPC handlers, preserving command arguments and JSON responses without unsupported
QVariant property exports. Hover placement checks the current source rather than
trusting an ownership binding that can lag during chip removal. The focused bar
fixture reproduced the original null-width error before this correction.

The currently running laptop clipboard watcher was healthy; its current log did
not reproduce the historical respawn warning. No speculative retry or clipboard
policy change was added. Physical hardware inventory exposes one eDP-1 output,
no `/dev/video*` devices, and only a mains power supply. Camera, battery,
physical multi-monitor and HDR acceptance cannot be claimed from this target.

### Static-recording correction

A controlled unchanged 640×360 region reproduced the old failure: 1 H.264 packet,
zero duration, mpv exit 2 with “no audio or video data played.” Animating the same
region produced a valid timeline, isolating compositor-damage starvation. The
actual checkout recorder now passes `--no-damage` to wf-recorder only. After the
fix, the static case produced 165 packets/164 decoded frames, 2.7215 seconds, and
mpv playback-restart followed by EOF with exit 0. Synthetic windows, videos and
private state were removed; existing recordings were not touched.

Try a window recording on the laptop, leave the window unchanged for a few
seconds, stop, then play the newest entry in the Record panel. New recordings
should play even without visible movement. This does not repair earlier files.

### Quickshell package repair and fresh verification

Quickshell remains **0.3.2-1**, rebuilt from the unchanged official Arch package
recipe pinned at [341378af](https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell/-/commit/341378af3c7a59abd642842b61a2831f89220ae9),
against installed **Qt 6.12.1**. Only this package was reinstalled; Qt and the rest
of the system were not upgraded/downgraded. The missing CLI11 build dependency
was signature-verified and extracted privately rather than installed. The local
package is unsigned and retains the repository version; hash/build metadata
identify it, and a future repository reinstall may replace it.

- Package/evidence directory: `/home/arsalan/.cache/eclipse-quickshell-rebuild.z2uXNL/`.
- Rebuilt package SHA-256: `e5409bd99509deb0f777a0a4e6e7a14d20d3850a944860289bf5a10f6be9b113`.
- Original signed package and signature: the directory's `rollback/` subdirectory.
- `qs --private-check-compat`: exit 0. Disposable QtQuick/Quickshell process loaded
  and exited cleanly without the mismatch warning.
- After the last source change and package repair, `./setup check` passed Python,
  Lua, Bash, JSON and TOML syntax checks. All **13 focused tests passed** in
  `test_fullscreen_bar.py`, `test_capture_names.py`, `test_capture_cli.py`,
  `test_recent_recordings.py`, `test_connection_language.py`,
  `test_notification_history.py` and `test_notification_rules.py`.
- Deployed only `Commands.qml`, `bar/Bar.qml` and `scripts/record.py`. Installed
  originals: `/home/arsalan/eclipse-runtime-installed-ep19Nw/`; source originals:
  `/tmp/eclipse-runtime-source-before-FPEALb/` and
  `/home/arsalan/eclipse-recording-backup-In7VcI/`.
- Restarted only the laptop Quickshell. One live shell instance remained; its
  fresh log showed Configuration Loaded without ABI, QVariant IPC or null-hover
  geometry errors. The settled Control Centre was visually inspected, panel
  enumeration/opening worked, invalid panel/task-state errors stayed correct,
  and `hyprctl configerrors` was empty. One clipboard watcher was running.
- Test fixtures, synthetic recording windows and captures were removed. The
  workstation configuration/checkout, user recordings and preferences were not
  modified. No compositor restart, login change or unrelated service change.

Rollback of code should restore only focused files, then restart laptop
Quickshell. Reinstalling the original signed package restores the old Qt mismatch;
it is a rollback artifact, not the preferred working package.

## 14. Remaining decisions, exclusions and unknowns

### Owner decisions — 2026-12-13

The walkthrough resolves the proposal decisions listed below; historical audit
classifications remain unchanged. No proposal was deferred.

**Accepted; subsequently implemented in the feature pass below:**

| Feature | Agreed scope |
| --- | --- |
| Wallpaper favorites | Persistent star/unstar and favorites view; preserve existing collection and browsing. |
| Scratchpad bar indicator | Compact pill/app icons for existing scratchpads, without dock or named-pad management. |
| Per-application palette opt-outs | Stop selected supported palette writers; re-enable applies current palette immediately. Preserve Eclipse integrations and shared material policy. Does not restore a previous app theme. |
| Existing-language completion | Complete retained English/Spanish surfaces, including edge notes; no new language or removed widgets. |

**Excluded:** the previewed Jason/Lucia wallpaper; below-floor software dimming;
EasyEffects integration; song identification; named-scratchpad management;
all-monitor Overview; all-screen capture selection; calendar agenda; on-screen
keyboard; Eclipse-managed printing setup; shell-only installation; optional
upstream recommendation-list update. Existing app/manual workflows stay intact.

The earlier “proposed”, “requires a decision” and “unadopted” descriptions below
are historical context, superseded by these choices. They are not pending owner
questions. The four accepted additions are implemented and covered by the focused
feature pass below. Hardware limits remain separate verification debt.

This is a user guide, not the separate commit-by-commit audit matrix. The following limits are established by the retained history; they must not be silently presented as completed:

- **Not restored by design:** dock, general desktop widgets, pets and games; the merged connections UI and upstream Bluetooth pairing/discovery/trust/forgetting remain excluded in favor of Eclipse panels and bluetui.
- **Already covered rather than newly imported:** Eclipse's special-workspace filtering, empty-workspace preservation and narrower monitor recovery. Overview-resize, camera, tray and HDR fixes were later recognized as already integrated and were not separate additional implementations.
- **Investigated but unchanged:** a suspected palette-update race did not reproduce on the laptop's Quickshell. No new queue was added.
- **Agenda/calendar work:** deferred because the relevant upstream calendar patches depend on an agenda service/features Eclipse did not have. No completed agenda feature is established here.
- **Not part of the scratchpad batch:** named-scratchpad creation/settings and new keybindings. Displaying an already occupied named scratchpad is implemented; creating a management UI is not established.
- **Proposed, not established complete—not accepted exclusions:** shell-only installation and its Neovim migration guard; broader per-application theme opt-outs/registry adaptations; wallpaper favorites; any translation gaps beyond the retained correction pass; all-screen overview and named-scratchpad settings; calendar agenda; below-floor software dimming; and multi-screen capture. Lack of a completion report is not a decision to reject them. Preserve OMP/Strata/Telegram integrations, existing removed-writer decisions and compositor material ownership rather than assuming proposals landed.
- **Privileged/permission-sensitive choices require explicit scope before deployment:** printing setup would start CUPS/Avahi and alter name resolution; the on-screen keyboard involves uinput/input-injection permissions, and the original review flagged incomplete first-install activation. No completed installation of either is established by this history.
- **Other unproven bundled enhancements:** Song identification would record approximately 12 seconds of speaker output and use external recognition tooling; it is not the still-note option. Its privacy/dependency scope must be decided. EasyEffects integration and a scratchpad indicator in the workspace strip also lack completion evidence; they are not established by the Sound controls or Overview tiles.
- Upstream commit `42d6393` removes useful settings in favor of blanket behavior. Eclipse retains opt-ins where described in this guide; following upstream unconditional defaults is not a requirement.
- **Static and animated recording playback** now have real capture/mpv evidence from this pass. HDR-specific behavior, battery/peripheral readings, camera hardware and physical multi-monitor behavior remain limited by available hardware; a passed fixture is not a substitute for those observations.

### Known environment warnings and operational cautions

Earlier laptop reports recorded Quickshell built against **Qt 6.12.0** while running with **Qt 6.12.1**, including crash dialogs during some restarts. **The remaining-runtime pass above fixes the package mismatch with a same-version rebuild.** This does not claim every historical crash was caused by the mismatch.

New QML types sometimes required restarting **only the laptop's Quickshell**, because a hot reload retained an old type registry/component. A pre-existing supervisor also once created a duplicate instance during restart; that duplicate was removed. This is historical context, not an instruction to restart your daily desktop.

The remaining-runtime pass fixes reproduced **QVariant/IPC-property warnings** and bar null-width errors during hover-source removal. The clipboard watcher was healthy and its historical warning did not recur; no speculative retry change was added. The historical compositor key warning **`plugin.dynamic_cursors.shake.enabled`** was absent from the current `configerrors` result, but no deliberate fix to that key was made here.

Earlier batches reported focused Python/Lua/QML/CLI regressions, live pointer/keyboard checks and `./setup check` syntax checks for Python, Lua, Bash, JSON and TOML. Those are historical reports except for checks explicitly repeated in the new verification entry. Hardware/provider gaps remain open. Recovered source confirms the accumulated uncommitted branch; this does not establish a fresh all-feature acceptance run.

The historical reports recorded focused backups and restored temporary preferences. The correction pass creates new focused backups on the laptop, preserves its accumulated uncommitted work, and does not substitute the daily-use workstation as a development target.

## 15. Four approved additions — test-laptop implementation

### Wallpaper favorites

On the laptop, run `impasto open appearance`. Center a picture or animated
wallpaper, then click **☆** in the footer. Its tile gains a **★**, distinct from
the applied wallpaper's checkmark. Click **Favourites** for a flat collection
across folders; **All wallpapers** returns to the previous folder. Search still
works, and still/animated wallpapers remain separate pages. Click **★** again
to unstar. Starring does not apply the wallpaper.

Stars survive a shell restart and profile switch/reset. Missing files are
hidden rather than breaking browsing; their saved stars return if discovery
finds those paths again. No wallpaper or default was added/replaced.

### Scratchpad workspace-strip pill

Send a disposable window to the existing scratchpad with **Super+Shift+S**.
The workspace strip now shows its pill and up to four distinct application
icons even while hidden. **Left-click** shows/hides it. While a pad window is
focused, **right-click its pill** to return that window to the underlying
numbered workspace. Other windows stay in the pad. Existing **Super+S** and
numbered-workspace recovery bindings are unchanged.

Occupied existing named special workspaces also appear; this does not add
named-pad creation or settings. An open empty pad remains hideable, while an
empty hidden pad disappears. A pad open on another monitor does not light this
monitor's pill. No dock is restored.

### Application palette ownership

Open **Settings → Appearance → Wallpaper → Applications**. All retained writers
start enabled: kitty, OMP, btop, cava, yazi, Neovim, imv, GTK, Strata, Nautilus
folder icons, Qt/KDE, Telegram, Spotify and Zen.

Turn a switch off before giving that application your own theme. Eclipse stops
future target-owned palette/font/native-background writes; it does **not**
restore a previous theme. Turn it back on to apply the current palette without
choosing a different wallpaper. This ownership choice survives profile switches
and resets. Nautilus folder icons are independent of GTK. Shared GTK/Qt settings
and compositor effects can still affect an opted-out app; this is not visual
isolation. App-specific import/activation requirements still apply, including
Telegram's native theme import.

Palette, font and target changes share one writer. Changes made while it is
busy coalesce to the latest coherent settings and palette. Setup skips disabled
preparation without recording it as completed, so later setup can retry. No
shell-only installer or removed integration was introduced.

### Retained English/Spanish coverage

Choose **Settings → System → Machine → Language**, then inspect the OMP panel,
VPN editor, key sheet/session hints, existing focus/material controls and lock
feedback. They follow the current language, including shell-owned feedback
already on screen. Return to your preferred language afterward. Existing
localized dates, capture controls and edge-note placeholders remain covered.
User-written notes, paths, device/profile/model/provider names and external
diagnostics stay verbatim. Missing entries retain the English fallback; no
third language or removed desktop widgets are added.

### Verification and rollback

Observed on the SSH test laptop after the final code edit:

- `./setup check`: Python, Lua, Bash, JSON and TOML passed.
- **30 focused Python tests passed** across palette targets/queue/setup retry,
  favorites, wallpaper search, workspace apps/state, connection language, Strata,
  KDE file-manager/app integration, OMP setup/sessions, controls, lock/idle,
  panel shortcuts, key sheet, power profiles and recent recordings.
- `node --test tests/test_omp_theme.mjs`: **2 passed**. Node emitted its existing
  module-type warning; no package manifest change was needed for this feature.
- Favorites tests exercised restart, unstar, absent/returning files, nested-folder
  search, still/animated separation, empty selection and profile reset/switch.
- Isolated production UI received real QtTest clicks on the kitty switch and
  favorite controls. English/Spanish application lists, OMP and scratchpad
  snapshots were inspected. Wallpaper media paths in that fixture were synthetic,
  so its blank thumbnails are not evidence of installed artwork quality.
- The real workspace strip component, connected to the laptop's compositor,
  received show → hide → show → right-click-return interactions for a disposable
  Kitty window. Its window actually moved back to the numbered workspace.
- Deployed **18 Quickshell files** and restarted only the laptop shell. Installed
  Appearance showed the Favorites control with real wallpaper thumbnails. One
  shell instance remained; fresh log had Configuration Loaded without QML
  errors, and `hyprctl configerrors` was empty after the input smoke.
- Source backup: `/home/arsalan/eclipse-four-before-pX0gjw/source.tar`.
  Installed originals: `/home/arsalan/eclipse-four-installed-gnK5oG/installed.tar`,
  with `paths.txt`. Restore only the focused paths, then restart laptop Quickshell;
  do not overwrite unrelated accumulated changes.

The full Settings navigation was not driven end to end; its production
Appearance section was rendered/clicked in an isolated window instead. Hardware
multi-monitor acceptance and authenticated application-specific activation remain
limited as described earlier. No full sync/install, package/service/permission
changes, compositor reload or daily-workstation edits occurred. Temporary smoke
windows/scripts were removed; laptop language, favorites and palette switches
were not changed by the isolated fixtures.

## Upstream tracking after publication

Eclipse records Impasto `311b808afaef4f5eb729fbbd4df8ed7e1db77bdb` as a
reviewed ancestor using a content-preserving merge. This acknowledges the whole
reviewed range, including explicitly excluded proposals; it does not import
Impasto's tree or mean every feature was adopted. The audit and decisions above
remain the feature-level record.

GitHub's behind count can now identify commits after that reviewed tip instead
of repeatedly counting the selectively integrated range. Check Impasto's current
`main` against Eclipse's `main` for new commits. New commits require review;
do not automatically merge or deploy them. Eclipse's desktop updater tracks the
Eclipse branch on `origin`, not Impasto, and must continue to pull Eclipse only.
GitHub's fork comparison is ancestry-based and is not a hardware acceptance or
security verification claim.
