import random

import cocotb
import numpy as np
from cocotb.clock import Clock

from common import wait_clk, reset

MAT_COUNT = 20


async def send(dut, matrices_a, matrices_b, idle):
    for mat_a, mat_b in zip(matrices_a, matrices_b):
        for col_a, row_b in zip(mat_a.T, mat_b):
            if idle:
                dut.i_a_vld.value = 0
                dut.i_b_vld.value = 0
                await wait_clk(dut, random.randint(0, 3))

            for j in range(len(row_b)):
                dut.i_a[j].value = int(col_a[j])
                dut.i_b[j].value = int(row_b[j])

            dut.i_a_vld.value = 1
            dut.i_b_vld.value = 1
            await wait_clk(dut)

    dut.i_a_vld.value = 0
    dut.i_b_vld.value = 0


async def recv(dut, expected, idle):
    for i, mat_c in enumerate(expected):
        if idle or i == 0:
            while not dut.o_c_vld.value:
                await wait_clk(dut)

        for row in mat_c[::-1]:
            assert dut.o_c_vld.value == 1
            for j, value in enumerate(row):
                assert int(dut.o_c[j].value) == value
            await wait_clk(dut)

    assert dut.o_c_vld.value == 0


@cocotb.test(timeout_time=5, timeout_unit="us")
@cocotb.parametrize(idle=[False, True])
async def sa_core_tb(dut, idle):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    dut.i_a_vld.value = 0
    dut.i_b_vld.value = 0
    await reset(dut)
    await wait_clk(dut)

    size = int(dut.PE_SIZE.value)
    shape = (MAT_COUNT, size, size)
    rng = np.random.default_rng(random.getrandbits(32))
    matrices_a = rng.integers(0, 16, shape, dtype=np.int16)
    matrices_b = rng.integers(0, 16, shape, dtype=np.int16)

    sender = cocotb.start_soon(send(dut, matrices_a, matrices_b, idle))
    await recv(dut, matrices_a @ matrices_b, idle)
    await sender
