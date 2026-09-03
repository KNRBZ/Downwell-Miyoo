# Source provenance

This document records the recovered provenance of the Downwell-Miyoo V38 runner.

## Historical project state

The recovered V38 bootstrap clones:

- repository: `Knorrbus/flappy-multiplayer`
- branch: `downwell-miyoo-v30`
- branch commit observed during recovery: `69e16f61bbab94412d9ba653ebe5faf03214c72d`

That branch contains the historical encoded builder/delta material used by the later bootstrap.

## Upstream runner

The underlying runner is derived from Butterscotch. Historical project notes identify the Onion/Miyoo source line from `cobaltgit/Butterscotch` (`onion-v2`). Butterscotch is distributed under GNU AGPL v3.0.

## Recovered Downwell chain

V38 is cumulative. It reconstructs the byte-verified V22 builder and then applies the known V23-V32 deltas before the later fixes.

### V34

- raw `Renderer_drawSelf` path for the Downwell enemy hierarchy
- GUI/death-screen shader neutralization
- `collision_line` bounding-box fallback used for the Downwell laser/destructible-block path

### V36

- suppress duplicate GameMaker D-pad pressed edge while keeping keyboard-arrow input
- exact black/red/white software-renderer tint fast path
- opaque horizontal fill fast path

### V37/V38

- preserve the real Downwell HUD/GEM-HIGH draw path
- reset leaked gameplay shader state on entry to Downwell HUD helpers
- suppress inappropriate palette shader activation in HUD/result contexts
- keep large rmMain GUI backgrounds in the side-panel/background area instead of covering gameplay
- handle rotated large background sprites
- bypass the expensive CPU palette shader in rmResult (room 16 in the captured hardware logs)
- isolate each build source tree to prevent stale temporary source trees from contaminating patch discovery

## Recovered verification markers

The V38 bootstrap verifies that the assembled source/build chain contains markers for V23, V24, V34, V36, V37 and V38 before compilation.

Known integrity values recovered with the builder:

```text
V22 builder SHA256:
38321811b03ea0eed19872775368db03d43931b7e19d9173f558978c1697d7cc

V23/V24 delta SHA256:
da7cd10defa61017f57b3c7df98cc0d8054d51b4501d6d4aaee885da9b370799
```

## What is not source

`data.win`, Downwell audio, graphics and other proprietary game assets are not part of the open-source runner and must not be committed here.

## Verification limitation

V38 is the latest recovered development state. A rebuilt V38 binary should still be compared by SHA256 with the exact hardware-tested binary before claiming byte-for-byte identity with a previously distributed test build.