# ngspice_mirror

Relocatable prebuilt **ngspice** binaries for the platforms that have **no**
upstream or conda-forge build, so [PyTestLab](https://github.com/labiium/pytestlab)'s
circuit lane (`pytestlab.sim.circuit`) can install ngspice on locked-down
machines **without a system package manager or root**.

Provides bundles that nothing else does:

- `linux-aarch64` (64-bit ARM)
- `linux-armv7` (32-bit ARM / armhf)

For every other platform PyTestLab uses conda-forge (Windows, Linux x86_64,
macOS Intel) or Homebrew (Apple Silicon) — this mirror only fills the ARM-Linux
gap.

## What a bundle is

Each release attaches, per platform:

- `ngspice-<platform>.tar.gz` — a relocatable bundle containing the `ngspice`
  binary plus its non-glibc shared libraries, with an `$ORIGIN`-relative rpath
  so it runs from any directory (e.g. `~/.pytestlab/ngspice/`).
- `ngspice-<platform>.tar.gz.sha256` — checksum for verification.

The stable download URL is the GitHub "latest release" redirect, e.g.:

```
https://github.com/labiium/ngspice_mirror/releases/latest/download/ngspice-linux-aarch64.tar.gz
```

## How they are built

Rather than compiling from source, the CI **repackages Debian's official
ngspice build** for each ARM target (native `arm64` runner; `armv7` under QEMU),
collecting the binary and its shared-library closure into the relocatable
bundle. See [`.github/workflows/build.yml`](.github/workflows/build.yml) and
[`scripts/bundle.sh`](scripts/bundle.sh).
