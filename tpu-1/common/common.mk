SIM ?= verilator
TOPLEVEL_LANG = verilog
WAVES ?= 1

VERILOG_SOURCES += $(RTL_SRC)
COCOTB_TOPLEVEL = $(TOP)
COCOTB_TEST_MODULES = $(TB)

ifeq ($(SIM), verilator)
	EXTRA_ARGS += --trace --trace-structs
endif

export PYTHONPATH=tb:$PYTHONPATH

include $(shell cocotb-config --makefiles)/Makefile.sim

