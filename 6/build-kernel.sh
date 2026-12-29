#!/bin/bash
set -e
here=$(cd "$(dirname "$0")" && pwd)
work=${1:-/build}
arch=${ARCH:-arm64}
target=${TARGET:-mac}
case "$target-$arch" in
    mac-arm64) kernel_arch=arm64; image=arch/arm64/boot/Image; out=$here/out/Image; config_out=$here/kernel-config-arm64 ;;
    pc-x86_64) kernel_arch=x86_64; image=arch/x86/boot/bzImage; mkdir -p "$here/out/pc-x86_64"
               out=$here/out/pc-x86_64/vmlinuz; config_out=$here/kernel-config-pc-x86_64 ;;
    pc-aarch64|linux-x86_64)
        if [ "$target" = pc ]; then kernel_arch=arm64; image=arch/arm64/boot/Image
        else kernel_arch=x86_64; image=arch/x86/boot/bzImage; fi
        mkdir -p "$here/out/$target-$arch"
        out=$here/out/$target-$arch/vmlinuz
        port_config=$here/kernel-config-$target-$arch ;;
    *) echo "Unsupported kernel target: $target-$arch"; exit 1 ;;
esac
mkdir -p "$work" && cd "$work"
apt-get update -q >/dev/null
apt-get install -y -q build-essential flex bison bc libssl-dev libelf-dev cpio xz-utils curl jq >/dev/null
# Hyper-V's kernels (pc) take a new version only after it ran on a PC.
version=7.4
[ "$target" = pc ] && version=7.3.11
version=${KERNEL_VERSION:-$version}
if [ ! -d "linux-$version" ]; then
    base=https://cdn.kernel.org/pub/linux/kernel/v${version%%.*}.x
    curl -sfL -o "linux-$version.tar.xz" "$base/linux-$version.tar.xz"
    curl -sfL -o sha256sums.asc "$base/sha256sums.asc"
    grep " linux-$version.tar.xz\$" sha256sums.asc | sha256sum -c -
    tar xJf "linux-$version.tar.xz"
fi
# The same source, configuration and compiler give the same file.
export KBUILD_BUILD_USER=builder KBUILD_BUILD_HOST=vmpal
KBUILD_BUILD_TIMESTAMP=$(LC_ALL=C date -u -r "linux-$version/Makefile")
export KBUILD_BUILD_TIMESTAMP
# Keep Hyper-V and virtio vsock transports separate. The two builds can share one clean source tree.
if [ -n "${port_config:-}" ]; then
    obj="$work/build-$target-$arch"
    mkdir -p "$obj"
    cp "$port_config" "$obj/.config"
    make -C "linux-$version" ARCH="$kernel_arch" O="$obj" olddefconfig >/dev/null
    required="BPF_UNPRIV_DEFAULT_OFF HARDENED_USERCOPY NETFILTER_XTABLES_LEGACY SECCOMP FUSE_FS EXT4_FS OVERLAY_FS VSOCKETS"
    if [ "$target" = pc ]; then
        required="$required EFI_STUB ACPI ARM64_4K_PAGES HYPERV_VMBUS HYPERV_STORAGE HYPERV_NET HYPERV_VSOCKETS BLK_DEV_SD SERIAL_AMBA_PL011_CONSOLE"
        other=VIRTIO_VSOCKETS
    else
        required="$required VIRTIO_VSOCKETS VIRTIO_BLK VIRTIO_FS VIRTIO_PCI VIRTIO_CONSOLE VIRTIO_NET KVM_GUEST"
        other=HYPERV_VSOCKETS
    fi
    for option in $required; do
        grep -qx "CONFIG_$option=y" "$obj/.config" || { echo "Missing CONFIG_$option"; exit 1; }
    done
    if grep -qx "CONFIG_$other=y" "$obj/.config"; then echo "Unexpected CONFIG_$other"; exit 1; fi
    make -C "linux-$version" ARCH="$kernel_arch" O="$obj" -j"$(nproc)" "$(basename "$image")"
    cp "$obj/$image" "$out"
    cp "$obj/.config" "$port_config"
    exit 0
fi
curl -sfL -o "config-$kernel_arch" "https://raw.githubusercontent.com/apple/containerization/main/kernel/config-$kernel_arch"
curl -sfL -o check-config.sh https://raw.githubusercontent.com/moby/moby/master/contrib/check-config.sh
cd "linux-$version"
cp "../config-$kernel_arch" .config
make ARCH=$kernel_arch olddefconfig >/dev/null
# Docker's iptables: on 7.x they need the legacy xtables options too.
for option in NETFILTER_XTABLES_LEGACY IP_NF_IPTABLES_LEGACY IP6_NF_IPTABLES_LEGACY IP_NF_IPTABLES IP_NF_FILTER IP_NF_MANGLE \
    IP_NF_NAT IP_NF_TARGET_MASQUERADE IP_NF_RAW IP_NF_TARGET_REDIRECT IP6_NF_IPTABLES IP6_NF_FILTER IP6_NF_MANGLE \
    IP6_NF_NAT IP6_NF_TARGET_MASQUERADE IP6_NF_RAW NF_TABLES_INET NF_TABLES_IPV4 NF_TABLES_IPV6 NFT_COMPAT NFT_NAT \
    NFT_MASQ NFT_CT NFT_REDIR NETFILTER_XT_MATCH_ADDRTYPE NETFILTER_XT_MATCH_CONNTRACK NETFILTER_XT_TARGET_MASQUERADE \
    NETFILTER_XT_NAT NETFILTER_XT_MARK BRIDGE_NETFILTER BRIDGE_VLAN_FILTERING LRU_GEN LRU_GEN_ENABLED VIRTIO_BALLOON \
    PAGE_REPORTING; do
    scripts/config -e $option
done
# Hardening: containers run as root in the VM.
for option in BPF_UNPRIV_DEFAULT_OFF HARDENED_USERCOPY; do
    scripts/config -e $option
done
# A test client that logs two lines every second.
scripts/config -d PPS_CLIENT_KTIMER
# Built in (no modules, no initramfs). hv_sock must be vsock's only transport; the root disk is always /dev/pmem0.
if [ "$target" = pc ]; then
    for option in HYPERVISOR_GUEST PARAVIRT HYPERV HYPERV_VMBUS HYPERV_UTILS HYPERV_BALLOON HYPERV_STORAGE HYPERV_NET HYPERV_VSOCKETS \
        SCSI BLK_DEV_SD SCSI_FC_ATTRS VSOCKETS MEMORY_BALLOON PAGE_REPORTING ACPI ACPI_NFIT LIBNVDIMM BLK_DEV_PMEM \
        SERIAL_8250 SERIAL_8250_CONSOLE X86_X2APIC SMP FUSE_FS EXT4_FS OVERLAY_FS; do
        scripts/config -e $option
    done
    for option in VIRTIO_VSOCKETS VIRTIO_VSOCKETS_COMMON VMWARE_VMCI_VSOCKETS HYPERV_KEYBOARD FB_HYPERV DRM_HYPERV \
        HID_HYPERV_MOUSE MODULES; do
        scripts/config -d $option
    done
    scripts/config --set-val NR_CPUS 256
fi
make ARCH=$kernel_arch olddefconfig >/dev/null
echo "Docker's check-config.sh, what's still missing (optional ones left out):"
bash ../check-config.sh .config 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep missing |
    grep -v -E 'SELINUX|APPARMOR|BTRFS|zfs|zpool|IPVS|IP_VS|FTP|TFTP|DUMMY|ESP|GHASH' || echo "  nothing"
required="BPF_UNPRIV_DEFAULT_OFF HARDENED_USERCOPY NETFILTER_XTABLES_LEGACY"
[ "$target" = pc ] && required="$required HYPERV HYPERV_STORAGE HYPERV_NET HYPERV_VSOCKETS HYPERV_BALLOON BLK_DEV_PMEM ACPI_NFIT SERIAL_8250_CONSOLE FUSE_FS"
for option in $required; do
    grep -q "^CONFIG_$option=y" .config || { echo "CONFIG_$option didn't stay on"; exit 1; }
done
if [ "$target" = pc ]; then
    grep -q "^CONFIG_VIRTIO_VSOCKETS=y" .config && { echo "CONFIG_VIRTIO_VSOCKETS stayed on: hv_sock wouldn't be vsock's transport"; exit 1; }
fi
make ARCH=$kernel_arch -j"$(nproc)" "$(basename $image)" >"$work/kbuild-$target-$arch.log" 2>&1 || { tail -30 "$work/kbuild-$target-$arch.log"; exit 1; }
cp "$image" "$out"
cp .config "$config_out"
echo "Linux $version ($target, $arch): $(stat -c %s $image) bytes"
