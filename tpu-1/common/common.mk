SIM ?= verilator
SIM_BUILD = sim_build/$(SIM)/$(TOP)
TOPLEVEL_LANG = verilog
WAVES ?= 1

VERILOG_SOURCES += $(RTL_SRC)
COCOTB_TOPLEVEL = $(TOP)
COCOTB_TEST_MODULES = $(TB)

ifeq ($(SIM), verilator)
	COMPILE_ARGS += -Wno-UNOPTFLAT
	EXTRA_ARGS += --trace --trace-structs
endif

export PYTHONPATH := tb:$(COMMON):$(PYTHONPATH)

include $(shell cocotb-config --makefiles)/Makefile.sim

