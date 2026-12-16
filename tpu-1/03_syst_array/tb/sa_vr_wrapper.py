import numpy as np
import random

import cocotb
from cocotb.triggers import ReadOnly
from cocotb.clock import Clock

from common import wait_clk, reset

MAT_COUNT = 20


def pack(row):
    return int.from_bytes(row.tobytes(), "little")


async def send(dut, data, vld, rdy, word):
    data.value = word
    vld.value = 1

    while True:
        await ReadOnly()
        accepted = rdy.value
        await wait_clk(dut)
        if accepted == 1:
            break

    vld.value = 0


async def send_words(dut, data, vld, rdy, words, idle):
    for word in words:
        if idle:
            await wait_clk(dut, cycles=random.randint(0, 3))

        await send(dut, data, vld, rdy, word)


async def recv(dut, backpressure):
    pause = random.randint(0, 5) if backpressure else 0
    stalled_word = None

    while True:
        dut.i_c_rdy.value = int(pause == 0)
        await ReadOnly()

        valid = dut.o_c_vld.value
        word = dut.o_c.value
        if stalled_word is not None:
            assert valid == 1
            assert word == stalled_word

        await wait_clk(dut)
        if valid and pause == 0:
            dut.i_c_rdy.value = 0
            return int(word)
        if valid:
            stalled_word = word
            pause -= 1


@cocotb.test(timeout_time=5, timeout_unit="us")
@cocotb.parametrize(
    idle=[False, True],
    backpressure=[False, True]
)
async def sa_vr_wrapper_tb(dut, idle, backpressure):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    dut.i_a_vld.value = 0
    dut.i_b_vld.value = 0
    dut.i_c_rdy.value = 0

    await reset(dut)
    await wait_clk(dut)

    size = int(dut.PE_SIZE.value)
    rng = np.random.default_rng(random.getrandbits(32))
    a_words = []
    b_words = []
    expected = []

    for _ in range(MAT_COUNT):
        mat_a = rng.integers(0, 16, (size, size), dtype=np.int16)
        mat_b = rng.integers(0, 16, (size, size), dtype=np.int16)
        mat_c = mat_a @ mat_b

        a_words.extend(map(pack, mat_a.T))
        b_words.extend(map(pack, mat_b))
        expected.extend(map(pack, mat_c[::-1]))

    a_task = cocotb.start_soon(
        send_words(dut, dut.i_a, dut.i_a_vld, dut.o_a_rdy, a_words, idle)
    )
    b_task = cocotb.start_soon(
        send_words(dut, dut.i_b, dut.i_b_vld, dut.o_b_rdy, b_words, idle)
    )

    if backpressure and not idle:
        while dut.o_a_rdy.value or dut.o_b_rdy.value:
            await wait_clk(dut)
        assert dut.o_c_vld.value == 1
        await wait_clk(dut, 2 * size)

    for i, word in enumerate(expected):
        if i and not idle and not backpressure:
            assert dut.o_c_vld.value == 1, f"Gap before output word {i}"
        received = await recv(dut, backpressure)
        assert received == word, f"Wrong output word {i}"

    await a_task
    await b_task
    await wait_clk(dut, size + 1)
    assert dut.o_c_vld.value == 0

