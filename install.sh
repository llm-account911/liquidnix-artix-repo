#!/usr/bin/env bash
# LiquidNix for Artix Linux (dinit)
set -euo pipefail
repository=${LIQUIDNIX_REPOSITORY:-https://github.com/LiquidNix/liquidnix}

main() {
    local version=${LIQUIDNIX_VERSION:-} dir
    command -v pacman >/dev/null || { echo "Needs Artix Linux (pacman)." >&2; exit 1; }
    command -v dinit >/dev/null || command -v sv >/dev/null || { echo "Needs Artix with dinit." >&2; exit 1; }
    [[ -n $version ]] || version=$(curl -fsSL --retry 2 --max-time 30 "$repository/info/refs?service=git-upload-pack" | tr -d '\0' | grep -aoE 'refs/tags/v[0-9]+(\.[0-9]+)+$' | sed 's|.*/v||' | sort -V | tail -1)
    [[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Could not determine version." >&2; exit 1; }
    dir=${XDG_CACHE_HOME:-$HOME/.cache}/liquidnix/release-$version
    if [[ ! -s $dir/liquidnix-$version.tar.gz ]]; then
        echo "Fetching LiquidNix $version"
        rm -rf "${dir:?}"; mkdir -p "$dir/liquidnix"
        curl -fL --retry 3 -o "$dir/source.tar.gz" "$repository/archive/refs/tags/v$version.tar.gz"
        tar -xzf "$dir/source.tar.gz" -C "$dir/liquidnix" --strip-components=1
        [[ -s $dir/liquidnix/installer/liquidnix ]] || { echo "Download incomplete." >&2; exit 1; }
        echo "$version" > "$dir/liquidnix/version"
        tar -C "$dir" -czf "$dir/part" liquidnix; mv "$dir/part" "$dir/liquidnix-$version.tar.gz"
        rm -rf "${dir:?}/liquidnix" "$dir/source.tar.gz"
    fi
    mkdir -p "$dir/installer"; tar -xzf "$dir/liquidnix-$version.tar.gz" -C "$dir/installer" --strip-components=2 liquidnix/installer
    local what=install
    ! pacman -Qq liquidnix >/dev/null 2>&1 || what=update
    [[ -t 0 ]] || { : < /dev/tty; } 2>/dev/null && exec < /dev/tty
    exec bash "$dir/installer/liquidnix" "$what" --from "$dir/liquidnix-$version.tar.gz" "$@"
}
main "$@"
