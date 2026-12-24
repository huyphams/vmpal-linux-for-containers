# Linux for containers 1 for Windows ARM64

This build runs on Hyper-V. Its kernel has built-in support for Hyper-V storage, networking and sockets.
This ARM64 kernel includes an EFI stub and uses SCSI disks. The root disk is `/dev/sda` and the data disk is `/dev/sdb`.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/pc/aarch64/1/vm.zip) | 48,883,889 | `85377eb2f7ffa94ec7665e337dee3e3966e93e2919b220c7a555de514bb8683b` |
| `vmlinuz` | 29,723,136 | `29e5917ef1ba55c84caebe3667b27bab882dc013a678686f1e4f0cdb710186ae` |
| `root.vhd` | 268,435,968 | `063787961b7c218335f07135b17dcbc1b9fa7d3f1ee95db41c7221df9f1e1ca2` |
| [Kernel configuration](config) | 119,402 | `d5da3318e0bcaf71ea01283ca6f4615ab63d20edc621cef451532602e3f33799` |

## Build the kernel

Use the unmodified [Linux 7.3.11 source](https://github.com/huyphams/linux/tree/vmpal-v7.3.11) and the
[configuration](config) embedded in this kernel. In a running VM, `gzip -dc /proc/config.gz`
prints the same configuration.

The following commands start in this folder on Ubuntu 26.04 on Arm64. Install the build tools
as root, then build as an ordinary user in a clean directory.

```sh
sudo apt-get install build-essential flex bison bc libssl-dev libelf-dev curl xz-utils
curl -fLO https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.11.tar.xz
echo '8113b22d40f3b971283e134e5c666b3ad7f3874d9c1e9bbc0356ca3ff6cfc65e  linux-7.3.11.tar.xz' | sha256sum -c -
tar -xf linux-7.3.11.tar.xz
mkdir build
cp config build/.config
export KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=vmpal
export KBUILD_BUILD_TIMESTAMP='Thu Dec 24 00:00:00 UTC 2026'
make -C linux-7.3.11 O="$PWD/build" ARCH=arm64 olddefconfig
cmp config build/.config
make -C linux-7.3.11 O="$PWD/build" ARCH=arm64 -j5 Image
cp build/arch/arm64/boot/Image vmlinuz
```

The shipped kernel uses gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0, GNU ld (GNU Binutils for Ubuntu) 2.46.
The toolchain and timestamps can change the hash of a rebuilt image.

## Root filesystem

The root disk reuses the programs and Alpine Linux 3.25.1 packages from the build for
[Linux on Arm64](../README.md). Download [that archive](https://files.vmpal.com/containers/linux/aarch64/5/vm.zip) as
`original.zip` and verify SHA-256 `dde0c65106617a73b1858323bd6a85b58351ac371b2f111c3d7a85ca10e2477f`.

Shrink the Arm64 filesystem to 256 MiB, set its initial DNS server and convert it to
a fixed VHD. Run these commands on Linux with `unzip`, `e2fsprogs` and `qemu-utils`.

```sh
unzip -p original.zip root.ext4 > root.ext4
e2fsck -f -p root.ext4
resize2fs root.ext4 256M
echo 'nameserver 172.31.250.1' > resolv.conf
debugfs -w -R 'rm /etc/resolv.conf' root.ext4
debugfs -w -R 'write resolv.conf /etc/resolv.conf' root.ext4
debugfs -R 'cat /etc/resolv.conf' root.ext4 | cmp - resolv.conf
e2fsck -f -n root.ext4
qemu-img convert -f raw -O vpc -o subformat=fixed,force_size=on root.ext4 root.vhd
qemu-img compare -f raw -F vpc root.ext4 root.vhd
```

Package the two files with Info-ZIP. Filesystem timestamps and disk metadata can vary between builds.

```sh
chmod 0644 vmlinuz root.vhd
TZ=UTC touch -t 202601010000 vmlinuz root.vhd
TZ=UTC zip -q -X -9 -D vm.zip vmlinuz root.vhd
```

The [package list](../packages.tsv) gives the versions and aports commits for all 45 packages.
[BusyBox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13) includes the source and build instructions
for Alpine's BusyBox package. [linked.tsv](../linked.tsv) identifies its linked libraries.
[go-modules.tsv](../go-modules.tsv) lists the Go dependencies.

## Sources and licenses

The [vm-5 release](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) contains the
corresponding source archives. Run `sha256sum -c SHA256SUMS` in the download directory to
verify them against [the checksums](../SHA256SUMS). See also the
[license texts and notices](https://files.vmpal.com/containers/pc/aarch64/1/NOTICES.txt) and the
[written offer](../../README.md#written-offer).
