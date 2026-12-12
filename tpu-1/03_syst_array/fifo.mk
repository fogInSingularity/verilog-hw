COMMON = $(realpath ../common)

RTL_SRC = $(CURDIR)/src/pipe.sv $(CURDIR)/src/fifo.sv
TOP = fifo
TB = fifo_tb

override export PYTHONPATH := $(CURDIR)/tb:$(COMMON)$(if $(PYTHONPATH),:$(PYTHONPATH))

include $(COMMON)/common.mk

ifeq ($(SIM),verilator)
# VPI exposes the whole ready array, so Verilator flags the per-stage dependencies as a loop.
override COMPILE_ARGS += -Wno-UNOPTFLAT
endif
