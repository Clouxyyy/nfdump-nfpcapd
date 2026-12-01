#!/usr/bin/env bash
# Build nfdump with nfpcapd into ./prefix (no root required).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="$HERE/prefix/nfdump"
VER="${NFDUMP_VER:-1.7.10}"
SRC="$HERE/src/nfdump"

mkdir -p "$HERE/src" "$PREFIX"
if [ ! -d "$SRC" ]; then
    git clone --depth 1 --branch "v$VER" https://github.com/phaag/nfdump "$SRC"
fi

cd "$SRC"
[ -x ./configure ] || ./autogen.sh
./configure --prefix="$PREFIX" \
    --enable-nfpcapd --enable-nfprofile --enable-nftrack --enable-sflow
make -j"$(nproc)"
make install

echo
echo "installed:"
"$PREFIX/bin/nfpcapd" -V
echo
echo "build.sh will find it automatically at $PREFIX/bin"
