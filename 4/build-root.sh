#!/bin/sh
set -e
here=$(cd "$(dirname "$0")" && pwd)
work=${1:-/build}
arch=${ARCH:-aarch64}
target=${TARGET:-mac}
[ "$arch" = arm64 ] && arch=aarch64
tools=$here/out
[ "$target" = pc ] && { tools=$here/out/pc-$arch; ROOT_ONLY=1; }
# The engine's builds fail without these.
if [ -n "$ROOT_ONLY" ]; then
    for tool in buildkitd buildctl buildbridge; do
        [ -f "$tools/$tool" ] || { echo "$tools/$tool is missing: build it first (see CLAUDE.md, build-buildkit.sh)"; exit 1; }
    done
fi
cd "$work"
releases=https://dl-cdn.alpinelinux.org/alpine/latest-stable/releases/$arch
curl -sf -o latest-releases.yaml "$releases/latest-releases.yaml"
release=$(grep -m1 -E '^ +file: alpine-minirootfs' latest-releases.yaml | awk '{print $2}')
sha=$(awk -v f="$release" '$1 == "file:" { found = ($2 == f) } found && $1 == "sha256:" { print $2; exit }' latest-releases.yaml)
[ -f "$release" ] || curl -sfL -o "$release" "$releases/$release"
echo "$sha  $release" | sha256sum -c - || exit 1
rm -rf root && mkdir root && tar xzf "$release" -C root
cp /etc/resolv.conf root/etc/
# Rosetta runs the PC's x86_64 root on a Mac only with /proc there (a --privileged builder); unmounted before mkfs.
mount -t proc proc root/proc 2>/dev/null || true
# e2fsprogs-extra: resize2fs for AgentOSEnvironment.mountScript.
docker=; [ -n "$ROOT_ONLY" ] || docker=docker
chroot root /bin/sh -c "apk update -q && apk upgrade -q && apk add -q crun iptables ip6tables iproute2-minimal socat e2fsprogs e2fsprogs-extra tar zstd busybox-static tini-static $docker build-base linux-headers"
cp "$here/agent/vagent.c" "$here/agent/vroot.c" root/tmp/
chroot root /bin/sh -c 'gcc -O2 -static -o /sbin/vagent /tmp/vagent.c && gcc -O2 -static -o /sbin/vroot /tmp/vroot.c && strip /sbin/vagent /sbin/vroot'
chroot root /bin/sh -c 'apk del -q build-base linux-headers && rm -rf /var/cache/apk/* /tmp/vagent.c /tmp/vroot.c'
umount root/proc 2>/dev/null || true
[ -z "$(ls -A root/proc)" ] || { echo "root/proc isn't empty: it would go into the root disk"; exit 1; }
# Must be static: a dynamic BusyBox would load the container's libc under vroot.
grep -q ld-musl root/bin/busybox.static && { echo "root/bin/busybox.static isn't static"; exit 1; }
# Apple's NAT until udhcpc writes the VM's own: the builder's 127.0.0.53 means nothing in the VM.
if [ "$target" = pc ]; then echo 'nameserver 172.31.250.1' > root/etc/resolv.conf
else echo 'nameserver 192.168.64.1' > root/etc/resolv.conf; fi
# Built from source on the Mac: Alpine's BuildKit is older and lacks fixes.
for tool in buildkitd buildctl buildbridge; do
    if [ -f "$tools/$tool" ]; then install -m 0755 "$tools/$tool" "root/usr/bin/$tool"
    else echo "warning: out/$tool is missing, so this root disk has none"; fi
done
echo "root: $(du -sh root | cut -f1); vagent: $(stat -c %s root/sbin/vagent) bytes"
if [ "$target" = pc ]; then
    # Whole 2 MiB units; a fixed VHD takes its full size on the PC.
    disk=$tools/root.ext4
    kib=$(du -sk root | cut -f1)
    size=$(( (kib * 5 / 4 + 65536) / 2048 * 2048 + 2048 ))
    rm -f "$disk" "$tools/root.vhd"
    truncate -s ${size}K "$disk"
    mkfs.ext4 -q -F -L root -d root "$disk"
    qemu-img convert -f raw -O vpc -o subformat=fixed,force_size=on "$disk" "$tools/root.vhd"
    ls -la "$disk" "$tools/root.vhd"
    exit 0
fi
rm -f "$here/out/root.ext4"
truncate -s 1G "$here/out/root.ext4"
mkfs.ext4 -q -F -L root -d root "$here/out/root.ext4"
[ -n "$ROOT_ONLY" ] && { ls -la "$here/out/root.ext4"; exit 0; }
[ -f "$here/out/data.img" ] || truncate -s 16G "$here/out/data.img"
[ -f "$here/out/bundles.tar" ] && [ -f "$here/out/images.tar" ] && { ls -la "$here/out"; exit 0; }

rm -rf bundles && mkdir bundles
for image in alpine nginx:alpine postgres:alpine; do
    name=${image%%:*}
    docker pull -q "$image" >/dev/null
    id=$(docker create "$image")
    mkdir -p "bundles/$name/rootfs"
    docker export "$id" | tar x -C "bundles/$name/rootfs"
    docker rm "$id" >/dev/null
    docker image inspect "$image" --format '{{json .Config}}' >"bundles/$name/image-config.json"
done
tar cf "$here/out/bundles.tar" bundles
docker save alpine nginx:alpine postgres:alpine -o "$here/out/images.tar"
ls -la "$here/out"
