# Building Downwell-Miyoo

## Current status

The exact Butterscotch source revision and local modifications used to build the working Miyoo binary are still being reconstructed.

Because of that, this document is currently a placeholder for the reproducible build process rather than a claim that the repository can already reproduce the working binary byte-for-byte.

## Target

- Miyoo Mini / Miyoo Mini Plus
- OnionOS
- ARM 32-bit userspace
- SDL 1.2 based runner setup

## Planned build documentation

Once the matching source revision has been identified, this document will contain:

1. Required toolchain / Docker image
2. Exact upstream source revision
3. Downwell-specific patches
4. Build commands
5. Expected output files
6. Installation layout on the SD card
7. Verification steps on Miyoo hardware

## Game data

The build process must not bundle commercial Downwell game assets. A legitimate user-supplied copy of the required game data will be needed at runtime.

## Reproducibility note

Until the exact source and patches for the currently working `butterscotch` binary have been recovered, do not publish that binary as though this repository already contains its complete corresponding source.