import logging
import random

import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotbext.axi import AxiBus, AxiRam

from common import reset, wait_clk

MAT_COUNT = 20


def get_rand_bit():
    while True:
        yield random.randint(0, 1)


async def start(dut, a_addr, b_addr, c_addr):
    dut.i_a_addr.value = a_addr
    dut.i_b_addr.value = b_addr
    dut.i_c_addr.value = c_addr
    dut.i_start_p.value = 1
    await wait_clk(dut)
    dut.i_start_p.value = 0
    dut.i_a_addr.value = 0
    dut.i_b_addr.value = 0
    dut.i_c_addr.value = 0


async def check_bursts(dut, size, a_addr, b_addr, c_addr):
    word_bytes = len(dut.m_axi_wstrb)
    reads = []
    writes = []
    words = 0

    while not dut.o_done_p.value:
        assert dut.o_busy.value == 1

        if len(reads) == 1:
            assert dut.m_axi_arvalid.value == 1
            assert dut.m_axi_araddr.value == b_addr

        if dut.m_axi_arvalid.value and dut.m_axi_arready.value:
            reads.append(int(dut.m_axi_araddr.value))
            assert dut.m_axi_arid.value == 0
            assert dut.m_axi_arlen.value == size - 1
            assert 2 ** int(dut.m_axi_arsize.value) == word_bytes
            assert dut.m_axi_arburst.value == 1

        if not writes:
            assert dut.m_axi_awvalid.value == (words > 0 or dut.m_axi_wvalid.value)
            if dut.m_axi_awvalid.value:
                assert dut.m_axi_awaddr.value == c_addr

        if dut.m_axi_awvalid.value and dut.m_axi_awready.value:
            writes.append(int(dut.m_axi_awaddr.value))
            assert dut.m_axi_awlen.value == size - 1
            assert 2 ** int(dut.m_axi_awsize.value) == word_bytes
            assert dut.m_axi_awburst.value == 1

        if dut.m_axi_wvalid.value and dut.m_axi_wready.value:
            words += 1
            assert dut.m_axi_wlast.value == (words == size)
            assert dut.m_axi_wstrb.value == (1 << word_bytes) - 1

        response = dut.m_axi_bvalid.value and dut.m_axi_bready.value
        await wait_clk(dut)
        assert dut.o_done_p.value == response

    assert dut.o_busy.value == 0
    assert reads == [a_addr, b_addr]
    assert writes == [c_addr]
    assert words == size


@cocotb.test(timeout_time=5, timeout_unit="us")
@cocotb.parametrize(
    idle=[False, True],
    backpressure=[False, True]
)
async def sa_axi_wrapper_tb(dut, idle, backpressure):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    logging.getLogger("cocotb.sa_axi_wrapper.m_axi").setLevel(logging.WARNING)
    ram = AxiRam(
        AxiBus.from_prefix(dut, "m_axi"), dut.clk, dut.rst_n,
        reset_active_level=False, size=2**len(dut.m_axi_araddr)
    )

    dut.i_start_p.value = 0
    await reset(dut)
    await wait_clk(dut)

    if idle:
        ram.read_if.r_channel.set_pause_generator(get_rand_bit())
        ram.write_if.b_channel.set_pause_generator(get_rand_bit())
    if backpressure:
        ram.read_if.ar_channel.set_pause_generator(get_rand_bit())
        ram.write_if.aw_channel.set_pause_generator(get_rand_bit())
        ram.write_if.w_channel.set_pause_generator(get_rand_bit())

    size = int(dut.PE_SIZE.value)
    rng = np.random.default_rng(random.getrandbits(32))

    for _ in range(MAT_COUNT):
        mat_a = rng.integers(0, 16, (size, size), dtype=np.int16)
        mat_b = rng.integers(0, 16, (size, size), dtype=np.int16)
        mat_c = mat_a @ mat_b

        a_addr, b_addr, c_addr = random.sample(range(0, ram.size, mat_a.nbytes), 3)
        ram.write(a_addr, mat_a.T.tobytes())
        ram.write(b_addr, mat_b.tobytes())

        await start(dut, a_addr, b_addr, c_addr)
        await check_bursts(dut, size, a_addr, b_addr, c_addr)

        assert ram.read(c_addr, mat_c.nbytes) == mat_c[::-1].tobytes()

    await wait_clk(dut)
    assert dut.o_done_p.value == 0
