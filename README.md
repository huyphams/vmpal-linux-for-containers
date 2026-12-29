# Linux for containers: source code

[VMPal](https://vmpal.com) runs containers in a small Linux VM. Its kernel comes from kernel.org and
uses a configuration specific to each platform. The root disk contains Alpine Linux packages, BuildKit
and VMPal's agent. VMPal downloads these files from files.vmpal.com and boots the VM with Apple's
Virtualization framework on Mac, QEMU and KVM on Linux, or Hyper-V on Windows.

This repository provides source code for the GPL and other copyleft components, build instructions
and license notices for each version listed below.

## Versions

### Linux for containers 6

VMPal for Mac after 0.157 and VMPal for Linux after 0.1.29 on Arm64 use the same Linux kernel and root disk.

| Component | Source and checksums |
|---|---|
| Mac | [vm.aar](https://files.vmpal.com/containers/6/vm.aar) · SHA-256 `b95c2ef9b94851ab1e0d255fa2446b4f3cd27f06b1624116c55cba90426a800e` |
| Linux on Arm64 | [vm.zip](https://files.vmpal.com/containers/linux/aarch64/6/vm.zip) · SHA-256 `c225acd262c752f9a09e5a9c9de854feb1f1d581afd4db21a77218983c41f68b` |
| Kernel | [Linux 7.4](https://github.com/huyphams/linux/tree/vmpal-v7.4) with `VMPal/config-arm64` |
| BusyBox | [Alpine's busybox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) and its [linked libraries](6/linked.tsv) |
| crun | [crun 1.32](https://github.com/containers/crun/tree/1.32), built from its own release, and its [linked library](6/linked.tsv) |
| Packages and Go modules | [Alpine Linux 3.25.1](6/packages.tsv), [BuildKit v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2), [module versions](6/go-modules.tsv) |
| Source archives | [Release vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) and [SHA-256 checksums](6/SHA256SUMS) |
| Build and licenses | [Build instructions](6/README.md) and [notices](6/NOTICES.txt) |

### Linux for containers 6 for Linux x64

VMPal for Linux after 0.1.29 on x86_64.

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/linux/x86_64/6/vm.zip) · SHA-256 `a7be1a9afae2e5985fe7717fdb21812f45a3d816f2a44cf77a27e400aa7aea55` |
| Kernel | [Linux 7.4](https://github.com/huyphams/linux/tree/vmpal-v7.4) with [the Linux x64 configuration](6/linux-x86_64/config) |
| Build | [Instructions and checksums](6/linux-x86_64/README.md) and [source archives](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) |
| Licenses | [Notices](https://files.vmpal.com/containers/linux/x86_64/6/NOTICES.txt) |

### Linux for containers 4 for PCs

VMPal for Windows after 0.1.29 on x86_64. The archive and notices links work once that release is out.

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/pc/x86_64/4/vm.zip) · SHA-256 `fef644e6f53bb86b87399d0a9326947fd5f5989eb5177b398c93b7863b4634d6` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with `VMPal/config-pc-x86_64` |
| Build | [Linux for containers 6 for x86_64 and Hyper-V](6/README.md#linux-for-containers-4-for-pcs) and [source archives](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) |
| Licenses | [Notices](https://files.vmpal.com/containers/pc/x86_64/4/NOTICES.txt) |

### Linux for containers 3 for Windows ARM64

VMPal for Windows after 0.1.29 on ARM64. The archive and notices links work once that release is out.

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/pc/aarch64/3/vm.zip) · SHA-256 `e61b54bc1ba048d65b3fccccdfaff093d7834c36fe7c383191944d9dc0e9f4cf` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with [the Windows ARM64 configuration](5/pc-aarch64/config) |
| Build | [Instructions and checksums](6/pc-aarch64/README.md), [QEMU and library sources](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/pc-aarch64-2) and [package sources](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) |
| Licenses | [Notices](https://files.vmpal.com/containers/pc/aarch64/3/NOTICES.txt) |

### Linux for containers 5

VMPal for Mac 0.148–0.157 and VMPal for Linux 0.1.26–0.1.29 on Arm64 use the same Linux kernel and root disk.

| Component | Source and checksums |
|---|---|
| Mac | [vm.aar](https://files.vmpal.com/containers/5/vm.aar) · SHA-256 `e75a72f394327d8455c4288811eb05df8a42984bbd678b0caa51a8217da49418` |
| Linux on Arm64 | [vm.zip](https://files.vmpal.com/containers/linux/aarch64/5/vm.zip) · SHA-256 `dde0c65106617a73b1858323bd6a85b58351ac371b2f111c3d7a85ca10e2477f` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with `VMPal/config-arm64` |
| BusyBox | [Alpine's busybox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) and its [linked libraries](5/linked.tsv) |
| Packages and Go modules | [Alpine Linux 3.25.1](5/packages.tsv), [BuildKit v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2), [module versions](5/go-modules.tsv) |
| Source archives | [Release vm-5](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) and [SHA-256 checksums](5/SHA256SUMS) |
| Build and licenses | [Build instructions](5/README.md) and [notices](5/NOTICES.txt) |

### Linux for containers 5 for Linux x64

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/linux/x86_64/5/vm.zip) · SHA-256 `d8f6e4e526ed35f6f887c783e4a42ae429e89d814f7d8ca267c81ab597c5b7e1` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with [the Linux x64 configuration](5/linux-x86_64/config) |
| Build | [Instructions and checksums](5/linux-x86_64/README.md) and [source archives](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) |
| Licenses | [Notices](https://files.vmpal.com/containers/linux/x86_64/5/NOTICES.txt) |

### Linux for containers 2 for Windows ARM64

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/pc/aarch64/2/vm.zip) · SHA-256 `a5ff97021222a0f88848ea3c107fb1a6d60722672c8fb39807925ed633844236` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with [the Windows ARM64 configuration](5/pc-aarch64/config) |
| Build | [Instructions and checksums](5/pc-aarch64/2/README.md), [QEMU and library sources](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/pc-aarch64-2) and [base package sources](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) |
| Licenses | [Notices](https://files.vmpal.com/containers/pc/aarch64/2/NOTICES.txt) |

### Linux for containers 1 for Windows ARM64

| Component | Source and checksums |
|---|---|
| Archive | [vm.zip](https://files.vmpal.com/containers/pc/aarch64/1/vm.zip) · SHA-256 `85377eb2f7ffa94ec7665e337dee3e3966e93e2919b220c7a555de514bb8683b` |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with [the Windows ARM64 configuration](5/pc-aarch64/config) |
| Build | [Instructions and checksums](5/pc-aarch64/README.md) and [source archives](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) |
| Licenses | [Notices](https://files.vmpal.com/containers/pc/aarch64/1/NOTICES.txt) |

### Linux for containers 3 for PCs

| | |
|---|---|
| Downloaded by | VMPal for Windows 0.1.26–0.1.29 |
| Archive | [files.vmpal.com/containers/pc/x86_64/3/vm.zip](https://files.vmpal.com/containers/pc/x86_64/3/vm.zip), SHA-256 `53be8e11bfc71b144028cbff0146bd515b4aedb95e65855906fc105713f3f31b` |
| Build | [Linux for containers 5 for x86_64 and Hyper-V](5/README.md#linux-for-containers-3-for-pcs) |
| Kernel | [Linux 7.3.11](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) with `VMPal/config-pc-x86_64` |
| BusyBox | [Alpine's busybox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) |
| Source | [5/packages.tsv](5/packages.tsv) and [release vm-5](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) |
| Licenses and notices | [NOTICES.txt for PCs](https://files.vmpal.com/containers/pc/x86_64/3/NOTICES.txt) |

### Linux for containers 4

| | |
|---|---|
| Downloaded by | VMPal for Mac 0.138–0.147, VMPal for Linux 0.1.24–0.1.25 |
| Archive | [files.vmpal.com/containers/4/vm.aar](https://files.vmpal.com/containers/4/vm.aar), SHA-256 `749452d4ce2f0f9fafdf15166f534c7e66867a135f7b30c8f907821850259376`; for VMPal for Linux, the same files zipped: [files.vmpal.com/containers/linux/aarch64/4/vm.zip](https://files.vmpal.com/containers/linux/aarch64/4/vm.zip), SHA-256 `02b3cea0efd707c5f1339216066dc0aaffad7bd7a18c6acd1c3934dbdc11c968` |
| Kernel | Linux 7.3.9: [huyphams/linux, tag vmpal-v7.3.9](https://github.com/huyphams/linux/tree/vmpal-v7.3.9) |
| BusyBox | Alpine's busybox 1.38.0-r9: [huyphams/busybox, tag vmpal-1.38.0-r9](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r9) |
| Other packages | [4/packages.tsv](4/packages.tsv); their source in release [vm-4](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-4) |
| Linked into BusyBox | utmps 0.1.3.4-r1 and skalibs 2.16.0.0-r0 ([4/linked.tsv](4/linked.tsv)); their source in release [vm-4](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-4) |
| BuildKit | [v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2); the MPL-2.0 modules it links in release [vm-4](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-4) |
| Licenses and notices | [4/NOTICES.txt](4/NOTICES.txt) |
| Details | [4/README.md](4/README.md) |

### Linux for containers 2 for PCs

| | |
|---|---|
| Downloaded by | VMPal for Windows 0.1.24–0.1.25 |
| Archive | [files.vmpal.com/containers/pc/x86_64/2/vm.zip](https://files.vmpal.com/containers/pc/x86_64/2/vm.zip), SHA-256 `e33a15552fa4ecf4130b9e43aa97b3f5a294670580338f5fc7eb2619c1ddb6aa` |
| What it is | Linux for containers 4 built for x86_64 and Hyper-V: [4/README.md](4/README.md#linux-for-containers-2-for-pcs) |
| Kernel | Linux 7.3.9 with `VMPal/config-pc-x86_64`: [huyphams/linux, tag vmpal-v7.3.9](https://github.com/huyphams/linux/tree/vmpal-v7.3.9) |
| BusyBox | Alpine's busybox 1.38.0-r13: [huyphams/busybox, tag vmpal-1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) |
| Other packages and licenses | Version 4's, in release [vm-4](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-4) with `busybox-1.38.0-r13-source.tar` |

### Linux for containers 2

| | |
|---|---|
| Downloaded by | VMPal 0.90 and later |
| Archive | [files.vmpal.com/containers/2/vm.aar](https://files.vmpal.com/containers/2/vm.aar), SHA-256 `53095b4af9b60a76d9d7a10e7a98fa29a6756b5b0d3d66a0f35d729a169bf964` |
| Kernel | Linux 7.3: [huyphams/linux, tag vmpal-v7.3](https://github.com/huyphams/linux/tree/vmpal-v7.3) |
| BusyBox | Alpine's busybox 1.37.0-r31: [huyphams/busybox, tag vmpal-1.37.0-r31](https://github.com/huyphams/busybox/tree/vmpal-1.37.0-r31) |
| Other packages | [2/packages.tsv](2/packages.tsv); their source in release [vm-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-2) |
| Linked into BusyBox | utmps 0.1.3.3-r0 and skalibs 2.15.0.0-r0 ([2/linked.tsv](2/linked.tsv)); their source in release [vm-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-2) |
| BuildKit | [v0.34.0](https://github.com/moby/buildkit/tree/v0.34.0); the MPL-2.0 modules it links in release [vm-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-2) |
| Licenses and notices | [2/NOTICES.txt](2/NOTICES.txt) |
| Details | [2/README.md](2/README.md) |

### Linux for containers 1

| | |
|---|---|
| Downloaded by | VMPal 0.87, 0.88 and 0.89 |
| Archive | [files.vmpal.com/containers/1/vm.aar](https://files.vmpal.com/containers/1/vm.aar), SHA-256 `531a11a136cf94682c898c3614a7dd9f7f854b778359dff12a3b8795e0312016` |
| Kernel | Linux 7.2.11: [huyphams/linux, tag vmpal-v7.2.11](https://github.com/huyphams/linux/tree/vmpal-v7.2.11) |
| BusyBox | Alpine's busybox 1.37.0-r31: [huyphams/busybox, tag vmpal-1.37.0-r31](https://github.com/huyphams/busybox/tree/vmpal-1.37.0-r31) |
| Other packages | [1/packages.tsv](1/packages.tsv); their source in release [vm-1](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-1) |
| Linked into BusyBox | utmps 0.1.3.3-r0 and skalibs 2.15.0.0-r0 ([1/linked.tsv](1/linked.tsv)); their source in release [vm-1](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-1) |
| BuildKit | buildctl [v0.33.1](https://github.com/moby/buildkit/tree/v0.33.1); the MPL-2.0 modules it links in release [vm-1](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-1) |
| Licenses and notices | [1/NOTICES.txt](1/NOTICES.txt) |
| Details | [1/README.md](1/README.md) |

## What each version's folder has

- `README.md`: how that version was built, and what's particular to it.
- `packages.tsv`: every Alpine package in the root disk, with its version, origin (the aports folder Alpine builds it
  from), license, whether that license is copyleft, the aports commit Alpine built it from, and where its source is.
  A note says why a package with a permissive license has its source here.
- `linked.tsv`: the libraries linked statically into the root's programs that aren't in the root themselves (utmps and
  skalibs in BusyBox, and argp-standalone in crun), with the aports commit of each. The crun of versions 1 to 5 has
  argp-standalone 1.5.0-r1 too; its source is in release
  [vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6).
- `aports/`: the aports folder of each origin whose source is here, at that commit: its APKBUILD and Alpine's patches
  and files.
- `distfiles.tsv`: every file those APKBUILDs download, with the SHA-512 the APKBUILD gives, where we fetched it
  (Alpine's distfiles mirror) and its upstream URL.
- `go-modules.tsv`: the Go modules of the programs no package installs (BuildKit and VMPal's build bridge), with
  their licenses and h1 hashes.
- `unpackaged.tsv`: every file in the root disk that no package installed.
- `build-kernel.sh`, `build-root.sh`: VMPal's scripts that built that version.
- `vm.txt`: the SHA-256 of the archive and its two files, the kernel's version string, the Alpine release.
- `NOTICES.txt`: the license texts and notices of every part of that version: the kernel, each Alpine package, the
  libraries linked into them, Go and each Go module, as each one's source has them.
- `SHA256SUMS`: the SHA-256 of each file in that version's release.

Each release, `vm-<n>`, has one `<origin>-<pkgver>-r<pkgrel>-source.tar` per origin in `packages.tsv` and `linked.tsv`
whose source is here, holding its aports folder (`aports/<main|community>/<origin>/`), every file its APKBUILD downloads
(`distfiles/`) and `distfiles.tsv`. To build a package the way Alpine did, run Alpine's `abuild` in its aports folder on
that version's Alpine release (3.24 for versions 1 and 2, 3.25 for versions 4 to 6), with `SRCDEST` set to the `distfiles`
folder. The release also has `gomod-<module>-<version>.zip` for each copyleft Go module, the exact zip proxy.golang.org
serves. Release `vm-6` has crun's own release archive too, which VMPal builds in place of Alpine's crun package.

## Checking a source against the VM

1. Download the archive and check its SHA-256 against the table above: `shasum -a 256 vm.aar`.
2. Unpack it on a Mac: `aa extract -i vm.aar -d vm` gives `vm/Image` (the kernel) and `vm/root.ext4` (the root disk).
3. List its packages with e2fsprogs' debugfs, which opens the disk read-only: `debugfs -R 'cat /lib/apk/db/installed'
   vm/root.ext4`. Each package's `P:` (name), `V:` (version), `o:` (origin) and `c:` (aports commit) are what
   `packages.tsv` lists.
4. The aports folder at that commit is in `<n>/aports/`, and on Alpine's GitLab at
   `https://gitlab.alpinelinux.org/alpine/aports/-/tree/<commit>/<main|community>/<origin>`. Its APKBUILD's
   `sha512sums` covers every source file. To check a release's tar against it:

   ```sh
   tar xf busybox-1.37.0-r31-source.tar && cd busybox-1.37.0-r31
   cp distfiles/* aports/main/busybox/ && cd aports/main/busybox
   sed -n '/^sha512sums="/,/^"/p' APKBUILD | sed '1d;$d' | shasum -a 512 -c
   ```

5. The kernel: `strings vm/Image | grep 'Linux version'` gives its version. Its configuration is embedded:
   `scripts/extract-ikconfig vm/Image`, run in a Linux source tree, prints the same file as `VMPal/config-arm64` at
   the fork's tag.
6. A Go program: `debugfs -R 'dump /usr/bin/buildkitd buildkitd' vm/root.ext4`, then `go version -m buildkitd`
   lists the modules it links. `go mod download -json <module>@<version>` gives the h1 hash `go-modules.tsv` lists.

## Licenses

Each package and module keeps its own license; `packages.tsv`, `linked.tsv` and `go-modules.tsv` list them. Linux and
BusyBox are under the GPL-2.0. The files from Alpine's aports are Alpine's. Nothing here changes any of these
licenses. [LICENSES/](LICENSES) has the full texts of the GPL-2.0, GPL-3.0, LGPL-2.1 and MPL-2.0, and each version's
`NOTICES.txt` has every part's license files and notices.

Some sources here go beyond what the licenses ask for:
- Packages with a permissive choice (libcap and zstd: BSD-3-Clause or GPL), and gcc's libgcc and libstdc++, which the
  GCC Runtime Library Exception covers.
- utmps and skalibs (ISC), which Alpine links statically into BusyBox. Their versions are the ones the Alpine package
  index had when VMPal built each version; with them, BusyBox's `VMPal/build.sh` builds VMPal's BusyBox files byte for
  byte.
- Alpine's docker, containerd, runc, buildkit and docker-cli-buildx (version 1 only): Apache-2.0 themselves, but they
  link MPL-2.0 Go modules, which their tarballs carry in `vendor/`.
- github.com/spdx/tools-golang, Apache-2.0 or GPL-2.0-or-later, linked by BuildKit 0.34.0 and 0.35.2.

VMPal's own programs in the root disk are not published here: `/sbin/vagent` (the VM's init and agent), `/sbin/vroot`
(version 2 on) and `/usr/bin/buildbridge` (the build bridge). vagent and vroot are C, statically linked with musl
(MIT) and libgcc (GCC Runtime Library Exception). The build bridge is Go without C; it links golang.org/x/net,
golang.org/x/sys, golang.org/x/text and google.golang.org/protobuf (BSD-3-Clause), and google.golang.org/grpc and
google.golang.org/genproto/googleapis/rpc (Apache-2.0).

BuildKit is Apache-2.0. The buildkitd and buildctl binaries in versions 2, 4, 5 and 6, and version 1's buildctl, are built from BuildKit's
release tags, linked above. Version 1's buildkitd is Alpine's buildkit package.

## Something missing?

If you need the source of anything in Linux for containers that isn't here, or a file doesn't match, open an issue in
this repository. Say which version and which file or package, and we'll add its source here.

## Written offer

For at least three years after VMPal last offers a version of Linux for containers for download, anyone can get its
complete source from us, the same as here, on a disk or by download: email nick@tableplus.com and say which version.
We charge no more than what sending it costs us.
