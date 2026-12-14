import logging
import random

import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from cocotbext.axi import AxiBus, AxiLiteBus, AxiLiteMaster, AxiRam

from common import reset, wait_clk

CTRL = 0x00
STATUS = 0x04
A_ADDR = 0x08
B_ADDR = 0x0C
C_ADDR = 0x10

MAT_COUNT = 20


def get_rand_bit():
    while True:
        yield random.randint(0, 1)


async def setup(dut):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    logging.getLogger("cocotb.sa_top.m_axi").setLevel(logging.WARNING)
    logging.getLogger("cocotb.sa_top.s_axil").setLevel(logging.WARNING)

    ram = AxiRam(
        AxiBus.from_prefix(dut, "m_axi"), dut.clk, dut.rst_n,
        reset_active_level=False, size=2**len(dut.m_axi_araddr)
    )
    master = AxiLiteMaster(
        AxiLiteBus.from_prefix(dut, "s_axil"), dut.clk, dut.rst_n, reset_active_level=False
    )

    await reset(dut)
    await wait_clk(dut)
    return ram, master


@cocotb.test(timeout_time=1, timeout_unit="us")
async def sa_csr_tb(dut):
    _, master = await setup(dut)
    assert await master.read_dwords(CTRL, 5) == [0] * 5

    for channel, value in ((master.write_if.w_channel, 0x12345678),
                           (master.write_if.aw_channel, 0xABCDEF00)):
        channel.pause = True
        write = cocotb.start_soon(master.write_dword(A_ADDR, value))
        await wait_clk(dut, 5)
        assert dut.s_axil_bvalid.value == 0
        channel.pause = False
        await write
        assert await master.read_dword(A_ADDR) == value

    await master.write_dword(STATUS, 1)
    await master.write_dword(CTRL, 0)
    assert await master.read_dword(STATUS) == 0

    await master.write_dwords(A_ADDR, [0x1000, 0x2000, 0x3000])
    master.write_if.b_channel.pause = True
    master.read_if.r_channel.pause = True
    start = cocotb.start_soon(master.write_dword(CTRL, 1))
    await RisingEdge(dut.s_axil_bvalid)
    status = cocotb.start_soon(master.read_dword(STATUS))
    await RisingEdge(dut.s_axil_rvalid)
    while not dut.o_irq.value:
        assert dut.s_axil_bvalid.value == 1
        assert dut.s_axil_rvalid.value == 1
        assert dut.s_axil_rdata.value == 1
        await wait_clk(dut)

    await wait_clk(dut)
    assert dut.o_irq.value == 0
    master.write_if.b_channel.pause = False
    master.read_if.r_channel.pause = False
    await start
    assert await status == 1
    assert await master.read_dword(STATUS) == 0


@cocotb.test(timeout_time=5, timeout_unit="us")
@cocotb.parametrize(
    idle=[False, True],
    backpressure=[False, True]
)
async def sa_top_tb(dut, idle, backpressure):
    ram, master = await setup(dut)

    if idle:
        master.write_if.aw_channel.set_pause_generator(get_rand_bit())
        master.write_if.w_channel.set_pause_generator(get_rand_bit())
        master.read_if.ar_channel.set_pause_generator(get_rand_bit())
        ram.read_if.r_channel.set_pause_generator(get_rand_bit())
    if backpressure:
        master.write_if.b_channel.set_pause_generator(get_rand_bit())
        master.read_if.r_channel.set_pause_generator(get_rand_bit())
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

        await master.write_dword(A_ADDR, a_addr)
        await master.write_dword(B_ADDR, b_addr)
        await master.write_dword(C_ADDR, c_addr)
        assert await master.read_dwords(A_ADDR, 3) == [a_addr, b_addr, c_addr]

        ram.write_if.b_channel.pause = True
        await master.write_dword(CTRL, 1)
        assert await master.read_dword(STATUS) == 1
        ram.write_if.b_channel.pause = False

        await RisingEdge(dut.o_irq)
        await wait_clk(dut)
        assert dut.o_irq.value == 0
        assert await master.read_dword(STATUS) == 0
        assert ram.read(c_addr, mat_c.nbytes) == mat_c[::-1].tobytes()
