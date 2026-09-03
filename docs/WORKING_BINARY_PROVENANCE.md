# Working binary provenance

This document records what has been verified directly from the known-working Miyoo package binary.

## Known-working runner

SHA256:

```text
3517995f0223210b08184797c6f11badc5ff777ff0a1ef695bfb2688cf87d343  butterscotch
```

The binary is an ARM32 GNU/Linux executable and contains debug information.

## Verified runtime/source markers in the binary

The following strings are present in the known-working runner:

```text
V36DPAD: duplicate gamepad dpad pressed path suppressed; keyboard arrows remain active
V34LASER: bbox fallback target=%d hit=%u
V381LASER: nearest full-beam caller=%s target=%d old=%d new=%d t=%.4f line=(%.2f,%.2f)->(%.2f,%.2f)
V37BORDER: large black GUI fill centre punched for application_surface
V37BORDER: large opaque-black GUI centre moved behind application_surface
```

The `V381LASER` marker proves that this binary is not identical to the recovered V38 bootstrap currently stored under `build/`. It contains a later laser-specific change.

## V38.1 laser behavior recovered from the binary

Reverse inspection of the ARM code places the additional logic inside `builtin_collision_line` in `src/vm_builtins.c`.

The extra path is Downwell-specific and only activates for a caller name containing `Laser`. It performs a second target-instance scan and chooses the nearest valid hit along the complete requested collision line rather than accepting an unsuitable first/partial hit.

The code uses the line endpoints, instance bounding geometry and a segment-vs-rectangle clipping calculation to derive a normalized hit position `t`, keeps the nearest candidate, and logs the old and replacement instance IDs through the `V381LASER` marker.

This explains the marker text:

```text
nearest full-beam ... old=%d new=%d t=%.4f
```

## Release status

Do **not** claim that the recovered V38 bootstrap is byte-for-byte corresponding source for the known-working binary above. The working runner contains the later V38.1 laser path.

Until the exact V38.1 source patch/build input is recovered or reproduced and verified, the known-working binary should be treated as a preserved test binary rather than a source-verified release binary.
