import logging
import random

import cocotb
from cocotb.clock import Clock
from cocotbext.axi import AxiStreamBus, AxiStreamFrame, AxiStreamSink, AxiStreamSource

from common import reset, wait_clk

FRAME_COUNT = 20


def get_rand_bit():
    while True:
        yield random.randint(0, 1)

async def check_bus(dut):
    stalled_word = None
    while True:
        await wait_clk(dut)

        dut.s_axis_tstrb.value = dut.s_axis_tkeep.value

        if stalled_word is not None:
            assert dut.m_axis_tvalid.value == 1
            assert dut.fifo_out.value == stalled_word

        stalled_word = None
        if dut.m_axis_tvalid.value and not dut.m_axis_tready.value:
            stalled_word = dut.fifo_out.value


@cocotb.test(timeout_time=10, timeout_unit="us")
@cocotb.parametrize(
    idle=[False, True], 
    backpressure=[False, True]
)
async def axis_fifo_tb(dut, idle, backpressure):
    clock = Clock(dut.clk, 1, "ns").start(start_high=False)
    cocotb.start_soon(clock)

    logging.getLogger("cocotb.axis_fifo.s_axis").setLevel(logging.WARNING)
    logging.getLogger("cocotb.axis_fifo.m_axis").setLevel(logging.WARNING)

    source = AxiStreamSource(
        AxiStreamBus.from_prefix(dut, "s_axis"), dut.clk, dut.rst_n, reset_active_level=False
    )
    sink = AxiStreamSink(
        AxiStreamBus.from_prefix(dut, "m_axis"), dut.clk, dut.rst_n, reset_active_level=False
    )

    cocotb.start_soon(check_bus(dut))

    await reset(dut)

    if idle:
        source.set_pause_generator(get_rand_bit())
    if backpressure:
        sink.set_pause_generator(get_rand_bit())

    frames = []
    for _ in range(FRAME_COUNT):
        length = random.randint(1, 128)
        frame = AxiStreamFrame(
            random.randbytes(length),
            tid=random.getrandbits(len(dut.s_axis_tid)),
            tdest=random.getrandbits(len(dut.s_axis_tdest)),
            tuser=random.getrandbits(len(dut.s_axis_tuser)),
        )
        frames.append(frame)
        await source.send(frame)

    for expected in frames:
        received = await sink.recv()
        assert received == expected

    await wait_clk(dut, int(dut.DEPTH.value) + 1)
    assert sink.empty()
    assert dut.m_axis_tvalid.value == 0
