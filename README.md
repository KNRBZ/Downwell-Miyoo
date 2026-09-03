# Downwell for Miyoo Mini / Miyoo Mini Plus

Unofficial community port of **Downwell** for the Miyoo Mini and Miyoo Mini Plus running OnionOS.

## Status

The latest fully recovered build script is **V38**. The original V38 bootstrap was recovered from the development project and reconstructs the historical Downwell patch chain used for the ARM32 Butterscotch runner.

A known-working hardware binary has also been preserved and inspected. Its SHA256 is:

```text
3517995f0223210b08184797c6f11badc5ff777ff0a1ef695bfb2688cf87d343
```

That working binary contains an additional `V381LASER` marker and is therefore a later **V38.1-style laser test build**, not byte-for-byte the recovered V38 build. See [`docs/WORKING_BINARY_PROVENANCE.md`](docs/WORKING_BINARY_PROVENANCE.md) for the verified details.

The recovered chain starts from the historical `Knorrbus/flappy-multiplayer` branch `downwell-miyoo-v30` and reconstructs the byte-verified V22 builder, V23-V32 deltas, and the later V34/V36/V37/V38 fixes.

The recovered 1462-line V38 bootstrap is archived losslessly under [`build/v38_parts/`](build/v38_parts/). Run [`build/RECONSTRUCT_V38.ps1`](build/RECONSTRUCT_V38.ps1) to recreate `build/BUILD_DOWNWELL_V38_BOOTSTRAP.ps1`. The reconstruction verifies both the line count and SHA256.

The commercial Downwell game data is **not** part of this repository.

## V38 highlights

- Miyoo Mini / Miyoo Mini Plus ARM32 runner
- Downwell-specific collision fixes
- raw enemy rendering workaround
- D-pad single-step menu fix
- software-renderer tint/fill optimizations
- HUD shader-state fixes
- background/border layering fixes
- result/death-screen CPU shader performance fix
- isolated temporary source tree for reproducible local builds

## Working V38.1-style binary

Reverse inspection confirms that the later working binary adds laser-specific logic inside `builtin_collision_line`. For Downwell Laser callers it searches the complete collision beam and prefers the nearest valid hit along the line. The exact original V38.1 patch source has not yet been recovered, so this binary is not currently presented as a source-verified release binary.

See [`docs/SOURCE_PROVENANCE.md`](docs/SOURCE_PROVENANCE.md), [`docs/WORKING_BINARY_PROVENANCE.md`](docs/WORKING_BINARY_PROVENANCE.md), and [`docs/BUILDING.md`](docs/BUILDING.md).

## Installation

The port expects a legally obtained Downwell installation. Proprietary game files such as `data.win`, audio files and other commercial assets are not distributed here.

The OnionOS launcher files are under [`port/`](port/).

## Project layout

```text
build/                  recovered V38 bootstrap source and reconstruction script
port/                   OnionOS launcher/configuration files
docs/                   build, source and provenance documentation
README.md                project overview
THIRD_PARTY_NOTICES.md   third-party attribution/licensing notes
```

## Upstream

The runner is derived from the open-source **Butterscotch** project. The recovered builder identifies the historical Miyoo/Onion source line and applies the Downwell-specific changes on top of it. Butterscotch is licensed under the GNU Affero General Public License v3.0; upstream copyright and license terms remain in force.

## Disclaimer

Downwell is the property of its respective copyright holders. This is an unofficial community project and is not affiliated with or endorsed by the Downwell developers or publisher.

No Downwell proprietary game data is included.