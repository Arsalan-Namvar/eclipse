# Sourced by setup. Existing applied stamps remain valid across the CLI cutover.
ONBOARD=$STATE/onboarding
APP_STATE=${XDG_STATE_HOME:-$HOME/.local/state}/quickshell
CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}
DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
REQUIRED=(defaults plugins strata sine)
OPTIONAL=(spotify telegram face camera)
declare -A LABEL=(
    [defaults]='Desktop defaults and GTK appearance' [plugins]='Hyprland effects (shake to find and refraction)'
    [strata]='Strata file manager and file picker' [sine]='Zen browser and Sine'
    [spotify]='Spotify and its Eclipse theme' [telegram]='Telegram theme import'
    [face]='Face unlock' [camera]='Virtual camera effects' [cursors]='Eclipse cursor theme'
    [omp]='Oh My Pi and Eclipse skills' [splash]='Plymouth boot splash'
    [system]='System integration files' [login]='SDDM login manager' [quickemu]='Virtual machine tools'
    [strata-bin]='Strata file manager and file picker' [zen-browser-bin]='Zen browser and Sine'
    [spicetify-cli]='Eclipse theming in Spotify' [mpvpaper]='Animated wallpapers'
    [wl-screenrec]='GPU-accelerated screen recording' [blesh-git]='Enhanced Bash line editing'
    [herdr-bin]='Herdr terminal workspaces' [localsend-bin]='Local network file sharing'
    [whitesur-icon-theme]='WhiteSur application icons' [bibata-cursor-theme-bin]='Bibata fallback cursors'
)
declare -A FEATURE_PACKAGES=([strata]=strata-bin [sine]=zen-browser-bin [spotify]='spotify spicetify-cli' [quickemu]=quickemu)

remember() { act mkdir -p "$ONBOARD" && act touch "$ONBOARD/$1"; }
forget() { act rm -f -- "$ONBOARD/$1"; }
package_skipped() { [[ -f $ONBOARD/skip-package-$1 ]]; }
feature_skipped() {
    local package
    for package in ${FEATURE_PACKAGES[$1]:-}; do package_skipped "$package" && return 0; done
    return 1
}

# Declining, EOF and unattended runs must not authorize sensitive operations.
confirm() {
    local answer
    (( ! NOCONFIRM )) && [[ -t 0 ]] || return 1
    read -rp "  $1 [y/N] " answer && [[ $answer == [Yy] || $answer == [Yy][Ee][Ss] ]]
}

in_session() { [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && hyprctl version >/dev/null 2>&1; }
needs_session() { [[ $1 =~ ^(defaults|plugins|strata|sine|spotify|telegram|face|camera)$ ]]; }

zen_program() {
    local file
    while IFS= read -r file; do
        if [[ $file == */application.ini && -f $file ]]; then dirname "$file"; return; fi
    done < <(pacman -Qlq zen-browser-bin 2>/dev/null)
    return 1
}

strata_portal_ready() {
    gdbus call --session --timeout 5 --dest org.freedesktop.impl.portal.desktop.strata \
        --object-path /org/freedesktop/portal/desktop --method org.freedesktop.DBus.Properties.Get \
        org.freedesktop.impl.portal.FileChooser version >/dev/null 2>&1
}

install_aur() {
    local package=$1 answer
    local -a yes=()
    (( ! NOCONFIRM )) || yes=(--noconfirm)
    while :; do
        # A helper can exit successfully after its own confirmation was declined.
        if pacman -T "$package" >/dev/null; then
            forget "skip-package-$package"; return 0
        fi
        if (( DRY )); then say "would install $package from the AUR"; return 0; fi
        if aur_helper && "$HELPER" -S --needed "${yes[@]}" "$package" && pacman -T "$package" >/dev/null; then
            forget "skip-package-$package"; return 0
        fi
        say "failed   $package — ${LABEL[$package]:-$package}"
        (( ! NOCONFIRM )) && [[ -t 0 ]] || return 1
        while :; do
            read -rp '  [c]ancel installation / [s]kip package / [r]etry [c]: ' answer || return 1
            case $answer in
                r|R) break ;;
                s|S) remember "skip-package-$package" || fail "could not save the skip for $package"
                     say "unavailable: ${LABEL[$package]:-$package}. Run eclipse repair to try again."
                     return 0 ;;
                c|C|'') return 1 ;;
            esac
        done
    done
}

skip_summary() {
    local package
    while IFS= read -r package; do
        if package_skipped "$package"; then say "unavailable: ${LABEL[$package]:-$package} ($package)"; fi
    done < <(names "$REPO/packages/aur.txt")
    say 'Use eclipse repair to restore skipped apps or retry an integration.'
}

integration_done() {
    [[ ! -f $ONBOARD/queued-$1 ]] || return 1
    case $1 in
        defaults) applied app-defaults-v2 ;;
        plugins) applied plugins && [[ ! -f $ONBOARD/plugins-stale && ! -f $PLUGINS_PENDING ]] ;;
        splash) applied eclipse-splash ;;
        *) applied "$1" ;;
    esac
}

# Only adopt settings supported by positive evidence. An absent stamp alone
# is not a reason to overwrite an existing integration.
adopt_integration() {
    local feature=$1 portal profile program
    case $feature in
        plugins)
            portal=$(hyprctl plugin list 2>/dev/null) || return 1
            [[ $portal == *dynamic-cursors* && $portal == *hyprglass* ]] || return 1
            ;;
        strata)
            portal=$CONFIG_HOME/xdg-desktop-portal/hyprland-portals.conf
            [[ -f $portal ]] || portal=$CONFIG_HOME/xdg-desktop-portal/portals.conf
            grep -qE '^org\.freedesktop\.impl\.portal\.FileChooser=strata(;|$)' "$portal" 2>/dev/null &&
                [[ $(xdg-mime query default inode/directory) == io.github.lgse.Strata.desktop ]] &&
                grep -qs '^Name=org.freedesktop.FileManager1$' "$DATA_HOME/dbus-1/services/io.github.lgse.Strata.FileManager1.service" &&
                strata_portal_ready || return 1
            ;;
        sine)
            [[ -s $APP_STATE/zen-profile ]] || return 1
            profile=$(<"$APP_STATE/zen-profile")
            program=$(zen_program) || return 1
            [[ -f $profile/prefs.js && -s $profile/chrome/JS/sine.sys.mjs &&
               -s $profile/chrome/utils/chrome.manifest && -s $program/config.js &&
               -s $program/defaults/pref/config-prefs.js ]] || return 1
            ;;
        *) return 1 ;;
    esac
    stamp "$feature"
    if [[ $feature == plugins ]]; then act rm -f "$PLUGINS_PENDING"; forget plugins-stale; fi
    say "kept     ${LABEL[$feature]} — already configured"
}

optional_off() {
    case $1 in
        strata|spotify|telegram)
            local status=0
            python3 "$THEME_MANAGER" target-enabled "$1" || status=$?
            (( status == 3 )) ;;
        *) return 1 ;;
    esac
}

run_integration() {
    local feature=$1 status=0
    # These functions can also be called directly by internal desktop actions.
    # In a wizard a refusal returns to the menu instead of exiting setup.
    SOFT=$feature
    case $feature in
        quickemu) ;;
        system) (verb_system) || status=$? ;;
        login) (verb_login) || status=$? ;;
        *) "verb_$feature" || status=$? ;;
    esac
    SOFT=
    if (( status == 0 )); then
        forget "queued-$feature"
        forget "failed-$feature"
        if [[ $feature == plugins ]]; then forget plugins-stale; fi
        case $feature in
            login) if (( RESTORE )); then act rm -f -- "$APPLIED/login"; else stamp login; fi ;;
            telegram|omp|cursors|system|quickemu) stamp "$feature" ;;
        esac
    else
        remember "failed-$feature"
    fi
    return "$status"
}

first_login_due() {
    local feature=$1
    if feature_skipped "$feature"; then return 1; fi
    if [[ -f $ONBOARD/queued-$feature ]]; then return 0; fi
    if integration_done "$feature"; then return 1; fi
    if [[ $feature == plugins ]]; then
        [[ ! -f $ONBOARD/no-plugins ]] && [[ -f $ONBOARD/ready || -f $PLUGINS_PENDING || -f $ONBOARD/plugins-stale ]]
    else
        [[ -f $ONBOARD/ready && ! -f $ONBOARD/no-extras ]] || return 1
        case $feature in defaults|strata|sine) return 0 ;; esac
        [[ ! -f $ONBOARD/optional-reviewed ]] && ! optional_off "$feature"
    fi
}

pending_login() {
    local feature
    for feature in "${REQUIRED[@]}" "${OPTIONAL[@]}"; do
        if first_login_due "$feature"; then return 0; fi
    done
    return 1
}

wizard_step() {
    local feature=$1 answer
    while ! run_integration "$feature"; do
        say "pending  ${LABEL[$feature]}"
        read -rp '  [r]etry / [c]ontinue with other steps / [q]uit [c]: ' answer || return 2
        case $answer in r|R) ;; q|Q) return 2 ;; *) return 1 ;; esac
    done
}

verb_first_login() {
    in_session || fail 'first-login setup needs a running Hyprland session'
    if (( AUTO && ! DRY )) && [[ -n ${USER:-} && -d /var/cache/hyprpm/$USER && ! -f $ONBOARD/no-plugins ]]; then
        local loaded
        hyprpm reload >/dev/null 2>&1 || true
        loaded=$(hyprctl plugin list 2>/dev/null) || loaded=
        if [[ $loaded != *dynamic-cursors* || $loaded != *hyprglass* ]] && hyprpm list 2>/dev/null | grep -qw true; then
            remember plugins-stale
        fi
    fi
    pending_login || { if (( ! AUTO )); then say 'No first-login steps are pending. Use eclipse repair to revisit setup.'; fi; return 0; }
    if (( AUTO )); then
        if (( DRY )); then say 'would open Eclipse first-login setup in Kitty'; return 0; fi
        exec kitty --class eclipse-first-login --title 'Eclipse first-login setup' --hold "$REPO/setup" first-login
    fi
    [[ -t 0 ]] && (( ! NOCONFIRM )) || fail 'first-login setup needs an interactive terminal'
    if (( DRY )); then say 'would finish the pending session integrations'; return 0; fi
    mkdir -p "$STATE"
    exec {onboard_lock}>"$STATE/onboarding.lock"
    flock -n "$onboard_lock" || fail 'Eclipse first-login setup or repair is already open'
    pending_login || return 0
    section 'Eclipse first-login setup'
    local feature status
    for feature in "${REQUIRED[@]}"; do
        first_login_due "$feature" || continue
        if [[ ! -f $ONBOARD/queued-$feature ]] && adopt_integration "$feature"; then continue; fi
        status=0
        wizard_step "$feature" || status=$?
        if (( status == 2 )); then return 0; fi
    done
    for feature in "${OPTIONAL[@]}"; do
        first_login_due "$feature" || continue
        if confirm "Set up ${LABEL[$feature]} now?"; then run_integration "$feature" || true; fi
        forget "queued-$feature"
    done
    remember optional-reviewed
    if pending_login; then say 'Required steps are still pending. Resume with eclipse first-login.'
    else say 'First-login setup complete. Optional and skipped features are available in eclipse repair.'; fi
}

repair_status() {
    if feature_skipped "$1" || package_skipped "$1"; then printf skipped
    elif [[ -f $ONBOARD/failed-$1 ]]; then printf failed
    elif [[ -f $ONBOARD/queued-$1 ]]; then printf pending
    elif integration_done "$1"; then printf complete
    elif [[ $1 =~ ^(defaults|plugins|strata|sine)$ ]]; then printf pending
    else printf available; fi
}

verb_repair() {
    (( EUID != 0 )) || fail 'run eclipse repair as the desktop user, not root'
    [[ -t 0 ]] && (( ! NOCONFIRM )) || fail 'repair needs an interactive terminal'
    local feature state group package choice detail
    local -a items=() features=("${REQUIRED[@]}" "${OPTIONAL[@]}" cursors omp splash system login quickemu)
    while IFS= read -r package; do
        case $package in strata-bin|zen-browser-bin|spotify|spicetify-cli|quickemu) ;;
            *) if package_skipped "$package"; then features+=("$package"); fi ;; esac
    done < <(names "$REPO/packages/aur.txt")
    if (( ! DRY )); then
        mkdir -p "$STATE"
        exec {onboard_lock}>"$STATE/onboarding.lock"
        flock -n "$onboard_lock" || fail 'Eclipse first-login setup or repair is already open'
    fi
    section 'Eclipse repair'
    for group in skipped failed pending available complete; do
        for feature in "${features[@]}"; do
            state=$(repair_status "$feature")
            if [[ $group == "$state" ]]; then
                items+=("$feature")
                printf '  %2d. %-56s [%s]\n' "${#items[@]}" "${LABEL[$feature]:-$feature}" "$state"
            fi
        done
    done
    read -rp '  Choose a feature (Enter to exit): ' choice || return 0
    [[ -n $choice ]] || return 0
    [[ $choice =~ ^[1-9][0-9]?$ ]] && (( choice <= ${#items[@]} )) || fail 'invalid repair choice'
    feature=${items[choice-1]}
    say "${LABEL[$feature]:-$feature} — $(repair_status "$feature")"
    case $feature in
        strata) detail='configure folder handling and restart the file-picker portal; close Strata dialogs first' ;;
        sine) detail='install Sine in the chosen Zen profile and write browser loader files (sudo as needed)' ;;
        spotify) detail='apply the palette to Spotify if its files are already writable; no permission changes' ;;
        plugins) detail='build and load the desktop effects with hyprpm (sudo)' ;;
        face) detail='configure Howdy and optionally enroll a face (sudo)' ;;
        camera) detail='install the virtual camera and its models (sudo)' ;;
        splash) detail='change Plymouth boot files and rebuild the initramfs (sudo)' ;;
        system) detail='apply tracked system files, preserving the current login manager (sudo)' ;;
        login) if (( RESTORE )); then detail='restore the saved login-manager enablement (sudo)'
               else detail='offer to switch to SDDM for the next boot (sudo)'; fi ;;
        quickemu) detail='install the VM package if missing (sudo)' ;;
        *) detail="set up ${LABEL[$feature]:-$feature}" ;;
    esac
    say "Will $detail."
    for package in ${FEATURE_PACKAGES[$feature]:-$feature}; do
        if package_skipped "$package" || { [[ -n ${FEATURE_PACKAGES[$feature]:-} ]] && ! pacman -T "$package" >/dev/null; }; then
            say "May install $package (sudo)."
        fi
    done
    if needs_session "$feature" && ! in_session; then say 'Hyprland is not running here; session work will be queued.'; fi
    confirm 'Continue?' || return 0
    for package in ${FEATURE_PACKAGES[$feature]:-$feature}; do
        if package_skipped "$package" || [[ -n ${FEATURE_PACKAGES[$feature]:-} ]]; then
            install_aur "$package" || fail "repair cancelled or $package could not be installed"
            if package_skipped "$package"; then return 0; fi
        fi
    done
    if [[ -z ${FEATURE_PACKAGES[$feature]:-} ]] && [[ ! $feature =~ ^(defaults|plugins|telegram|face|camera|cursors|omp|splash|system|login)$ ]]; then
        say "ready    ${LABEL[$feature]:-$feature}"
        return 0
    fi
    if needs_session "$feature" && ! in_session; then
        remember "queued-$feature"
        say 'Pending — first-login setup will finish this in Hyprland.'
        return 0
    fi
    run_integration "$feature" || fail 'repair did not finish; see the error above'
}

install_login_choice() {
    local manager=$ROOT/etc/systemd/system/display-manager.service
    if (( DRY )); then say 'would offer SDDM if needed and prompt to reboot after successful installation'; return 0; fi
    if [[ -z $ROOT && ! -e $manager && ! -L $manager ]]; then
        if confirm 'Enable SDDM graphical login for the next boot?'; then verb_login
        else say 'With no graphical login, sign in at the console and run Hyprland.'; fi
    elif [[ -z $ROOT && $(basename "$(readlink "$manager")") != sddm.service ]] && confirm 'Switch the existing login manager to SDDM?'; then
        verb_login
    fi
}
