CC = gcc
CFLAGS ?= -Wall -Wextra

.PHONY: all clean

all: check_mem.bin

check_mem.bin: check_mem.c cmds.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -o $@ $< $(LDLIBS)

clean:
	$(RM) check_mem.bin

