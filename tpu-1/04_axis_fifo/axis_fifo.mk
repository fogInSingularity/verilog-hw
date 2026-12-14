COMMON = $(realpath ../common)
ROOT = $(realpath ../)

RTL_SRC = $(ROOT)/03_syst_array/src/pipe.sv \
		  $(ROOT)/03_syst_array/src/fifo.sv \
		  $(CURDIR)/src/axis_fifo.sv

TOP = axis_fifo
TB = axis_fifo_tb

include $(COMMON)/common.mk
