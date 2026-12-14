import random

import cocotb
from cocotb.triggers import Timer, RisingEdge, ReadOnly
from cocotb.clock import Clock

from common import wait_clk, reset


DEPTH = 4


async def send(dut, data):
    dut.i_vld.value = 1
    dut.i_data.value = data

    while True:
        await RisingEdge(dut.clk)
        if dut.o_rdy.value == 1:
            break
    dut.i_vld.value = 0


async def receive(dut):
    dut.i_rdy.value = 1

    while True:
        await RisingEdge(dut.clk)
        if dut.o_vld.value == 1 and dut.i_rdy.value == 1:
            data = dut.o_data.value
            break

    dut.i_rdy.value = 0

    return data


@cocotb.test
async def fifo_tb(dut):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    await reset(dut)

    q = []
    for i in range(DEPTH):
        q.append(random.randint(0, 128))

    for i in range(DEPTH):
        await send(dut, q[i])

    for i in range(DEPTH):
        data = await receive(dut)
        assert data == q[i]
