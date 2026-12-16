import cocotb
from cocotb.clock import Clock

from common import wait_clk, reset


@cocotb.test
async def pe_tb(dut):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    dut.i_a_vld.value = 0
    dut.i_b_vld.value = 0
    dut.i_last.value = 0
    dut.i_shift.value = 0
    await reset(dut)
    await wait_clk(dut)

    for idle in range(3):
        dut.i_a.value = 1
        dut.i_b.value = 1
        dut.i_c.value = 67
        dut.i_shift.value = 1
        dut.i_a_vld.value = 1
        dut.i_b_vld.value = 1
        dut.i_last.value = 0
        await wait_clk(dut)
        assert dut.o_c.value == 67

        dut.i_shift.value = 0
        dut.i_a_vld.value = 0
        dut.i_b_vld.value = 0
        await wait_clk(dut, idle)
        assert dut.o_c.value == 67

        dut.i_a.value = 2
        dut.i_b.value = 3
        dut.i_a_vld.value = 1
        dut.i_b_vld.value = 1
        dut.i_last.value = 1
        await wait_clk(dut)
        assert dut.o_c.value == 7

        dut.i_a.value = 4
        await wait_clk(dut)
        assert dut.o_c.value == 12

        dut.i_a_vld.value = 0
        dut.i_b_vld.value = 0
        dut.i_last.value = 0
        dut.i_c.value = 42
        dut.i_shift.value = 1
        await wait_clk(dut)
        assert dut.o_c.value == 42
