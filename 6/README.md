# Linux for containers 6

VMPal for Mac after 0.157 and VMPal for Linux after 0.1.29 on Arm64 download this version.
Both archives contain identical copies of `Image` and `root.ext4`. VMPal for Windows after 0.1.29
downloads the [x86_64 build for Hyper-V](#linux-for-containers-4-for-pcs).

| File | Bytes | SHA-256 |
|---|---:|---|
| [Mac archive](https://files.vmpal.com/containers/6/vm.aar) | 35,128,312 | `b95c2ef9b94851ab1e0d255fa2446b4f3cd27f06b1624116c55cba90426a800e` |
| [Linux archive](https://files.vmpal.com/containers/linux/aarch64/6/vm.zip) | 49,750,289 | `c225acd262c752f9a09e5a9c9de854feb1f1d581afd4db21a77218983c41f68b` |
| `Image` | 29,698,560 | `aface58ae8fc70ea039dba2af64f01c63823ca3fe5b32f4778ed237ba71717e3` |
| `root.ext4` | 1,073,741,824 | `5c64f56a6daceb5facd995a9ceb5b5bf41da8f6bb57d2f15d622434a2a19488d` |

## Additional builds

- [Linux for containers 6 for Linux x64](linux-x86_64/README.md) for QEMU and KVM
- [Linux for containers 4 for PCs](#linux-for-containers-4-for-pcs) for Hyper-V
- [Linux for containers 3 for Windows ARM64](pc-aarch64/README.md) for Hyper-V with x86-64 Linux user-mode emulation

## Source and build instructions

Download the 25 source archives, 6 Go module ZIP files and `SHA256SUMS` from
[release vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6).
Run `shasum -a 256 -c SHA256SUMS` in the download directory. The same [checksums](SHA256SUMS)
are in this folder, along with [license texts and notices](NOTICES.txt) and [build details](vm.txt).

- **Kernel.** [build-kernel.sh](build-kernel.sh) builds Linux 7.4 with GCC 15.2.0 and GNU ld 2.46.
  The [kernel source and instructions](https://github.com/huyphams/linux/tree/vmpal-v7.4/VMPal)
  give the same `Image` byte for byte.
- **Root disk.** [build-root.sh](build-root.sh) starts with the Alpine Linux 3.25.1 minimal root filesystem.
  [packages.tsv](packages.tsv) lists the 44 installed packages, their origins, versions and aports commits.
  [aports](aports/) contains their Alpine build files. [distfiles.tsv](distfiles.tsv) identifies the source files.
  Use these versions when rebuilding, as the Alpine repositories change over time.
- **crun.** [build-root.sh](build-root.sh) builds crun 1.32 from its own release, `crun-1.32.tar.zst`, which is among
  the source archives. Alpine Linux 3.25 had crun 1.31 then. The build uses the options `--prefix=/usr --disable-systemd`
  and Alpine's compiler and libraries.
- **BusyBox.** The [BusyBox source and build instructions](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13/VMPal)
  cover Alpine's 1.38.0-r13 package.
- **Linked libraries.** The release includes the sources for the [libraries linked into programs](linked.tsv):
  skalibs 2.16.0.0-r0 and utmps 0.1.3.4-r1 in BusyBox, and argp-standalone 1.5.0-r1 in crun.
- **Go programs.** Go 1.26.12 built `buildkitd` and `buildctl` from
  [BuildKit v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2).
  [go-modules.tsv](go-modules.tsv) lists modules and hashes for both programs and the build bridge.
  [unpackaged.tsv](unpackaged.tsv) identifies files outside Alpine packages, including VMPal's own
  [agent, vroot and build bridge](../README.md#licenses).

## Linux for containers 4 for PCs

VMPal for Windows after 0.1.29 downloads the x86_64 build of version 6's root disk for Hyper-V. Its kernel is the file
from [version 3 for PCs](../5/README.md#linux-for-containers-3-for-pcs), Linux 7.3.11. The root disk has the 44 Alpine
Linux 3.25.1 packages in [packages.tsv](packages.tsv), with matching versions and aports commits, and crun 1.32.
The links to its archive and notices work once that release is out.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/pc/x86_64/4/vm.zip) | 53,602,612 | `fef644e6f53bb86b87399d0a9326947fd5f5989eb5177b398c93b7863b4634d6` |
| `vmlinuz` | 12,026,880 | `25aa8009d467a90346fd77b3649dbaf254a30da72b8066abbdd0e2d7d13f47fc` |
| `root.vhd` | 213,910,016 | `f911f8bf2079095091f7b401acd1db737f9b16da6306e7ff3cf06b4a97d47073` |

- The kernel's [source and instructions](https://github.com/huyphams/linux/tree/vmpal-v7.3.11/VMPal) are at the fork's tag vmpal-v7.3.11. The
  embedded configuration matches [VMPal/config-pc-x86_64](https://github.com/huyphams/linux/blob/vmpal-v7.3.11/VMPal/config-pc-x86_64).
- The root disk uses `TARGET=pc ARCH=x86_64` for [build-root.sh](build-root.sh). It contains an ext4 filesystem in a
  fixed-size VHD. The three BusyBox binaries match the SHA-256 hashes in
  [the x86_64 BusyBox build instructions](https://github.com/huyphams/busybox/blob/vmpal-1.38.0-r13/VMPal/README.md).
- Go 1.26.12 built `buildkitd`, `buildctl` and the build bridge for `linux/amd64`. They use the modules in
  [go-modules.tsv](go-modules.tsv). On amd64, `buildkitd` also links
  [github.com/tonistiigi/go-archvariant v1.0.0](https://proxy.golang.org/github.com/tonistiigi/go-archvariant/@v/v1.0.0.zip)
  (MIT, `h1:5LC1eDWiBNflnTF1prCiX09yfNHIxDC/aukdhCdTyb0=`).

The [PC notices](https://files.vmpal.com/containers/pc/x86_64/4/NOTICES.txt) include that module's MIT license.
The source archives for the copyleft components are in [release vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6).
