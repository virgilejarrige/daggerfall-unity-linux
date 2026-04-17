#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_dir="$script_dir/daggerfall-unity"

export TERM="${TERM:-xterm-256color}"

if [[ ! -x "$app_dir/DaggerfallUnity.x86_64" ]]; then
	printf 'Daggerfall Unity is not installed in %s.\n' "$app_dir" >&2
	printf 'Run ./install.sh --force "$(pwd)" from %s to populate this portable directory.\n' "$script_dir" >&2
	exit 1
fi

cd "$app_dir"
exec "$app_dir/DaggerfallUnity.x86_64" "$@"