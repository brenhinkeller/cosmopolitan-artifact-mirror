#!/bin/sh
# Make `archives/cosmocc-minimal-VERSION.tar.gz` from the release of `cosmocc` that Cosmopolitan publishes (https://cosmo.zip/pub/cosmocc/).
#
# The archive has only what StaticCompiler.jl needs to turn objects that it made into a cosmopolitan executable: the linker of each architecture (with the driver of GCC that runs it), `fixupobj`, `apelink` and the
# loaders that it embeds, and the C library, start files and linker scripts. Nothing is modified, and nothing is a link (so that it extracts on Windows too: the links of the release, `ld.bfd` and `ape-aarch64.elf`,
# are copies, and so are the files that are links in the libraries of `-mtiny`). The compilers, the headers, libc++ and the other variants of the libraries (`-mdbg`, `-msysv`, `-moptlinux`, `-mtinylinux`) are left out: the
# libraries are those of the default, and of `-mtiny` (which makes programs about half the size).
#
# usage: scripts/make-cosmocc-minimal.sh [VERSION] [SHA256 of cosmocc-VERSION.zip]
set -eu

VERSION=${1:-5.1.0}
SHA256=${2:-5b315854a1700760dbb9bd4b0278e924b55cbc368d233cce429c7e6d0ea2ca69} # (of 5.1.0)
GCC=16.2.0 # (the version of GCC in the release: where its `libexec` is)
HERE=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

curl -fsSL -o "$WORK/cosmocc.zip" "https://cosmo.zip/pub/cosmocc/cosmocc-$VERSION.zip"
echo "$SHA256  $WORK/cosmocc.zip" | shasum -a 256 -c -
mkdir "$WORK/full" "$WORK/min"
unzip -q "$WORK/cosmocc.zip" -d "$WORK/full"
S=$WORK/full
M=$WORK/min

mkdir -p "$M/bin"
for f in apelink fixupobj ape-x86_64.elf ape-arm64.elf ape-m1.c x86_64-linux-cosmo-gcc aarch64-linux-cosmo-gcc; do
    cp "$S/bin/$f" "$M/bin/$f"
done
cp "$S/bin/ape-arm64.elf" "$M/bin/ape-aarch64.elf"
for arch in x86_64 aarch64; do
    mkdir -p "$M/libexec/gcc/$arch-linux-cosmo/$GCC"
    for f in collect2 ld; do cp "$S/libexec/gcc/$arch-linux-cosmo/$GCC/$f" "$M/libexec/gcc/$arch-linux-cosmo/$GCC/$f"; done
    cp "$S/libexec/gcc/$arch-linux-cosmo/$GCC/ld" "$M/libexec/gcc/$arch-linux-cosmo/$GCC/ld.bfd"
    # (the libraries of each mode: the start files, the linker script, and the library. `cp -L` follows the links of the release)
    for mode in "" tiny; do
        lib="$arch-linux-cosmo/lib${mode:+/$mode}"
        mkdir -p "$M/$lib"
        for f in crt.o crtfastmath.o libcosmo.a; do cp -L "$S/$lib/$f" "$M/$lib/$f"; done
        if [ "$arch" = x86_64 ]; then
            cp -L "$S/$lib/ape.o" "$S/$lib/ape.lds" "$M/$lib/"
        else
            cp -L "$S/$lib/aarch64.lds" "$M/$lib/"
        fi
    done
done
cp "$S"/LICENSE.* "$S/README.md" "$M/"
printf '%s\n' "cosmocc $VERSION (https://cosmo.zip/pub/cosmocc/cosmocc-$VERSION.zip, sha256 $SHA256)" \
    "A subset of the release, unmodified: see https://github.com/brenhinkeller/cosmopolitan-artifact-mirror (scripts/make-cosmocc-minimal.sh)" > "$M/MIRROR.txt"

mkdir -p "$HERE/archives"
COPYFILE_DISABLE=1 tar -czf "$HERE/archives/cosmocc-minimal-$VERSION.tar.gz" -C "$M" .
echo "archives/cosmocc-minimal-$VERSION.tar.gz"
shasum -a 256 "$HERE/archives/cosmocc-minimal-$VERSION.tar.gz"
