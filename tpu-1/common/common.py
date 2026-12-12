import cocotb
from cocotb.triggers import Timer, RisingEdge, ReadOnly
from cocotb.clock import Clock


async def wait_clk(dut, cycles=1):
    for i in range(cycles):
        await RisingEdge(dut.clk)
    await Timer(1, "ps")


async def reset(dut):
    dut.rst_n.value = 0
    await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
