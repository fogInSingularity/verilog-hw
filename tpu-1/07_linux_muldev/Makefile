KERNEL = https://deb.debian.org/debian/dists/trixie/main/installer-armhf/current/images/netboot/vmlinuz
BUSYBOX = https://busybox.net/downloads/binaries/1.31.0-defconfig-multiarch-musl/busybox-armv7l

.DELETE_ON_ERROR:
.PHONY: all clean

all: build/zImage build/initramfs.cpio

build/zImage:
	mkdir -p build
	curl -fL $(KERNEL) -o $@

build/busybox:
	mkdir -p build
	curl -fL $(BUSYBOX) -o $@

build/initramfs.cpio: init build/busybox
	mkdir -p build/rootfs
	cd build/rootfs && mkdir -p bin dev proc sys tmp
	install -m 755 build/busybox build/rootfs/bin/busybox
	install -m 755 init build/rootfs/init
	cd build/rootfs && find . | cpio --quiet -o -H newc --owner=0:0 > ../initramfs.cpio

clean:
	rm -rf build
