# Linux for containers 6 for Linux x64

This build runs on QEMU and KVM. Its kernel has built-in support for virtio block, network, filesystem and socket devices.
The VM uses the x86_64 kernel with virtio sockets for communication with the host.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/linux/x86_64/6/vm.zip) | 53,588,292 | `a7be1a9afae2e5985fe7717fdb21812f45a3d816f2a44cf77a27e400aa7aea55` |
| `vmlinuz` | 12,011,008 | `1e28c2f4d1609e1f29f79aef660e39863bad56487f1690e505b8db96927403a6` |
| `root.ext4` | 213,909,504 | `1af74296dc5661521e8ba4a3e932d4ff633fc825278d94c67e512fac2b53c1a0` |
| [Kernel configuration](config) | 106,131 | `f98e07a32caf9ef0cc0f4bef2559ba31dd7cf2f801dd5a887a45759f01e45eae` |

## Build the kernel

Use the unmodified [Linux 7.4 source](https://github.com/huyphams/linux/tree/vmpal-v7.4) and the
[configuration](config) embedded in this kernel. In a running VM, `gzip -dc /proc/config.gz`
prints the same configuration.

The following commands start in this folder on Ubuntu 26.04 on Arm64. Install the build tools
as root, then build as an ordinary user in a clean directory.

```sh
sudo apt-get install build-essential flex bison bc libssl-dev libelf-dev curl xz-utils gcc-x86-64-linux-gnu
curl -fLO https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.4.tar.xz
echo '59e4a4492710120c2bbbb4308a230137d40e5c3addfda656ef443153f02c5db6  linux-7.4.tar.xz' | sha256sum -c -
tar -xf linux-7.4.tar.xz
mkdir build
cp config build/.config
export KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=vmpal
export KBUILD_BUILD_TIMESTAMP='Sun Dec 20 20:38:16 UTC 2026'
make -C linux-7.4 O="$PWD/build" ARCH=x86_64 CROSS_COMPILE=x86_64-linux-gnu- olddefconfig
cmp config build/.config
make -C linux-7.4 O="$PWD/build" ARCH=x86_64 CROSS_COMPILE=x86_64-linux-gnu- -j5 bzImage
cp build/arch/x86/boot/bzImage vmlinuz
```

With x86_64-linux-gnu-gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0 and GNU ld (GNU Binutils for Ubuntu) 2.46 these steps
give the shipped `vmlinuz` byte for byte (checked on 2026-12-28). Another toolchain can change the hash.

## Root filesystem

The root disk reuses the programs and Alpine Linux 3.25.1 packages from the build for
[Windows on x64](../README.md#linux-for-containers-4-for-pcs). Download [that archive](https://files.vmpal.com/containers/pc/x86_64/4/vm.zip) as
`original.zip` and verify SHA-256 `fef644e6f53bb86b87399d0a9326947fd5f5989eb5177b398c93b7863b4634d6`.
It goes online with the next VMPal for Windows; until then, use `root.ext4` from the `vm.zip` above, which is what
the next commands make.

Extract the x86_64 filesystem from the fixed VHD and set its initial DNS server.
Run these commands on Linux with `unzip`, `e2fsprogs` and `qemu-utils`.

```sh
unzip -p original.zip root.vhd > root.vhd
qemu-img convert -f vpc -O raw root.vhd root.ext4
echo 'nameserver 10.0.2.3' > resolv.conf
debugfs -w -R 'rm /etc/resolv.conf' root.ext4
debugfs -w -R 'write resolv.conf /etc/resolv.conf' root.ext4
debugfs -R 'cat /etc/resolv.conf' root.ext4 | cmp - resolv.conf
e2fsck -f -n root.ext4
```

Package the two files with Info-ZIP. Filesystem timestamps and disk metadata can vary between builds.

```sh
chmod 0644 vmlinuz root.ext4
TZ=UTC touch -t 202601010000 vmlinuz root.ext4
TZ=UTC zip -q -X -9 -D vm.zip vmlinuz root.ext4
```

The [package list](../packages.tsv) gives the versions and aports commits for all 44 packages.
[BusyBox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) includes the source and build instructions
for Alpine's BusyBox package. crun 1.32 is built from its own release, as [version 6's](../README.md) is.
[linked.tsv](../linked.tsv) identifies the libraries linked into BusyBox and crun.
[go-modules.tsv](../go-modules.tsv) lists the Go dependencies. On x86_64, BuildKit
also links [go-archvariant v1.0.0](https://proxy.golang.org/github.com/tonistiigi/go-archvariant/@v/v1.0.0.zip).
Its MIT license appears in this build's notices.

## Sources and licenses

The [vm-6 release](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) contains the
corresponding source archives. Run `sha256sum -c SHA256SUMS` in the download directory to
verify them against [the checksums](../SHA256SUMS). See also the
[license texts and notices](https://files.vmpal.com/containers/linux/x86_64/6/NOTICES.txt) and the
[written offer](../../README.md#written-offer).
