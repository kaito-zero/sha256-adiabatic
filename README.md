# Reversible SHA-256 on an open 130 nm process

Whether energy-recovery (adiabatic, reversible) logic lowers the energy
of a SHA-256 round below static CMOS on the same process, under the
conditions a mining pipeline imposes. Both sides are measured in SPICE
with the SKY130 transistor models, and the answer comes with the three
conditions it depends on.

An independent study. The round function is the one in the QBTC ASIC
miner at https://github.com/kaito-zero/qbtc-asic-miner. The adiabatic
mapping is produced by RENESIS (Mitchell A. Thornton, SMU,
https://github.com/mitch-thornton/renesis-low-energy-circuit-synthesis,
MIT license with a patent notice for commercial use); none of its code
is included here, only the netlists it was given and the numbers it
returned.

## The result in one paragraph

On SKY130 at 1.8 V a static CMOS SHA-256 round costs 7.3 to 8.5 pJ per
evaluation. The adiabatic mapping of the same round costs 1.0 pJ of
logic dissipation at its best power-clock ramp (10 ns, a 25 MHz
pipeline) and 13 pJ at 1.25 GHz. But the reversible embedding leaves
884 garbage lines beside the 256 outputs, and a pipeline has to discard
them every cycle; discarding them costs 8.6 pJ, more than the whole CMOS
round, so an adiabatic pipeline that discards never wins. Uncomputing
them instead costs 2.1 to 3.2 times the logic and wins only below
125 MHz, by 2 to 3.6 times at 25 MHz. And that win reaches the wall only
if the power clock returns at least 85 to 94 percent of the energy it
circulates, which is three times what CMOS spends; below that, CMOS
wins at every ramp. The one reversible chip measured so far returned
about half.

Full numbers, method, validation and sensitivity: `spice-results.txt`.
What was known before: `prior-work.txt`.

## What is here

| Path | What it is |
|---|---|
| qbtc_pkg.sv, round_comb.sv | The SHA-256 round as pure combinational logic |
| synth.ys, sha256_round.blif | Yosys to a generic gate netlist, the input RENESIS was given |
| results.txt | The RENESIS runs: switched capacitance, garbage lines, Bennett cost, and where in its source each figure comes from |
| spice/cmos | Static CMOS side: liberty filter, Yosys to sky130_fd_sc_hd, Verilog to SPICE with power pins |
| spice/cells | Per-cell SPICE characterisation and the round sum |
| spice/adia | The adiabatic cell with sky130 transistors, energy against ramp |
| spice/validate | Cell sum against full-circuit SPICE on a 32-bit adder |
| spice-results.txt | The same-process comparison, the power-clock analysis, validation, sensitivity |

## Reproducing

Tools: Yosys 0.33, ngspice 42, the sky130A PDK from `ciel` (libraries
sky130_fd_sc_hd and sky130_fd_pr), RENESIS v92.6 with CUDD.

    # generic netlist for RENESIS
    yosys -q -s synth.ys
    # RENESIS, from its own tree
    PYTHONHASHSEED=0 ./csrc/renesis sha256_round.blif
    PYTHONHASHSEED=0 ./renesis --tech nor sha256_round.blif
    PYTHONHASHSEED=0 ./csrc/rsynth sha256_round.blif --mode adiabatic --stats
    PYTHONHASHSEED=0 ./csrc/rsynth sha256_round.blif --mode bennett --stats
    # static CMOS side
    cd spice/cmos
    python3 filter_liberty.py $PDK/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
    yosys -q -s synth_sky130.ys && python3 v2sp.py
    cd ../cells && python3 charac.py
    # adiabatic cell against ramp
    cd ../adia && python3 gen_cell.py
    # method check
    cd ../validate && yosys -q -s synth.ys && python3 v2sp.py && python3 tb.py && ngspice -b tb_full.sp && python3 charac_add.py

Paths inside the scripts assume the PDK at `~/.ciel/sky130A`.

## License

MIT, see LICENSE. The SKY130 PDK is Apache 2.0 and is not redistributed.
