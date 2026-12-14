#!/bin/bash

git clone --branch v11.1.4 --depth 1 https://github.com/qemu/qemu.git
git -C qemu apply ../muldev.patch

