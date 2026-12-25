# FPGA Timing from the First Path Up — example code

Companion code for the book **FPGA Timing from the First Path Up** by Marcus Kellner: small VHDL designs, the Tcl scripts that build and measure them with Vivado, and the reports behind the numbers of the book.

The listings of the book come from these files, and each has the name of its file.

## What you need

- Vivado. The book uses 2025.2, and the free edition is enough. Other versions give slightly different numbers.
- Linux, or Windows with WSL. The Tcl scripts themselves run everywhere; only the small shell scripts around them need `bash`.
- For the four simulations in `tests/*.sh`: GHDL, for example from the [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build), with a C compiler and zlib (`sudo apt install gcc zlib1g-dev`).

No board is necessary.

## Quick start

```sh
git clone https://github.com/ayoub-ac/fpga-timing-from-the-first-path-up.git
cd fpga-timing-from-the-first-path-up
export VIVADO=~/Xilinx/2025.2/Vivado          # the folder of your installation

bash tools/experiments.sh                     # the list of all experiments
bash tools/experiments.sh 18-floorplan        # repeat one of them
python3 tools/synth.py 02-pair                # one build: resources and timing
bash tests/monitor.sh                         # a simulation with GHDL
```

The experiments write into `results/`, over the files that are there. Afterwards, `git diff --stat results` shows where your numbers are different from ours. Some experiments need minutes, others hours.

Behind each experiment there are Tcl scripts. `bash tools/viv.sh SCRIPT ARGUMENTS` starts one of them in an empty folder and shows only the lines with results and errors; the complete log is in `out/log/`. The first comment of a script says which arguments it takes.

## For your own projects

These files are made to be copied:

| File | What | Chapter |
|---|---|---|
| `tools/flow.tcl` | A complete build with a checkpoint after each stage, and a stop when something is wrong | 8 |
| `tools/rtlcheck.tcl` | Questions for an elaborated design | 9 |
| `tools/why.tcl` | `why` groups the failing paths by their reason, `common` counts the cells that they share | 18, 19 |
| `tools/daily.tcl` | Slow memories, a report card, a comparison of two builds | 24 |
| `tools/init.py` | What a LUT calculates, from its INIT value | 2 |
| `tools/bitread.py` | The header and the packets of a bitstream | 20 |

## Where is the experiment of a chapter?

| Chapter | Scripts | Results |
|---|---|---|
| 1, 3 | `chip.tcl`, `hop.tcl`, `route.tcl`, `wires.tcl`, `fan.tcl`, `spread.tcl`, `mesh.tcl` | `chip/`, `hop.csv`, `wires*.csv`, `route-*.csv`, `fan.csv`, `spread.csv` |
| 2 | `synth.py 02-`, `pack.tcl`, `init.py` | `reports/02-*`, `pack/` |
| 4, 5 | `clocks.tcl`, `bufg.tcl`, `io.tcl` | `bufg/`, `io.csv` |
| 6, 7 | `synth.py 06- 07-`, `place.tcl` | `reports/`, `place.csv` |
| 8 | `flow.tcl`, `project.tcl`, `project2.tcl`, `tests/test_flow.sh` | `project/` |
| 9 | `elab.tcl`, `tests/bugs.py`, `tests/generics.sh`, `tests/loop.tcl` | `bugs.json`, `generics.txt`, `rtlcheck.txt` |
| 10 | `synth.py 10-`, `keep.tcl`, `retime.tcl`, `synthopt.tcl` | `keep.txt`, `retime.txt`, `synthopt.txt` |
| 11 | `cons.tcl`, `scope.tcl`, `badxdc.tcl` | `cons/` |
| 12 | `steps.tcl`, `estimate.tcl`, `runs.tcl`, `strategies.tcl`, `incremental.tcl`, `newruns.tcl` | `steps/`, `runs/`, `strategies.txt` |
| 13, 14 | `sweep.tcl`, `onepath.tcl`, `repair.tcl` | `sweep/`, `onepath/` |
| 15 | `holdfix.tcl`, `holdla.tcl`, `skew.tcl`, `jitter.tcl`, `arst.tcl`, `after_delay.tcl` | `hold/`, `skew.csv`, `jitter*.csv` |
| 16 | `cdc.tcl`, `gray.tcl`, `edges.tcl`, `multi.tcl` | `cdc/` |
| 17 | `pins.tcl`, `taps.tcl` | `pins/` |
| 18 | `monitor.tcl`, `pblock.tcl`, `why.tcl` | `monitor/`, `pblock/` |
| 19 | `case.tcl`, `checkpoints.tcl`, `whatif.tcl`, `slacks.tcl` | `case/` |
| 20 | `bits.tcl`, `bitread.py` | `bits/` |
| 21 | `ila.tcl`, `ilacpu.tcl` | `ila/` |
| 22 | `bd.tcl`, `ipfifo.tcl`, `iplock.tcl` | `ip/` |
| 23 | `power.sh`, `checks.tcl` | `power/`, `checks/` |
| 24 | `daily.tcl`, `dailytest.tcl` | `daily/` |

Some designs are wrong on purpose, for example `rtl/sins.vhd` and the first steps of `rtl/monitor.vhd`. The book says which.

## Layout

| Folder | What |
|---|---|
| `rtl/` | The designs, one entity per file, and their constraints |
| `rtl/volume1/` | The logic analyzer and the FIFO from the first volume, [FPGA Design from the First Flip-Flop Up](https://github.com/ayoub-ac/fpga-design-from-the-first-flip-flop-up) |
| `rtl/cpu/` | The processor from the third volume, [RISC-V from the First Instruction Up](https://github.com/ayoub-ac/risc-v-from-the-first-instruction-up), and in `steps/` its versions of Chapter 19 |
| `tools/` | The scripts |
| `tests/` | Test benches, the list of builds (`builds.py`), and in `ask/` the commands that the book puts to a finished design |
| `results/` | What the scripts have written on our computer, so that you can compare it with yours |

Nothing here was measured on a board. All times are those of the timing analysis.

## Errata and questions

Corrections to the book are listed in this repository's [issues](https://github.com/ayoub-ac/fpga-timing-from-the-first-path-up/issues). If you find an error in the book or the code, please open an issue with the page or listing number.

## License

The code is released under the [MIT license](LICENSE). The reports in `results/` were written by Vivado.

AMD, Artix, UltraScale+ and Vivado are trademarks of Advanced Micro Devices, Inc. This project is independent and is not affiliated with, endorsed by, or sponsored by it.
