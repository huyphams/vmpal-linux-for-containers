# Linux for containers 4

VMPal for Mac after 0.137 and VMPal for Linux after 0.1.23 download this version. It replaced version 3. VMPal for
Windows downloads its x86_64 build, Linux for containers 2 for PCs ([below](#linux-for-containers-2-for-pcs)).

| | |
|---|---|
| Archive (VMPal for Mac) | https://files.vmpal.com/containers/4/vm.aar, 34,909,924 bytes, SHA-256 `749452d4ce2f0f9fafdf15166f534c7e66867a135f7b30c8f907821850259376` |
| Archive (VMPal for Linux) | https://files.vmpal.com/containers/linux/aarch64/4/vm.zip, 49,434,307 bytes, SHA-256 `02b3cea0efd707c5f1339216066dc0aaffad7bd7a18c6acd1c3934dbdc11c968`: the same two files, zipped |
| `Image` | 29,243,904 bytes, SHA-256 `bb34c5b9c1f367b9cf8eec4fb7656610eec88b2cbea3a66355b6414906316d37` |
| `root.ext4` | 1,073,741,824 bytes, SHA-256 `1b027104b925b87eb83ee8de4e9a65e5c606aedb1078f1dbf149d4c15c28fc45` |
| Kernel | Linux 7.3.9, unmodified, no modules: [huyphams/linux, tag vmpal-v7.3.9](https://github.com/huyphams/linux/tree/vmpal-v7.3.9) |
| Root disk | Alpine Linux 3.25.1 (aarch64): 45 packages from 30 origins, 22 of them copyleft ([packages.tsv](packages.tsv)) |
| BusyBox | Alpine's busybox 1.38.0-r9 (`/bin/busybox` and `/bin/busybox.static`): [huyphams/busybox, tag vmpal-1.38.0-r9](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r9) |
| Linked into BusyBox | utmps 0.1.3.4-r1 and skalibs 2.16.0.0-r0 (ISC), not in the root themselves ([linked.tsv](linked.tsv)) |
| BuildKit | `/usr/bin/buildkitd` and `/usr/bin/buildctl`: [v0.35.2](https://github.com/moby/buildkit/tree/v0.35.2) (commit 44bd8481ac316b532d5514834d7796cfcd1f4ec6) |
| Release | [vm-4](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-4): 25 source tars and 6 Go module zips, 157,364,416 bytes with SHA256SUMS |
| Licenses and notices | [NOTICES.txt](NOTICES.txt) |

## How it was built

- The kernel: [build-kernel.sh](build-kernel.sh), on 2026-12-17 (UTC) in an `ubuntu:26.04` container (gcc 15.2.0, GNU
  ld 2.46). It took kernel.org's `linux-7.3.9.tar.xz`, checked it against kernel.org's signed `sha256sums.asc`, started
  from Apple's Containerization `config-arm64`, and turned on the options Docker needs and two for hardening. The
  configuration it ended with is `VMPal/config-arm64` in the fork, the same file as the one in the kernel
  (`/proc/config.gz`). The fork's `VMPal/README.md` says how to build the same `Image` byte for byte; on 2026-12-19 a
  fresh build gave VMPal's SHA-256.
- The root disk: [build-root.sh](build-root.sh) with `ROOT_ONLY=1`, on 2026-12-17 (UTC) in an `alpine:3.24` container.
  It took Alpine's latest minimal root, 3.25.1 (checked against Alpine's SHA-256), ran `apk update`, `apk upgrade` and
  `apk add crun iptables ip6tables iproute2-minimal socat e2fsprogs e2fsprogs-extra tar zstd busybox-static
  tini-static`, compiled vagent and vroot, and added buildkitd, buildctl and the build bridge.
- BuildKit: built in a Linux container with Go 1.26.8 from a clone of its signed tag v0.35.2, with its `vendor/`, CGO
  off, and for buildkitd the build tags `osusergo netgo static_build seccomp`. Both programs record the tag's commit,
  with no local changes. They link five MPL-2.0 modules (github.com/cyphar/filepath-securejoin v0.7.0, whose
  pathrs-lite is MPL-2.0; github.com/hashicorp/go-cleanhttp v0.5.2, go-immutable-radix/v2 v2.1.0, go-retryablehttp
  v0.7.8 and golang-lru/v2 v2.0.7) and github.com/spdx/tools-golang v0.5.7. Their zips are in the release; each one's
  h1 hash matches sum.golang.org and BuildKit's go.sum ([go-modules.tsv](go-modules.tsv)).
- BusyBox: Alpine links utmps and skalibs into both of its programs statically. Their source is in the release too:
  `utmps-0.1.3.4-r1-source.tar` and `skalibs-2.16.0.0-r0-source.tar`. With them, BusyBox's `VMPal/build.sh` builds
  `/bin/busybox`, `/bin/busybox.static` and `/usr/bin/ssl_client` byte for byte (checked on 2026-12-19).

## Files no package installed

[unpackaged.tsv](unpackaged.tsv) lists them:
- `/sbin/vagent`, `/sbin/vroot` and `/usr/bin/buildbridge`: VMPal's own (see the [README](../README.md#licenses)).
- `/usr/bin/buildkitd` and `/usr/bin/buildctl`: BuildKit, above.
- `/etc/resolv.conf` and `/var/log/apk.log`: written by the build.

## Linux for containers 2 for PCs

VMPal for Windows after 0.1.23 downloads https://files.vmpal.com/containers/pc/x86_64/2/vm.zip (53,459,262 bytes,
SHA-256 `e33a15552fa4ecf4130b9e43aa97b3f5a294670580338f5fc7eb2619c1ddb6aa`). It's this version, built for x86_64 and
Hyper-V on the same day, from the same sources:

- `vmlinuz` (12,018,688 bytes, SHA-256 `151fa94cbba61b1414e008b369954d6250139e7fc11c6d0eb3cc591a6252e395`): the same
  Linux 7.3.9 with `VMPal/config-pc-x86_64` from the same tag of the fork, cross-compiled with Ubuntu's
  x86_64-linux-gnu-gcc 15.2.0. Its `VMPal/README.md` says how to build it byte for byte; on 2026-12-19 a fresh build
  gave VMPal's SHA-256.
- `root.vhd` (213,910,016 bytes, SHA-256 `97e84509f87405aa8461b51123ede78e95043fae5fda18011d798c1483c0a6eb`): an ext4
  root disk in a VHD, with the same 45 Alpine Linux 3.25.1 packages (x86_64) at the same versions and aports commits as
  [packages.tsv](packages.tsv), except busybox, busybox-binsh, busybox-static and ssl_client: those are 1.38.0-r13,
  from aports commit 4d62dac8d4f41291a4424ce7bc29773a53d72336, with four security fixes Alpine added after r9. Their
  source is `busybox-1.38.0-r13-source.tar` in the release, and
  [huyphams/busybox, tag vmpal-1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13), whose
  `VMPal/build.sh` builds its three files byte for byte (checked on 2026-12-19). The same utmps and skalibs are linked
  in.
- buildkitd, buildctl and the build bridge are built from the same sources for amd64. buildkitd also links
  github.com/tonistiigi/go-archvariant v1.0.0 (MIT, h1 `5LC1eDWiBNflnTF1prCiX09yfNHIxDC/aukdhCdTyb0=`), which only amd64
  builds use. NOTICES.txt covers every other part.