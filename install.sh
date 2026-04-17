#!/usr/bin/env bash
set -euo pipefail

dfu_release_url="https://github.com/Interkarma/daggerfall-unity/releases/download/v1.1.1-cve-2025/dfu_linux_64bit-v1.1.1.zip"
gamefiles_drive_id="0B0i8ZocaUWLGWHc1WlF3dHNUNTQ"

usage() {
    cat <<'EOF'
Usage: ./install.sh [--force] [target_directory]

Install Daggerfall Unity, the classic game files, and a portable launcher into
a single directory on Debian/Linux.

If the required archives are not already present in `payload/`, this script
downloads them from the official upstream sources.

Arguments:
  --force            Replace an existing installation at target_directory.
  target_directory   Installation root.
                     Default: $HOME/Games/daggerfall
EOF
}

force=0
target_root="${HOME}/Games/daggerfall"

for argument in "$@"; do
    case "$argument" in
        --force)
            force=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            target_root="$argument"
            ;;
    esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
payload_dir="$script_dir/payload"
dfu_zip="$payload_dir/dfu_linux_64bit-v1.1.1.zip"
gamefiles_zip="$payload_dir/DaggerfallGameFiles.zip"

app_dir="$target_root/daggerfall-unity"
gamefiles_dir="$target_root/daggerfall-gamefiles"
launcher_path="$target_root/launch-daggerfall-unity.sh"
portable_desktop_path="$target_root/Daggerfall Unity.desktop"
menu_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
menu_entry="$menu_dir/daggerfall-unity.desktop"
desktop_dir="${XDG_DESKTOP_DIR:-}"

if [[ -z "$desktop_dir" ]]; then
    if command -v xdg-user-dir >/dev/null 2>&1; then
        desktop_dir="$(xdg-user-dir DESKTOP)"
    else
        desktop_dir="$HOME/Desktop"
    fi
fi

desktop_entry="$desktop_dir/Daggerfall Unity.desktop"
icon_path="$app_dir/DaggerfallUnity_Data/Resources/UnityPlayer.png"
arena_link_target="../../../../daggerfall-gamefiles/arena2"

have_command() {
    command -v "$1" >/dev/null 2>&1
}

download_file() {
    local url="$1"
    local output="$2"

    if have_command curl; then
        curl -L --fail --silent --show-error -o "$output" "$url"
        return
    fi

    if have_command wget; then
        wget -q -O "$output" "$url"
        return
    fi

    printf 'Missing dependency: curl or wget\n' >&2
    exit 1
}

download_gamefiles_archive() {
    local warning_html
    local tmp_zip
    local confirm_token
    local uuid
    local download_url

    mkdir -p "$payload_dir"

    if [[ -f "$gamefiles_zip" ]] && unzip -tqq "$gamefiles_zip" >/dev/null 2>&1; then
        return
    fi

    warning_html="$(mktemp "$payload_dir/gamefiles-warning.XXXXXX")"
    tmp_zip="$(mktemp "$payload_dir/gamefiles-download.XXXXXX")"

    download_file "https://drive.google.com/uc?export=download&id=$gamefiles_drive_id" "$warning_html"

    if unzip -tqq "$warning_html" >/dev/null 2>&1; then
        mv "$warning_html" "$gamefiles_zip"
        rm -f "$tmp_zip"
        return
    fi

    confirm_token="$(tr '\r' '\n' < "$warning_html" | sed -n 's/.*confirm=\([0-9A-Za-z_-][0-9A-Za-z_-]*\).*/\1/p' | head -n 1)"
    uuid="$(tr '\r' '\n' < "$warning_html" | sed -n 's/.*uuid=\([0-9A-Za-z-][0-9A-Za-z-]*\).*/\1/p' | head -n 1)"
    download_url="https://drive.usercontent.google.com/download?id=$gamefiles_drive_id&export=download&confirm=${confirm_token:-t}"

    if [[ -n "$uuid" ]]; then
        download_url+="&uuid=$uuid"
    fi

    download_file "$download_url" "$tmp_zip"

    if ! unzip -tqq "$tmp_zip" >/dev/null 2>&1; then
        rm -f "$warning_html" "$tmp_zip"
        printf 'Could not download DaggerfallGameFiles.zip automatically.\n' >&2
        printf 'Fetch it from the official Daggerfall Unity installation guide and place it in %s\n' "$payload_dir" >&2
        exit 1
    fi

    mv "$tmp_zip" "$gamefiles_zip"
    rm -f "$warning_html"
}

download_dfu_archive() {
    local tmp_zip

    mkdir -p "$payload_dir"

    if [[ -f "$dfu_zip" ]] && unzip -tqq "$dfu_zip" >/dev/null 2>&1; then
        return
    fi

    tmp_zip="$(mktemp "$payload_dir/dfu-download.XXXXXX")"
    download_file "$dfu_release_url" "$tmp_zip"

    if ! unzip -tqq "$tmp_zip" >/dev/null 2>&1; then
        rm -f "$tmp_zip"
        printf 'Downloaded Daggerfall Unity archive is invalid: %s\n' "$dfu_release_url" >&2
        exit 1
    fi

    mv "$tmp_zip" "$dfu_zip"
}

for dependency in unzip; do
    if ! have_command "$dependency"; then
        printf 'Missing dependency: %s\n' "$dependency" >&2
        exit 1
    fi
done

download_dfu_archive
download_gamefiles_archive

if [[ -e "$target_root" && $force -ne 1 ]]; then
    printf 'Target already exists: %s\n' "$target_root" >&2
    printf 'Re-run with --force to replace this installation.\n' >&2
    exit 1
fi

if [[ $force -eq 1 ]]; then
    rm -rf "$app_dir" "$gamefiles_dir" "$launcher_path" "$portable_desktop_path"
fi

mkdir -p "$target_root"
rm -rf "$app_dir" "$gamefiles_dir"
mkdir -p "$app_dir" "$gamefiles_dir"

unzip -q "$dfu_zip" -d "$app_dir"
unzip -q "$gamefiles_zip" -d "$gamefiles_dir"

mkdir -p "$app_dir/DaggerfallUnity_Data/StreamingAssets/GameFiles"
rm -f "$app_dir/DaggerfallUnity_Data/StreamingAssets/GameFiles/arena2"
ln -s "$arena_link_target" "$app_dir/DaggerfallUnity_Data/StreamingAssets/GameFiles/arena2"
:
> "$app_dir/Portable.txt"

cat > "$launcher_path" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_dir="$script_dir/daggerfall-unity"

export TERM="${TERM:-xterm-256color}"

cd "$app_dir"
exec "$app_dir/DaggerfallUnity.x86_64" "$@"
EOF
chmod +x "$launcher_path"

cat > "$portable_desktop_path" <<'EOF'
[Desktop Entry]
Type=Application
Version=1.0
Name=Daggerfall Unity
Comment=Launch Daggerfall Unity from this portable folder
Exec=sh -c 'desktop_file="$1"; cd "$(dirname "$desktop_file")" && ./launch-daggerfall-unity.sh' sh %k
Icon=daggerfall-unity/DaggerfallUnity_Data/Resources/UnityPlayer.png
Terminal=false
Categories=Game;RolePlaying;
StartupNotify=true
EOF
chmod +x "$portable_desktop_path"

mkdir -p "$menu_dir"

cat > "$menu_entry" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Daggerfall Unity
Comment=Launch Daggerfall Unity
Exec=$launcher_path
Path=$app_dir
Icon=$icon_path
Terminal=false
Categories=Game;RolePlaying;
StartupNotify=true
EOF

if [[ -d "$desktop_dir" ]]; then
    cat > "$desktop_entry" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Daggerfall Unity
Comment=Launch Daggerfall Unity
Exec=$launcher_path
Path=$app_dir
Icon=$icon_path
Terminal=false
Categories=Game;RolePlaying;
StartupNotify=true
EOF
    chmod +x "$desktop_entry"
    if command -v gio >/dev/null 2>&1; then
        gio set "$desktop_entry" metadata::trusted true >/dev/null 2>&1 || true
    fi
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$menu_dir" >/dev/null 2>&1 || true
fi

if [[ ! -e "$app_dir/DaggerfallUnity_Data/StreamingAssets/GameFiles/arena2" ]]; then
    printf 'Game files link is broken after install.\n' >&2
    exit 1
fi

printf 'Installed Daggerfall Unity to %s\n' "$target_root"
printf 'Launcher script: %s\n' "$launcher_path"
printf 'Portable desktop file: %s\n' "$portable_desktop_path"
printf 'Menu shortcut: %s\n' "$menu_entry"
if [[ -d "$desktop_dir" ]]; then
    printf 'Desktop shortcut: %s\n' "$desktop_entry"
fi