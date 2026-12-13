COMMON = $(realpath ../common)

RTL_SRC = $(CURDIR)/src/pipe.sv $(CURDIR)/src/fifo.sv
TOP = fifo
TB = fifo_tb

include $(COMMON)/common.mk
