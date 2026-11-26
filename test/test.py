import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge

HALF_PERIODS = [1911, 1703, 1517, 1432, 1276, 1136, 1012, 956]

SEGMENTS = [
    0b0111001,
    0b1011110,
    0b1111001,
    0b1110001,
    0b0111101,
    0b1110111,
    0b1111100,
    0b1011000,
]

SETTLE = 6


def audio(dut):
    return (dut.uo_out.value.to_unsigned() >> 7) & 1


def segments(dut):
    return dut.uo_out.value.to_unsigned() & 0x7F


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 1, unit="us").start())
    await FallingEdge(dut.clk)
    dut.ui_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    await FallingEdge(dut.clk)


async def hold(dut, keys):
    dut.ui_in.value = keys
    for _ in range(SETTLE):
        await FallingEdge(dut.clk)


async def cycles_until_toggle(dut):
    level = audio(dut)
    for count in range(1, 5000):
        await FallingEdge(dut.clk)
        if audio(dut) != level:
            return count
    raise AssertionError("audio never toggled")


async def assert_note(dut, note):
    assert segments(dut) == SEGMENTS[note], (
        f"note {note}: display {segments(dut):07b}, expected {SEGMENTS[note]:07b}"
    )
    await cycles_until_toggle(dut)
    for _ in range(2):
        measured = await cycles_until_toggle(dut)
        assert measured == HALF_PERIODS[note], (
            f"note {note}: half period {measured}, expected {HALF_PERIODS[note]}"
        )


async def assert_silent(dut, cycles=4000):
    for _ in range(cycles):
        await FallingEdge(dut.clk)
        assert dut.uo_out.value.to_unsigned() == 0, "output active with no key held"


@cocotb.test()
async def test_idle_after_reset(dut):
    await start(dut)
    await assert_silent(dut)


@cocotb.test()
async def test_every_key(dut):
    await start(dut)
    for note in range(8):
        await hold(dut, 1 << note)
        await assert_note(dut, note)
        await hold(dut, 0)
        await assert_silent(dut, 100)


@cocotb.test()
async def test_first_key_is_held(dut):
    await start(dut)
    for first, second in [(2, 0), (2, 6), (7, 0), (0, 7)]:
        await hold(dut, 1 << first)
        await hold(dut, (1 << first) | (1 << second))
        await assert_note(dut, first)
        await hold(dut, 0)


@cocotb.test()
async def test_lowest_wins_when_pressed_together(dut):
    await start(dut)
    for keys, expected in [(0b10100000, 5), (0b11111111, 0), (0b10001000, 3)]:
        await hold(dut, keys)
        await assert_note(dut, expected)
        await hold(dut, 0)


@cocotb.test()
async def test_next_key_after_release(dut):
    await start(dut)
    await hold(dut, 1 << 4)
    await hold(dut, (1 << 4) | (1 << 6) | (1 << 1))
    await assert_note(dut, 4)
    await hold(dut, (1 << 6) | (1 << 1))
    await assert_note(dut, 1)
    await hold(dut, 1 << 6)
    await assert_note(dut, 6)
    await hold(dut, 0)
    await assert_silent(dut, 100)


@cocotb.test()
async def test_reset_while_playing(dut):
    await start(dut)
    await hold(dut, 1 << 5)
    await cycles_until_toggle(dut)
    dut.rst_n.value = 0
    await assert_silent(dut, 100)
    dut.rst_n.value = 1
    for _ in range(SETTLE):
        await FallingEdge(dut.clk)
    await assert_note(dut, 5)
