# Daggerfall Portable Directory

This repository is designed to be publishable on GitHub while still being able
to recreate a fully working local portable Daggerfall setup on Debian-based
Linux.

The scripts and documentation are tracked. The game runtime, classic game files,
and cached archives are intentionally left untracked.

## Contents

- `install.sh`: installs the same portable Daggerfall layout somewhere else.
- `launch-daggerfall-unity.sh`: launcher for this portable directory.
- `Daggerfall Unity.desktop`: portable desktop file stored inside this directory.
- `.gitignore`: excludes local binaries, game assets, and archive caches from Git.
- `LICENSE`: license for the repository scripts and documentation.
- `THIRD_PARTY.md`: upstream/license notes for Daggerfall Unity and classic game assets.

## GitHub-Safe Layout

Tracked files:

- `README.md`
- `LICENSE`
- `THIRD_PARTY.md`
- `install.sh`
- `launch-daggerfall-unity.sh`
- `Daggerfall Unity.desktop`
- `payload/.gitkeep`

Ignored local files and directories:

- `daggerfall-unity/`
- `daggerfall-gamefiles/`
- `payload/*.zip`

## Current Layout

```text
daggerfall/
├── Daggerfall Unity.desktop
├── README.md
├── daggerfall-gamefiles/
├── daggerfall-unity/
├── install.sh
├── launch-daggerfall-unity.sh
└── payload/
```

Once installed, the internal link from `daggerfall-unity/.../GameFiles/arena2`
to `daggerfall-gamefiles/arena2` is relative, so you can move the whole
`daggerfall` directory elsewhere and keep the local installation working.

## Launch

```bash
cd /path/to/daggerfall
./launch-daggerfall-unity.sh
```

You can also try double-clicking `Daggerfall Unity.desktop` from inside this
directory on desktops that allow launching local `.desktop` files.

If `daggerfall-unity/` is not installed yet, the launcher script tells you to
run the installer first.

## Install

```bash
cd /path/to/daggerfall
./install.sh
```

To replace an existing installation:

```bash
./install.sh --force
```

To install somewhere else:

```bash
./install.sh --force "$HOME/Games/daggerfall"
```

To turn a cloned Git repository directly into a working portable folder in
place:

```bash
./install.sh --force "$(pwd)"
```

## Result

The installer creates:

- a single portable root directory containing Daggerfall Unity and the classic game files,
- a launcher script named `launch-daggerfall-unity.sh`,
- a portable desktop file named `Daggerfall Unity.desktop` inside the install root,
- an application menu shortcut in `~/.local/share/applications/`,
- a desktop shortcut in the XDG desktop directory when available.

The installed launcher sets `TERM=xterm-256color` automatically and keeps
Daggerfall Unity settings inside the installation directory by creating
`Portable.txt`.

If `payload/dfu_linux_64bit-v1.1.1.zip` or `payload/DaggerfallGameFiles.zip`
are missing, `install.sh` downloads them from the official upstream locations
and stores them locally as an ignored cache.

## Publishing Notes

- Daggerfall Unity upstream is MIT-licensed.
- Classic Daggerfall game assets are not covered by this repository's license.
- Do not commit `daggerfall-unity/`, `daggerfall-gamefiles/`, or cached zip
	files in `payload/`.
- See `THIRD_PARTY.md` for upstream references.

The external application-menu and desktop shortcuts use absolute paths for the current machine. If you move the portable directory elsewhere, re-run `./install.sh --force <new-path>` or update those shortcuts.