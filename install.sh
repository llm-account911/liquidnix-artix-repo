#!/usr/bin/env bash
# LiquidNix for Artix Linux (dinit). Fetches the newest version and starts its installer.
#   ./install.sh [--dry-run] [--yes] ...
set -euo pipefail
repository=${LIQUIDNIX_REPOSITORY:-https://github.com/LiquidNix/liquidnix}
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

main() {
    local version=${LIQUIDNIX_VERSION:-} dir what=install ported path
    command -v pacman > /dev/null || { echo "LiquidNix needs Artix Linux (or Arch with pacman)." >&2; exit 1; }
    command -v dinitctl > /dev/null || { echo "LiquidNix needs Artix with dinitctl." >&2; exit 1; }
    [[ -n $version ]] || version=$(curl -fsSL --retry 2 --max-time 30 "$repository/info/refs?service=git-upload-pack" | tr -d '\0' | grep -aoE 'refs/tags/v[0-9]+(\.[0-9]+)+$' | sed 's|.*/v||' | sort -V | tail -1) ||
        { echo "The versions could not be looked up at $repository. Is the internet there?" >&2; exit 1; }
    [[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "This is not a version: $version" >&2; exit 1; }
    dir=${XDG_CACHE_HOME:-$HOME/.cache}/liquidnix/release-$version
    ported=$dir/.artix-port
    if [[ ! -s $dir/liquidnix-$version.tar.gz || ! -e $ported ]]; then
        echo "Fetching LiquidNix $version"
        rm -rf "${dir:?}"; mkdir -p "$dir/liquidnix"
        curl -fL --retry 3 -o "$dir/source.tar.gz" "$repository/archive/refs/tags/v$version.tar.gz"
        tar -xzf "$dir/source.tar.gz" -C "$dir/liquidnix" --strip-components=1
        [[ -s $dir/liquidnix/installer/liquidnix ]] || { echo "The download is not complete. Nothing was started." >&2; exit 1; }
        for path in hyprland dinit installer tools; do
            [[ -e $here/$path ]] || { echo "Ported source is missing: $here/$path" >&2; exit 1; }
            rm -rf "$dir/liquidnix/$path"
            cp -a "$here/$path" "$dir/liquidnix/$path"
        done
        touch "$ported"
        echo "$version" > "$dir/liquidnix/version"
        tar -C "$dir" -czf "$dir/part" liquidnix; mv "$dir/part" "$dir/liquidnix-$version.tar.gz"
        rm -rf "${dir:?}/liquidnix" "$dir/source.tar.gz"
    fi
    mkdir -p "$dir/installer"; tar -xzf "$dir/liquidnix-$version.tar.gz" -C "$dir/installer" --strip-components=2 liquidnix/installer
    ! pacman -Qq liquidnix > /dev/null 2>&1 || what=update
    if [[ ! -t 0 ]] && { : < /dev/tty; } 2> /dev/null; then exec < /dev/tty; fi
    exec bash "$dir/installer/liquidnix" "$what" --from "$dir/liquidnix-$version.tar.gz" "$@"
}
main "$@"
