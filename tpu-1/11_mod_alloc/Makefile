KDIR ?= /lib/modules/$(shell uname -r)/build
LD = ld.bfd

obj-m := alloc.o

.PHONY: all clangd clean

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) LD=$(LD) modules

clangd:
	$(MAKE) -C $(KDIR) M=$(CURDIR) LD=$(LD) compile_commands.json

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean
