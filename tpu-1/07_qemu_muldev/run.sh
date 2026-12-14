#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

exec ./qemu/build/qemu-system-arm \
    -M virt \
    -cpu cortex-a15 \
    -nographic \
    -nic none \
    -kernel muldev.elf
