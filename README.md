# APB Register Bank Verification

A SystemVerilog testbench for a four-register APB slave. The project checks register behavior across addresses, byte strobes, reset, and error responses, with a reference-model scoreboard, protocol assertions, and functional coverage.

## Design under test

The slave has four 32-bit registers at `0x00`, `0x04`, `0x08`, and `0x0C`. Reset clears them to zero. Writes update only the bytes selected by `PSTRB`; reads return the stored value. An unmapped address raises `PSLVERR`, and an unmapped write leaves the registers unchanged. `PREADY` is always high, so this design has no wait states. `PPROT` is accepted on the bus but does not affect register behavior.

## Verification setup

| Component | Role |
| --- | --- |
| `apb_if.sv` | APB signals and DUT, driver, and monitor modports |
| `apb_transaction.sv` / `apb_generator.sv` | Transaction fields, constraints, and random stimulus generation |
| `apb_driver.sv` | Converts mailbox transactions into APB SETUP and ACCESS cycles |
| `apb_monitor.sv` | Captures completed transfers and sends them to the checkers |
| `apb_scoreboard.sv` | Maintains an independent register model and checks read data and `PSLVERR` |
| `apb_coverage.sv` | Samples address × operation/strobe coverage |
| `apb_assertions.sv` | Checks APB phase sequencing, control stability, and read strobes |
| `apb_env.sv` / `tb_top.sv` | Connects the components and runs the directed regression |

The driver passes each transaction's `PSTRB` to the bus unchanged. This keeps an illegal read strobe visible to the assertion instead of silently correcting the stimulus.

## Directed regression

The current `tb_top.sv` queues **214 transfers**. It checks reset values at all four addresses; all **16 strobe masks at each address** using different old and new byte values; reads after each masked write; register independence; zero and all-ones data; and an invalid read/write at `0x10` followed by reads of all valid registers to check for side effects.

The functional coverage cross has **16 defined bins**: four addresses × four transfer categories (`read`, `write_none`, `write_partial`, `write_full`). This is a category cross, not 16 individual strobe masks. The directed regression hit **16/16 bins**.

Four assertions check: SETUP is followed by ACCESS; `PENABLE` goes low after a completed ACCESS; address, direction, protection, strobe, and (for writes) write data stay stable from SETUP to ACCESS; and read transfers use `PSTRB == 0`.

**Verified result:** 214 monitored transfers, 16/16 defined cross bins hit, and no scoreboard or assertion errors with Verilator 5.052. The generator implements constrained random transactions, but this 214-transfer regression uses directed stimulus.

## Run

Use a Verilator version with the covergroup support used here (tested with 5.052):

```sh
verilator --binary -j 4 --timing --assert --coverage --trace \
  --timescale 1ns/1ps --top-module tb_top \
  apb_if.sv apb_slave.sv apb_transaction.sv apb_generator.sv \
  apb_driver.sv apb_monitor.sv apb_scoreboard.sv apb_coverage.sv \
  apb_env.sv apb_assertions.sv tb_top.sv

./obj_dir/Vtb_top
```

The simulation writes `apb_wave.vcd` for waveform inspection and `coverage.dat` for coverage results in the directory where you run the executable. The test waits for the scoreboard to process all 214 transactions before calling `$finish`.
