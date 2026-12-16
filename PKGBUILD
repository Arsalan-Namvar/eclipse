pkgname=eclipse
pkgver=0
pkgrel=1
pkgdesc='Eclipse desktop setup and configuration for Arch Linux'
arch=('any')
url='https://github.com/Arsalan-Namvar/eclipse'
license=('GPL-3.0-only')
depends=('bash' 'git' 'python' 'sudo' 'base-devel')
options=('!strip')

prepare() (
    set -o pipefail
    cd "$startdir"
    local file revision count dirty
    local -a paths=(setup bin/eclipse completions/eclipse lib apps home system packages LICENSE README.md)
    local -a exclude=(
        ':(exclude,glob)**/node_modules/**'
        ':(exclude,glob)**/__pycache__/**'
        ':(exclude,glob)**/.*cache/**'
        ':(exclude,glob)**/.venv/**'
        ':(exclude,glob)**/build/**'
        ':(exclude,glob)**/dist/**'
        ':(exclude,glob)**/*.py[co]'
        ':(exclude,glob)**/*.pkg.tar.*'
    )

    revision=$(git rev-parse HEAD)
    count=$(git rev-list --count HEAD)
    dirty=$(git status --porcelain -- "${paths[@]}" "${exclude[@]}")
    # Use the working copies, not the index or HEAD. The archive is also the
    # snapshot used by pkgver() and package(), so a rebuild cannot mix inputs.
    git ls-files -z --cached --others --exclude-standard -- "${paths[@]}" "${exclude[@]}" |
        LC_ALL=C sort -zu |
        while IFS= read -r -d '' file; do
            if [[ -f $file || -L $file ]]; then printf '%s\0' "$file"; fi
        done |
        tar --create --file="$srcdir/payload.tar" --null --no-recursion \
            --mtime=@0 --owner=0 --group=0 --numeric-owner --files-from=-

    if [[ -n $dirty ]]; then
        dirty=$(sha256sum "$srcdir/payload.tar")
        dirty=.d${dirty:0:12}
    fi
    printf 'r%s.g%s%s\n' "$count" "${revision:0:12}" "$dirty" > "$srcdir/pkgver"
    printf '%s\n' "$revision" > "$srcdir/revision"
)

pkgver() {
    cat "$srcdir/pkgver"
}

package() {
    local payload="$pkgdir/usr/share/eclipse"
    install -d "$payload" "$pkgdir/usr/bin" "$pkgdir/usr/share/bash-completion/completions" \
        "$pkgdir/usr/share/licenses/eclipse" "$pkgdir/usr/share/doc/eclipse"
    tar --extract --file="$srcdir/payload.tar" --directory="$payload"
    mv "$payload/bin/eclipse" "$pkgdir/usr/bin/eclipse"
    mv "$payload/completions/eclipse" "$pkgdir/usr/share/bash-completion/completions/eclipse"
    mv "$payload/LICENSE" "$pkgdir/usr/share/licenses/eclipse/LICENSE"
    mv "$payload/README.md" "$pkgdir/usr/share/doc/eclipse/README.md"
    rmdir "$payload/bin" "$payload/completions"
    chmod 755 "$payload/setup" "$pkgdir/usr/bin/eclipse"
    chmod 644 "$pkgdir/usr/share/bash-completion/completions/eclipse" \
        "$pkgdir/usr/share/licenses/eclipse/LICENSE" "$pkgdir/usr/share/doc/eclipse/README.md"
    printf '%s-%s\n' "$pkgver" "$pkgrel" > "$payload/version"
    install -m644 "$srcdir/revision" "$payload/revision"
}
