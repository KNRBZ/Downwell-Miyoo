# Building Downwell-Miyoo V38

## Requirements

The recovered V38 bootstrap was designed for Windows and uses:

- Git for Windows
- PowerShell 7 (the bootstrap can prepare a portable PowerShell 7 when needed)
- Docker Desktop
- `aemiii91/miyoomini-toolchain:latest`

## Reconstruct the recovered V38 bootstrap

The recovered 1462-line bootstrap is stored losslessly in six text parts under `build/v38_parts/`.

From the repository root, run:

```powershell
pwsh -File .\build\RECONSTRUCT_V38.ps1
```

This creates:

```text
build/BUILD_DOWNWELL_V38_BOOTSTRAP.ps1
```

The reconstruction script verifies:

```text
lines:  1462
SHA256: c42829bfda88e087a15ac214315091802e661e76adceec8e9b442dc018b88f22
```

A mismatch aborts reconstruction.

## Recovered build chain

V38 clones the historical project state:

```text
repository: Knorrbus/flappy-multiplayer
branch:     downwell-miyoo-v30
commit:     69e16f61bbab94412d9ba653ebe5faf03214c72d
```

It then reconstructs the known source/build chain rather than guessing at a modern Butterscotch revision:

1. reconstruct byte-verified V22 builder
2. verify V22 builder SHA256
3. reconstruct V23-V32 deltas
4. apply the known V22/V24 compatibility hotfix
5. apply V34 enemy/GUI/collision changes
6. apply V36 D-pad and software-renderer fast paths
7. apply V37/V38 HUD, border/background and result-screen changes
8. build the ARM32 runner with the Miyoo Docker toolchain
9. output `butterscotch`, `build.log` and `SHA256.txt`

## Run the V38 build

After reconstruction:

```powershell
pwsh -File .\build\BUILD_DOWNWELL_V38_BOOTSTRAP.ps1
```

The bootstrap can restart itself under PowerShell 7 when necessary.

## Integrity checks in the recovered bootstrap

The V22 builder is required to match:

```text
38321811b03ea0eed19872775368db03d43931b7e19d9173f558978c1697d7cc
```

The recovered V23/V24 delta is required to match:

```text
da7cd10defa61017f57b3c7df98cc0d8054d51b4501d6d4aaee885da9b370799
```

The V38 bootstrap also checks for source markers from the important Downwell patches before compiling.

## Output

A successful historical V38 run creates a `Downwell_V38_Output` directory containing:

```text
butterscotch
build.log
SHA256.txt
README.txt
```

The build does not need proprietary Downwell data to compile the runner. The historical builder creates an empty `data.win` placeholder during packaging.

## Runtime game data

Do not commit or redistribute Downwell's commercial assets. Users must supply their own legally obtained game files.

## Binary verification

Before calling a newly rebuilt runner identical to a previously tested hardware binary, compare SHA256 values. V38 automatically writes the SHA256 of its generated `butterscotch` to `SHA256.txt`.

## Source publication

The runner is derived from Butterscotch and remains subject to its GNU AGPL v3 licensing terms. When distributing a runner binary, make the corresponding source/build material available and retain upstream notices.