# Linux for containers 5 for Linux x64

This build runs on QEMU and KVM. Its kernel has built-in support for virtio block, network, filesystem and socket devices.
The VM uses the x86_64 kernel with virtio sockets for communication with the host.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/linux/x86_64/5/vm.zip) | 53,380,140 | `d8f6e4e526ed35f6f887c783e4a42ae429e89d814f7d8ca267c81ab597c5b7e1` |
| `vmlinuz` | 11,879,424 | `db8dbd842f269ed87205ab31a634b88b4f144a7f17a0b6448e0e3eb7fc9d02f2` |
| `root.ext4` | 213,909,504 | `097ce38b7cbede2615254fdadac7fb1e603b68d6942717026e86f7ce013c7552` |
| [Kernel configuration](config) | 104,658 | `96de78b44698ea88567d6f916b0c86b2c2281984ca089742789e36af2eeba4ff` |

## Build the kernel

Use the unmodified [Linux 7.3.11 source](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) and the
[configuration](config) embedded in this kernel. In a running VM, `gzip -dc /proc/config.gz`
prints the same configuration.

The following commands start in this folder on Ubuntu 26.04 on Arm64. Install the build tools
as root, then build as an ordinary user in a clean directory.

```sh
sudo apt-get install build-essential flex bison bc libssl-dev libelf-dev curl xz-utils gcc-x86-64-linux-gnu
curl -fLO https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.11.tar.xz
echo '8113b22d40f3b971283e134e5c666b3ad7f3874d9c1e9bbc0356ca3ff6cfc65e  linux-7.3.11.tar.xz' | sha256sum -c -
tar -xf linux-7.3.11.tar.xz
mkdir build
cp config build/.config
export KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=vmpal
export KBUILD_BUILD_TIMESTAMP='Thu Dec 24 00:00:00 UTC 2026'
make -C linux-7.3.11 O="$PWD/build" ARCH=x86_64 CROSS_COMPILE=x86_64-linux-gnu- olddefconfig
cmp config build/.config
make -C linux-7.3.11 O="$PWD/build" ARCH=x86_64 CROSS_COMPILE=x86_64-linux-gnu- -j5 bzImage
cp build/arch/x86/boot/bzImage vmlinuz
```

The shipped kernel uses x86_64-linux-gnu-gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0, GNU ld (GNU Binutils for Ubuntu) 2.46.
The toolchain and timestamps can change the hash of a rebuilt image.

## Root filesystem

The root disk reuses the programs and Alpine Linux 3.25.1 packages from the build for
[Windows on x64](../README.md#linux-for-containers-3-for-pcs). Download [that archive](https://files.vmpal.com/containers/pc/x86_64/3/vm.zip) as
`original.zip` and verify SHA-256 `53be8e11bfc71b144028cbff0146bd515b4aedb95e65855906fc105713f3f31b`.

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

The [package list](../packages.tsv) gives the versions and aports commits for all 45 packages.
[BusyBox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) includes the source and build instructions
for Alpine's BusyBox package. [linked.tsv](../linked.tsv) identifies its linked libraries.
[go-modules.tsv](../go-modules.tsv) lists the Go dependencies. On x86_64, BuildKit
also links [go-archvariant v1.0.0](https://proxy.golang.org/github.com/tonistiigi/go-archvariant/@v/v1.0.0.zip).
Its MIT license appears in this build's notices.

## Sources and licenses

The [vm-5 release](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) contains the
corresponding source archives. Run `sha256sum -c SHA256SUMS` in the download directory to
verify them against [the checksums](../SHA256SUMS). See also the
[license texts and notices](https://files.vmpal.com/containers/linux/x86_64/5/NOTICES.txt) and the
[written offer](../../README.md#written-offer).
