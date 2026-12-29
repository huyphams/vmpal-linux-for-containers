# Linux for containers 3 for Windows ARM64

Windows ARM64 can run x86-64 Linux containers alongside native ARM64 containers.
This version has the programs of [Linux for containers 6](../README.md), with crun 1.32. Its kernel and its QEMU are
the files from [version 2](../../5/pc-aarch64/2/README.md): Linux 7.3.11 and QEMU 11.2.0, which runs x86-64 programs.
The links to its archive and notices work once the next VMPal for Windows is out.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/pc/aarch64/3/vm.zip) | 50,650,536 | `e61b54bc1ba048d65b3fccccdfaff093d7834c36fe7c383191944d9dc0e9f4cf` |
| `vmlinuz` | 29,723,136 | `29e5917ef1ba55c84caebe3667b27bab882dc013a678686f1e4f0cdb710186ae` |
| `root.vhd` | 268,435,968 | `3165f3a008cb66b88d539eebdf3adccc87bd5e35a1e4c315626a8775712c0451` |
| `/usr/bin/qemu-x86_64-static` | 4,712,256 | `039b1dc828a5d2248a65ca88a487ed0593787d0a74effe581efa00253c49b256` |
| [Kernel configuration](../../5/pc-aarch64/config) | 119,402 | `d5da3318e0bcaf71ea01283ca6f4615ab63d20edc621cef451532602e3f33799` |

## Sources and licenses

- [Release vm-6](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-6) has the source of the [Alpine Linux packages](../packages.tsv), crun,
  the [linked libraries](../linked.tsv) and the [Go modules](../go-modules.tsv).
  Verify the files with [the vm-6 checksums](../SHA256SUMS).
- [Release pc-aarch64-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/pc-aarch64-2) has the unmodified QEMU source and the Ubuntu source
  packages of the libraries linked into it. Verify those files separately with
  [their checksums](../../5/pc-aarch64/2/SHA256SUMS). Its musl source package is for version 2's agent only.
  This version's agent is built with [Alpine Linux's musl](../packages.tsv).
- [Kernel source](https://github.com/huyphams/linux/tree/vmpal-v7.3.11), [configuration](../../5/pc-aarch64/config) and
  [build instructions](../../5/pc-aarch64/README.md#build-the-kernel), [BusyBox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13),
  [licenses and notices](https://files.vmpal.com/containers/pc/aarch64/3/NOTICES.txt) and [written offer](../../README.md#written-offer).

To build QEMU, follow [version 2's instructions](../../5/pc-aarch64/2/README.md#build-the-interpreter).

## Assemble the root disk

The root disk is the one of [Linux for containers 6](../README.md) for Linux on Arm64, shrunk to 256 MiB, with QEMU
added and its own initial DNS server. Run these commands in an empty folder on Linux with `curl`, `unzip`, `zip`,
`e2fsprogs` and `qemu-utils`.

```sh
set -eu
curl -fLo vm-2.zip https://files.vmpal.com/containers/pc/aarch64/2/vm.zip
echo 'a5ff97021222a0f88848ea3c107fb1a6d60722672c8fb39807925ed633844236  vm-2.zip' | sha256sum -c -
curl -fLo original.zip https://files.vmpal.com/containers/linux/aarch64/6/vm.zip
echo 'c225acd262c752f9a09e5a9c9de854feb1f1d581afd4db21a77218983c41f68b  original.zip' | sha256sum -c -
unzip -q vm-2.zip vmlinuz root.vhd
qemu-img convert -f vpc -O raw root.vhd vm-2.ext4
debugfs -R 'dump /usr/bin/qemu-x86_64-static qemu-x86_64-static' vm-2.ext4
echo '039b1dc828a5d2248a65ca88a487ed0593787d0a74effe581efa00253c49b256  qemu-x86_64-static' | sha256sum -c -
unzip -p original.zip root.ext4 > root.ext4
e2fsck -f -p root.ext4
resize2fs root.ext4 256M
echo 'nameserver 172.31.250.1' > resolv.conf
debugfs -w -R 'rm /etc/resolv.conf' root.ext4
debugfs -w -R 'write resolv.conf /etc/resolv.conf' root.ext4
debugfs -R 'cat /etc/resolv.conf' root.ext4 | cmp - resolv.conf
debugfs -w -R 'write qemu-x86_64-static /usr/bin/qemu-x86_64-static' root.ext4
debugfs -w -R 'sif /usr/bin/qemu-x86_64-static mode 0100755' root.ext4
debugfs -R 'dump /usr/bin/qemu-x86_64-static verify' root.ext4
cmp qemu-x86_64-static verify
e2fsck -f -n root.ext4
qemu-img convert -f raw -O vpc -o subformat=fixed,force_size=on root.ext4 new.vhd
qemu-img compare -f raw -F vpc root.ext4 new.vhd
mv new.vhd root.vhd
chmod 0644 vmlinuz root.vhd
TZ=UTC touch -t 202601010000 vmlinuz root.vhd
TZ=UTC zip -q -X -9 -D vm.zip vmlinuz root.vhd
```

Filesystem timestamps and VHD metadata can vary between builds.
