import numpy as np
import random

import cocotb
from cocotb.triggers import ReadOnly
from cocotb.clock import Clock

from common import wait_clk, reset

MAT_SIZE = 4
STALL = 2 * (MAT_SIZE - 1)
RND_N = 20
TIMEOUT_NS = 600

def gen_diag(diag):
    mat = np.zeros((MAT_SIZE, MAT_SIZE), dtype=np.int16)
    for i in range(MAT_SIZE):
        mat[i][i] = diag[i]
    return mat

def gen_random():
    mat = np.zeros((MAT_SIZE, MAT_SIZE), dtype=np.int16)
    for i in range(MAT_SIZE):
        mat[i][i] = random.randint(0, 16)
    return mat


async def matmul(dut, mat_a, mat_b):
    await wait_clk(dut)

    for i in range(MAT_SIZE):
        stall = random.randint(0, 3)
        if stall:
            dut.i_a_vld.value = 0
            dut.i_b_vld.value = 0
            await wait_clk(dut, cycles=stall)

        for j in range(MAT_SIZE):
            dut.i_a[j].value = int(mat_a[j][i])
            dut.i_b[j].value = int(mat_b[i][j])

        dut.i_a_vld.value = 1
        dut.i_b_vld.value = 1
        await wait_clk(dut)

    dut.i_a_vld.value = 0
    dut.i_b_vld.value = 0

    await wait_clk(dut, STALL)

    mat_c = np.zeros((MAT_SIZE, MAT_SIZE))

    dut.i_unload.value = 1
    for i in reversed(range(MAT_SIZE)):
        await ReadOnly()
        assert dut.o_c_vld.value == 1
        for j in range(MAT_SIZE):
            mat_c[i][j] = dut.o_c[j].value
        await wait_clk(dut)
        dut.i_unload.value = 0

    await ReadOnly()
    assert dut.o_c_vld.value == 0

    return mat_c


@cocotb.test(timeout_time=TIMEOUT_NS, timeout_unit="ns")
async def sa_core_tb(dut):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    await reset(dut)

    await wait_clk(dut, 1)

    mat_i = gen_diag([1 for i in range(MAT_SIZE)])
    mat_a = mat_i.copy()
    mat_b = mat_i.copy()

    mat_c = await matmul(dut, mat_a, mat_b)
    assert np.array_equal(mat_c, mat_a @ mat_b)

    for i in range(RND_N):
        mat_a = gen_random()
        mat_b = gen_random()

        mat_c = await matmul(dut, mat_a, mat_b)
        assert np.array_equal(mat_c, mat_a @ mat_b)

    await wait_clk(dut, 10)
