COMMON = $(realpath ../common)
ROOT = $(realpath ../)

RTL_SRC = $(ROOT)/02_syst_array/src/pe.sv \
		  $(ROOT)/02_syst_array/src/stall.sv \
		  $(ROOT)/02_syst_array/src/sa_core.sv \
		  $(CURDIR)/src/pipe.sv \
		  $(CURDIR)/src/fifo.sv \
		  $(CURDIR)/src/sa_vr_wrapper.sv

TOP = sa_vr_wrapper
TB = sa_vr_wrapper

include $(COMMON)/common.mk
