#!/usr/bin/env bash
# Repackage an apt-installed ngspice into a relocatable bundle.
#
#   bundle.sh <platform-tag> <out-dir>
#
# Produces <out-dir>/ngspice-<platform-tag>.tar.gz (+ .sha256): the ngspice
# binary plus its non-glibc shared libraries, with an $ORIGIN-relative rpath so
# it runs from any directory without a system package manager or root.
set -euo pipefail

PLATFORM="${1:?usage: bundle.sh <platform-tag> <out-dir>}"
OUT="${2:?usage: bundle.sh <platform-tag> <out-dir>}"

BIN="$(command -v ngspice)"
echo "ngspice binary: $BIN"
ngspice -v 2>&1 | head -2 || true

STAGE="$(mktemp -d)/ngspice"
mkdir -p "$STAGE/bin" "$STAGE/lib"
cp -L "$BIN" "$STAGE/bin/ngspice"

# Copy the shared-library closure, excluding the C runtime / loader (provided by
# the target system's glibc).
ldd "$BIN" | awk '/=> \//{print $3}' | while read -r lib; do
  case "$lib" in
    */ld-*.so*|*/libc.so*|*/libm.so*|*/libpthread.so*|*/libdl.so*|*/librt.so*|*/libresolv.so*)
      continue ;;
  esac
  cp -Lv "$lib" "$STAGE/lib/" || true
done

# ngspice XSPICE code models + default init, if present (needed by some sims).
for d in /usr/lib/ngspice /usr/share/ngspice /usr/lib/*/ngspice; do
  [ -d "$d" ] && cp -a "$d" "$STAGE/lib/ngspice" && break
done

# Make the binary find the bundled libraries relative to itself.
patchelf --set-rpath '$ORIGIN/../lib' "$STAGE/bin/ngspice"

mkdir -p "$OUT"
TARBALL="$OUT/ngspice-${PLATFORM}.tar.gz"
tar -C "$(dirname "$STAGE")" -czf "$TARBALL" ngspice
( cd "$OUT" && sha256sum "ngspice-${PLATFORM}.tar.gz" > "ngspice-${PLATFORM}.tar.gz.sha256" )

echo "=== built $TARBALL ==="
# sed (not head) reads all input, so tar never hits SIGPIPE under pipefail.
tar -tzf "$TARBALL" | sed -n '1,20p'
cat "$OUT/ngspice-${PLATFORM}.tar.gz.sha256"
