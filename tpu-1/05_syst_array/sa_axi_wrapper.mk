COMMON = $(realpath ../common)
ROOT = $(realpath ../)

VERILOG_INCLUDE_DIRS += $(COMMON)
CUSTOM_COMPILE_DEPS += $(COMMON)/axi.svh

RTL_SRC = $(ROOT)/02_syst_array/src/pe.sv \
		  $(ROOT)/02_syst_array/src/stall.sv \
		  $(ROOT)/02_syst_array/src/sa_core.sv \
		  $(ROOT)/03_syst_array/src/pipe.sv \
		  $(ROOT)/03_syst_array/src/fifo.sv \
		  $(ROOT)/03_syst_array/src/sa_vr_wrapper.sv \
		  $(CURDIR)/src/sa_lsu_rd.sv \
		  $(CURDIR)/src/sa_lsu_wr.sv \
		  $(CURDIR)/src/sa_lsu.sv \
		  $(CURDIR)/src/sa_axi_wrapper.sv

TOP = sa_axi_wrapper
TB = sa_axi_wrapper_tb

include $(COMMON)/common.mk
