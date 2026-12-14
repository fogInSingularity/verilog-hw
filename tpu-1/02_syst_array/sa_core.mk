COMMON = $(realpath ../common)

RTL_SRC = $(PWD)/src/pe.sv \
		  $(PWD)/src/sa_core.sv \
		  $(PWD)/src/stall.sv
TOP = sa_core
TB = sa_core_tb

include $(COMMON)/common.mk
