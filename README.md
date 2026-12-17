# One SHA-256 round through adiabatic synthesis

An independent experiment. It takes the SHA-256 round function from the
QBTC ASIC miner, synthesizes it to a gate netlist, and runs it through
RENESIS, an energy-aware synthesis tool for adiabatic and reversible
logic, to see what adiabatic mapping does for a cryptographic hash.

RENESIS is by Mitchell A. Thornton and is published at
https://github.com/mitch-thornton/renesis-low-energy-circuit-synthesis
under the MIT license, with a patent notice that covers commercial use.
This repository does not include any of its code. The numbers here were
produced by running it, version 92.6, on the netlist in this repository.

## What is here

| File | What it is |
|---|---|
| qbtc_pkg.sv | The SHA-256 round function, as the miner defines it |
| round_comb.sv | The round as pure combinational logic, 288 inputs, 256 outputs |
| synth.ys | The Yosys script: 1,317 two-input gates, written as BLIF |
| sha256_round.blif | The netlist RENESIS was given |
| results.txt | Everything that came out, and where in the tool's source each figure comes from |

## The short version

The tool's headline figure for the round is a switched-capacitance budget
of 10.0 pJ a cycle against 69.1 pJ for its NOR baseline, a ratio of 0.145.
Three ISCAS-85 circuits run the same way give 0.130 to 0.184, so a hash
gets the same reduction as ordinary logic in this model. Every mapping
passed the tool's equivalence check.

That figure does not include discarding the garbage lines that making the
round reversible creates. There are 884 of them for 256 useful outputs. A
pipelined hash has to discard them every cycle, and at one output-node CV2
each that is 3.6 pJ, which is not recovered: 36 percent of the whole budget
and most of what the circuit actually dissipates. The same holds for c432,
so it is a property of the embedding rather than of SHA-256.

Not discarding them, by Bennett uncomputation, costs 3.2 times the gates
and 5.2 times the lines in the same tool. For a pipelined hash that is the
price of the adiabatic gain.

Whether the result beats a static CMOS round on the same process is not
settled here. The tool's baseline is a NOR netlist mapped onto transmission
gates, not an optimised CMOS netlist, and the comparison that would settle
it needs both in SPICE on one process.

## Reproducing

Build RENESIS and CUDD as its documentation says, then:

    yosys -q -s synth.ys
    PYTHONHASHSEED=0 ./csrc/renesis sha256_round.blif
    PYTHONHASHSEED=0 ./renesis --tech nor sha256_round.blif
    PYTHONHASHSEED=0 ./csrc/rsynth sha256_round.blif --mode adiabatic --stats
    PYTHONHASHSEED=0 ./csrc/rsynth sha256_round.blif --mode bennett --stats

Yosys 0.33. The SHA-256 round comes from
https://github.com/kaito-zero/qbtc-asic-miner.

## License

MIT, see LICENSE.
