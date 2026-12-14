COMMON = $(realpath ../common)
ROOT = $(realpath ../)

VERILOG_INCLUDE_DIRS += $(COMMON)
CUSTOM_COMPILE_DEPS += $(COMMON)/axi.svh $(COMMON)/axil.svh

RTL_SRC = $(ROOT)/02_syst_array/src/pe.sv \
		  $(ROOT)/02_syst_array/src/stall.sv \
		  $(ROOT)/02_syst_array/src/sa_core.sv \
		  $(ROOT)/03_syst_array/src/pipe.sv \
		  $(ROOT)/03_syst_array/src/fifo.sv \
		  $(ROOT)/03_syst_array/src/sa_vr_wrapper.sv \
		  $(ROOT)/05_syst_array/src/sa_lsu_rd.sv \
		  $(ROOT)/05_syst_array/src/sa_lsu_wr.sv \
		  $(ROOT)/05_syst_array/src/sa_lsu.sv \
		  $(ROOT)/05_syst_array/src/sa_axi_wrapper.sv \
		  $(COMMON)/axil_slave.sv \
		  $(CURDIR)/src/sa_csr.sv \
		  $(CURDIR)/src/sa_top.sv

TOP = sa_top
TB = sa_top_tb

include $(COMMON)/common.mk
