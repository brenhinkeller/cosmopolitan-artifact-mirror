# Cosmopolitan-artifact-mirror
A repackaging of the [Cosmopolitan](https://github.com/jart/cosmopolitan) toolchain ([`cosmocc`](https://cosmo.zip/pub/cosmocc/)) for use with the Julia [Artifacts](https://docs.julialang.org/en/v1/stdlib/Artifacts/) system (which needs `.tar.gz` archives, while Cosmopolitan publishes `.zip` files). The archive is a subset of a release, not the whole of it (see below).

## Archives

`archives/cosmocc-minimal-5.1.0.tar.gz` is the part of [`cosmocc` 5.1.0](https://cosmo.zip/pub/cosmocc/cosmocc-5.1.0.zip) that is needed to link objects into a fat executable that runs on x86-64 and AArch64. It is used by `compile_cosmopolitan` of [StaticCompiler.jl](https://github.com/tshort/StaticCompiler.jl).

### What is in it

The full `cosmocc` release is 444 MB (1.3 GB unpacked), most of it compilers, headers, libc++ and variants of the libraries that linking objects does not require. `scripts/make-cosmocc-minimal.sh` makes the archive from the release (it checks the SHA-256 of the release that it downloads), and copies, without changing them:

* `bin/`: `apelink`, `fixupobj`, the APE loaders (`ape-x86_64.elf`, `ape-arm64.elf`, `ape-aarch64.elf`, `ape-m1.c`) and the driver of GCC for each architecture (`<arch>-linux-cosmo-gcc`)
* `libexec/gcc/<arch>-linux-cosmo/16.2.0/`: `collect2`, `ld` and `ld.bfd`, which the driver runs
* `<arch>-linux-cosmo/lib/` and `<arch>-linux-cosmo/lib/tiny/` (the libraries of `-mtiny`): `crt.o`, `crtfastmath.o`, `libcosmo.a`, and `ape.o` and `ape.lds` (x86-64) or `aarch64.lds` (AArch64)
* the `LICENSE.gpl*` and `LICENSE.lgpl*` files and the `README.md` of the release, and `MIRROR.txt` (the version and the checksum of the release)

The links of the release (`ld.bfd`, `ape-aarch64.elf`, and the files of `lib/tiny` that are links to those of `lib`) are copies, so that the archive extracts on Windows. The other variants of the libraries (`-mdbg`, `-msysv`, `-moptlinux`, `-mtinylinux`) are not in it.

### Licenses

The programs that are made with Cosmopolitan carry the notices of its permissive licenses (ISC, MIT, BSD), which Cosmopolitan embeds in them itself. 

`LICENSE.txt` of this repository is the ISC license of Cosmopolitan Libc; we release our own `scripts/` under this license as well for simplicity. 
This applies to the included Cosmopolitan libc of each archive. 

However, other parts of the archive are under different licenses, as they are in official Cosmopolitan releases.
In particular, the `ld` of GNU binutils, and the included GCC driver are free software under the GPL, as the `LICENSE.gpl*` and `LICENSE.lgpl*` files in the archive note. 
We mirror them here as the binaries from the Cosmopolitan release, unmodified. 
The source of these tools is that of GNU binutils and of GCC (with Cosmopolitan's patches, <https://github.com/jart/gcc/tree/portcosmo-16.2>), and the release is built by <https://github.com/jart/superconfigure>.