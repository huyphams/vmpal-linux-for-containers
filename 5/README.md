# Linux for containers 5

VMPal for Mac 0.148–0.157 and VMPal for Linux 0.1.26–0.1.28 on Arm64 download this version.
Both archives contain identical copies of `Image` and `root.ext4`. VMPal for Windows 0.1.26–0.1.28
downloads the [x86_64 build for Hyper-V](#linux-for-containers-3-for-pcs).

| File | Bytes | SHA-256 |
|---|---:|---|
| [Mac archive](https://files.vmpal.com/containers/5/vm.aar) | 34,946,188 | `e75a72f394327d8455c4288811eb05df8a42984bbd678b0caa51a8217da49418` |
| [Linux archive](https://files.vmpal.com/containers/linux/aarch64/5/vm.zip) | 49,485,982 | `dde0c65106617a73b1858323bd6a85b58351ac371b2f111c3d7a85ca10e2477f` |
| `Image` | 29,243,904 | `2dfda95422cb547313a14b59386906d9dd8d6c5ea5019ca9eeac57e9a43f5310` |
| `root.ext4` | 1,073,741,824 | `3dc4a2d85296cefed7c204b908d3522e96bb7dfd1d59d56027e9c0022f297f3b` |

## Additional builds

- [Linux for containers 5 for Linux x64](linux-x86_64/README.md) for QEMU and KVM
- [Linux for containers 2 for Windows ARM64](pc-aarch64/2/README.md) for Hyper-V with x86-64 Linux user-mode emulation
- [Linux for containers 1 for Windows ARM64](pc-aarch64/README.md) for Hyper-V

## Source and build instructions

Download the 24 source archives, 6 Go module ZIP files and `SHA256SUMS` from
[release vm-5](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5).
Run `shasum -a 256 -c SHA256SUMS` in the download directory. The same [checksums](SHA256SUMS)
are in this folder, along with [license texts and notices](NOTICES.txt) and [build details](vm.txt).

- **Kernel.** [build-kernel.sh](build-kernel.sh) builds Linux 7.3.11 with GCC 15.2.0 and GNU ld 2.46.
  Use the [kernel source and instructions](https://github.com/huyphams/linux/tree/vmpal-v7.3.11/VMPal)
  for the exact configuration embedded in the kernel. Its SHA-256 is recorded in [vm.txt](vm.txt).
- **Root disk.** [build-root.sh](build-root.sh) starts with the Alpine Linux 3.25.1 minimal root filesystem.
  [packages.tsv](packages.tsv) lists the 45 installed packages, their origins, versions and aports commits.
  [aports](aports/) contains their Alpine build files. [distfiles.tsv](distfiles.tsv) identifies the source files.
  Use these versions when rebuilding, as the Alpine repositories change over time.
- **BusyBox.** The [BusyBox source and build instructions](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13/VMPal)
  cover Alpine's 1.38.0-r13 package. The release includes the sources for the two libraries linked into BusyBox,
  [skalibs 2.16.0.0-r0 and utmps 0.1.3.4-r1](linked.tsv).
- **crun.** Alpine's crun 1.31 links argp-standalone 1.5.0-r1 (LGPL-2.1-or-later), whose source is
  `argp-standalone-1.5.0-r1-source.tar` in [release vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6).
- **Go programs.** Go 1.26.12 built `buildkitd` and `buildctl` from
  [BuildKit v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2).
  [go-modules.tsv](go-modules.tsv) lists modules and hashes for both programs and the build bridge.
  [unpackaged.tsv](unpackaged.tsv) identifies files outside Alpine packages, including VMPal's own
  [agent, vroot and build bridge](../README.md#licenses).

## Linux for containers 3 for PCs

VMPal for Windows 0.1.26–0.1.28 downloads the x86_64 build of version 5 for Hyper-V. Both builds use the same
Linux 7.3.11 sources and all 45 Alpine Linux 3.25.1 packages in [packages.tsv](packages.tsv), with matching
versions and aports commits.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/pc/x86_64/3/vm.zip) | 53,526,166 | `53be8e11bfc71b144028cbff0146bd515b4aedb95e65855906fc105713f3f31b` |
| `vmlinuz` | 12,026,880 | `25aa8009d467a90346fd77b3649dbaf254a30da72b8066abbdd0e2d7d13f47fc` |
| `root.vhd` | 213,910,016 | `8f8531fdd8ff52841237d3537044d0d7d429e83e91092962885d733a75ef2c33` |

The PC build uses `TARGET=pc ARCH=x86_64` for [build-kernel.sh](build-kernel.sh) and [build-root.sh](build-root.sh).

- The kernel was cross-compiled with Ubuntu's `x86_64-linux-gnu-gcc` 15.2.0 and GNU ld 2.46. The embedded
  configuration matches [VMPal/config-pc-x86_64](https://github.com/huyphams/linux/blob/vmpal-v7.3.11/VMPal/config-pc-x86_64).
- The root disk contains an ext4 filesystem in a fixed-size VHD. The three BusyBox binaries match the SHA-256
  hashes in [the x86_64 BusyBox build instructions](https://github.com/huyphams/busybox/blob/vmpal-1.38.0-r13/VMPal/README.md).
- Go 1.26.12 built `buildkitd`, `buildctl` and the build bridge for `linux/amd64`. They use the modules in
  [go-modules.tsv](go-modules.tsv). On amd64, `buildkitd` also links
  [github.com/tonistiigi/go-archvariant v1.0.0](https://proxy.golang.org/github.com/tonistiigi/go-archvariant/@v/v1.0.0.zip)
  (MIT, `h1:5LC1eDWiBNflnTF1prCiX09yfNHIxDC/aukdhCdTyb0=`).

The [PC notices](https://files.vmpal.com/containers/pc/x86_64/3/NOTICES.txt) include that module's MIT license.
The source archives for the copyleft components are in [release vm-5](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5).
