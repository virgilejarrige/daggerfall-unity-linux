# Third-Party Components

This repository contains helper scripts and documentation to build a portable
Daggerfall setup. It does not grant redistribution rights for third-party game
assets or binary releases.

## Daggerfall Unity

- Project: Interkarma/daggerfall-unity
- Upstream: https://github.com/Interkarma/daggerfall-unity
- License: MIT
- Status in this repository: not tracked by default; downloaded from the
  official release URL by `install.sh` when missing.

## Classic Daggerfall Game Files

- Origin: classic Daggerfall game assets required by Daggerfall Unity
- Official installation guidance: https://forums.dfworkshop.net/viewtopic.php?f=5&t=2360
- Status in this repository: not tracked by default; optionally downloaded from
  the official/community-recommended source by `install.sh` when missing.

Before publishing this repository, keep `daggerfall-unity/`,
`daggerfall-gamefiles/`, and the cached archives in `payload/` untracked.