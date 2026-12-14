#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

make -s
exec ../07_qemu_muldev/qemu/build/qemu-system-arm \
    -M virt,highmem=off \
    -cpu cortex-a15 \
    -m 256M \
    -nographic \
    -nic none \
    -kernel build/zImage \
    -initrd build/initramfs.cpio \
    -append 'console=ttyAMA0 rdinit=/init quiet'
