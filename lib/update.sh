# Sourced by setup in package mode. ARGS contains the original update argv.

packaged_build_install() (
    local expected=$1 no_confirm=$2 work archive
    work=$(mktemp -d -- /tmp/eclipse-update.XXXXXXXXXX) || fail 'could not create a workspace for the Eclipse package'
    trap 'rm -rf -- "$work"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    # Do not let a checkout, Git URL rewrites, hooks or user makepkg settings
    # choose the source or change what runs during the official build.
    local -a clean=(env -i PATH=/usr/bin:/bin HOME="$work" GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0)
    "${clean[@]}" git -C "$work" clone --quiet --single-branch --no-tags --branch main \
        https://github.com/Arsalan-Namvar/eclipse.git source \
        || fail 'Eclipse package not changed: could not clone official main'
    [[ $("${clean[@]}" git -C "$work/source" rev-parse HEAD) == "$expected" ]] \
        || fail 'Eclipse package not changed: official main moved during download; run eclipse update again'
    cd "$work/source"
    "${clean[@]}" PKGDEST="$work" PKGEXT=.pkg.tar.zst makepkg \
        || fail 'Eclipse package not changed: package build failed'

    local -a packages=("$work"/eclipse-*.pkg.tar.zst)
    [[ ${#packages[@]} == 1 && -f ${packages[0]} ]] \
        || fail 'Eclipse package not changed: build did not produce one Eclipse package'
    archive=${packages[0]}
    local -a flags=()
    if (( no_confirm )); then flags+=(--noconfirm); fi
    sudo pacman -U "${flags[@]}" -- "$archive" \
        || fail 'pacman did not complete successfully; desktop changes were not applied'
)

packaged_update() {
    local installed revision applied= target arg no_confirm=0
    local -a flags=()
    for arg in "${ARGS[@]}"; do
        case $arg in
            --skip-system|--restore|-n|--dry-run) flags+=("$arg") ;;
            --noconfirm) flags+=("$arg"); no_confirm=1 ;;
        esac
    done

    read -r installed < "$REPO/version" && [[ -n $installed ]] \
        || fail 'could not read the installed Eclipse package version'
    read -r revision < "$REPO/revision" && [[ $revision =~ ^[0-9a-f]{40}$ ]] \
        || fail 'could not read the installed Eclipse package revision'
    if [[ -r $STATE/version ]]; then IFS= read -r applied < "$STATE/version" || true; fi

    section package
    if [[ $installed == "$applied" ]]; then
        target=$(python3 "$REPO/home/.config/quickshell/scripts/version.py" package-revision) \
            || fail 'could not check official Eclipse main; no changes made'
        if [[ $target == "$revision" ]]; then
            say "Eclipse package $installed is up to date; desktop files are already applied"
            return 0
        fi
        if (( DRY )); then
            say "would build and install Eclipse from official main (${target:0:12}) with pacman"
            say 'would then apply tracked desktop files from the new package; no reboot'
            return 0
        fi
        packaged_build_install "$target" "$no_confirm" || return $?
        read -r installed < "$REPO/version" || fail 'could not read the newly installed Eclipse package version'
        say "installed Eclipse package $installed"
    else
        say "Eclipse package $installed is already installed; no rebuild needed"
    fi

    section 'desktop files'
    if ! "$REPO/setup" apply-update "${flags[@]}"; then
        fail "Eclipse package $installed is installed, but desktop changes did not finish; run eclipse update to retry applying it"
    fi
    if (( DRY )); then
        say "previewed applying desktop files from Eclipse package $installed"
    else
        say "applied desktop files from Eclipse package $installed"
    fi
}
