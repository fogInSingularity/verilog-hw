import cocotb
from cocotb.triggers import Timer, RisingEdge, ReadOnly
from cocotb.clock import Clock

from common import wait_clk, reset


@cocotb.test
async def pe_tb(dut):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    await reset(dut)

    for i in range(3):
        cocotb.log.info(f"stall: {i}")

        await wait_clk(dut)

        dut.i_a.value = 1
        dut.i_a_vld.value = 1

        dut.i_b.value = 1
        dut.i_b_vld.value = 1

        await wait_clk(dut)

        dut.i_a_vld.value = 0
        dut.i_b_vld.value = 0

        await wait_clk(dut, cycles=i)

        dut.i_a.value = 2
        dut.i_a_vld.value = 1

        dut.i_b.value = 3
        dut.i_b_vld.value = 1

        await wait_clk(dut)

        dut.i_a_vld.value = 0
        dut.i_b_vld.value = 0

        dut.i_c.value = 67

        await wait_clk(dut)

        dut.i_unload.value = 1

        await ReadOnly()
        assert dut.o_c.value == 7

        await wait_clk(dut, 1)

        dut.i_unload.value = 0

        await ReadOnly()
        assert dut.o_c.value == 67

    await Timer(5, "ns")
