# Linux for containers 2 for Windows ARM64

Windows ARM64 can run x86-64 Linux containers alongside native ARM64 containers.
Hyper-V boots the [same Linux 7.3.11 kernel](../README.md#build-the-kernel) as
[version 1](../README.md). The root disk includes QEMU 11.2.0 to run x86-64
programs and an updated VMPal agent.

| File | Bytes | SHA-256 |
|---|---:|---|
| [vm.zip](https://files.vmpal.com/containers/pc/aarch64/2/vm.zip) | 50,659,674 | `a5ff97021222a0f88848ea3c107fb1a6d60722672c8fb39807925ed633844236` |
| `vmlinuz` | 29,723,136 | `29e5917ef1ba55c84caebe3667b27bab882dc013a678686f1e4f0cdb710186ae` |
| `root.vhd` | 268,435,968 | `d1077586b7a8790835c86c45aefc6f339a80119d3aa0c5e1bf6083079dffc928` |
| `/usr/bin/qemu-x86_64-static` | 4,712,256 | `039b1dc828a5d2248a65ca88a487ed0593787d0a74effe581efa00253c49b256` |
| `/sbin/vagent` | 197,856 | `11f94deb569e66917b94eeaaeb246e1b5a9b1b4a6e45e9587cd47cd5e0c53124` |
| [Kernel configuration](../config) | 119,402 | `d5da3318e0bcaf71ea01283ca6f4615ab63d20edc621cef451532602e3f33799` |

## Sources and licenses

- [Release pc-aarch64-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/pc-aarch64-2) has the unmodified [QEMU source](https://download.qemu.org/qemu-11.2.0.tar.xz)
  and six Ubuntu source packages, including packaging scripts and patches.
  Verify the files with [SHA256SUMS](SHA256SUMS). [ubuntu.tsv](ubuntu.tsv) records their locations and checksums.
- [Release vm-5](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/vm-5) has the original [Alpine Linux packages](../../packages.tsv),
  [linked libraries](../../linked.tsv) and [Go module sources](../../go-modules.tsv).
  Verify those downloads separately with [the vm-5 checksums](../../SHA256SUMS).
- [Kernel source](https://github.com/huyphams/linux/tree/vmpal-v7.3.11), [configuration](../config),
  [BusyBox 1.38.0-r13](https://github.com/huyphams/busybox/tree/vmpal-1.38.0-r13),
  [licenses and notices](https://files.vmpal.com/containers/pc/aarch64/2/NOTICES.txt) and [written offer](../../../README.md#written-offer).

## Build the interpreter

Start in a clean folder on Ubuntu 26.04 ARM64 with all the assets from
[release pc-aarch64-2](https://github.com/huyphams/vmpal-linux-for-containers/releases/tag/pc-aarch64-2), including `SHA256SUMS`.
Use the following commands as an ordinary user.

```sh
sha256sum -c SHA256SUMS
sudo apt-get install --no-install-recommends build-essential python3-venv ninja-build \
    libglib2.0-dev zlib1g-dev libpixman-1-dev pkg-config xz-utils \
    curl unzip zip qemu-utils e2fsprogs
tar xf qemu-11.2.0.tar.xz
mkdir qemu-11.2.0/build-user
(
    cd qemu-11.2.0/build-user
    ../configure --target-list=x86_64-linux-user --static --without-default-features --enable-tcg \
        --enable-linux-user --disable-system --disable-tools --disable-docs --disable-werror
    ninja -j "$(nproc)" qemu-x86_64
    strip qemu-x86_64
    cp qemu-x86_64 ../../qemu-x86_64-static
)
./qemu-x86_64-static --version
readelf -h qemu-x86_64-static | grep -q 'Machine:.*AArch64'
if readelf -l -d qemu-x86_64-static | grep -Eq 'INTERP|NEEDED'; then exit 1; fi
```

The shipped build used GCC 15.2.0-16ubuntu1 and binutils 2.46-3ubuntu2.2.
QEMU uses Linux user-mode emulation with TCG. The source path appears in
assertion messages, so a different build directory can change the binary hash.

| Ubuntu source | Version | Use |
|---|---|---|
| glib2.0 | 2.88.0-1ubuntu0.1 | GLib in QEMU |
| glibc | 2.43-2ubuntu2.9 | C library, math and startup code in QEMU |
| sysprof | 50.0-1 | Sysprof capture library in QEMU |
| gcc-15 | 15.2.0-16ubuntu1 | GCC runtime |
| pcre2 | 10.46-1ubuntu0.1 | GLib build dependency |
| musl | 1.2.5-3build1 | C library in the VMPal agent |

To inspect or modify a library, extract its source with `dpkg-source -x` and the
corresponding `.dsc` file. For example, to rebuild GLib on an ARM64 machine with
the Ubuntu source repositories enabled, run the following commands in a clean
build environment. Install the resulting ARM64 packages there before rebuilding
QEMU in a fresh build directory to relink it.

```sh
dpkg-source -x glib2.0_2.88.0-1ubuntu0.1.dsc
cd glib2.0-2.88.0
sudo apt-get build-dep .
dpkg-buildpackage -b -uc -us
```

## Assemble the root disk

Start in the directory containing the rebuilt `qemu-x86_64-static`. The following
commands take the kernel and base filesystem from version 1 and copy VMPal's
own agent from the version 2 disk. The agent is a separate executable.
It was built with Ubuntu's `musl-gcc` using `-O2 -static` and then stripped.

```sh
set -eu
curl -fLo vm-1.zip https://files.vmpal.com/containers/pc/aarch64/1/vm.zip
echo '85377eb2f7ffa94ec7665e337dee3e3966e93e2919b220c7a555de514bb8683b  vm-1.zip' | sha256sum -c -
curl -fLo vm-2.zip https://files.vmpal.com/containers/pc/aarch64/2/vm.zip
echo 'a5ff97021222a0f88848ea3c107fb1a6d60722672c8fb39807925ed633844236  vm-2.zip' | sha256sum -c -
unzip -p vm-2.zip root.vhd > published.vhd
qemu-img convert -f vpc -O raw published.vhd published.ext4
debugfs -R 'dump /sbin/vagent vagent' published.ext4
echo '11f94deb569e66917b94eeaaeb246e1b5a9b1b4a6e45e9587cd47cd5e0c53124  vagent' | sha256sum -c -
unzip -q vm-1.zip vmlinuz root.vhd
qemu-img convert -f vpc -O raw root.vhd root.ext4
debugfs -w -R 'rm /sbin/vagent' root.ext4
for path in /sbin/vagent /usr/bin/qemu-x86_64-static; do
    file=$(basename "$path")
    debugfs -w -R "write $file $path" root.ext4
    debugfs -w -R "sif $path mode 0100755" root.ext4
    debugfs -R "dump $path verify-$file" root.ext4
    cmp "$file" "verify-$file"
    debugfs -R "stat $path" root.ext4 | grep -q 'Mode: *0755'
done
e2fsck -fn root.ext4
qemu-img convert -f raw -O vpc -o subformat=fixed,force_size=on root.ext4 new.vhd
qemu-img compare -f raw -F vpc root.ext4 new.vhd
mv new.vhd root.vhd
chmod 0644 vmlinuz root.vhd
TZ=UTC touch -t 202601010000 vmlinuz root.vhd
TZ=UTC zip -q -X -9 -D vm.zip vmlinuz root.vhd
```

Filesystem timestamps and VHD metadata can vary between builds.
