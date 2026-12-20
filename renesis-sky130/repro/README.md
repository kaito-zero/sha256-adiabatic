# Re-creating the two RENESIS measurements (v92.6)

Files and one script to re-create, on a clean machine, what I reported in
issue #1 (the follow-up comment) and PR #2 of
mitch-thornton/renesis-low-energy-circuit-synthesis:

1. the energy model does not bill the diffusion capacitance of the pass
   devices' channel terminals, which is most of what the power clocks swing;
2. in the 4-phase tgate pipeline, every gate past the first level strands its
   output charge each cycle, so dissipation stops falling as the ramp slows.

Both are differences between the model's figures and SPICE on the decks that
`--spice-gen` writes. Nothing here crashes the tool.

## Run

    python3 run_all.py                       c17, chain, extraction: about 4 minutes
    python3 run_all.py --full                adds c432 at 10 and 40 ns: about 25 minutes more
    python3 run_all.py --lib /path/to/sky130.lib.spice
    python3 run_all.py --renesis /path/to/renesis-low-energy-circuit-synthesis

Needs python3 and ngspice on the PATH, and the SKY130 device models:

    pip install ciel
    ciel enable --pdk-family sky130 -l sky130_fd_pr 354ca965b3ea7bc881dc849e27f00d1e1d7a2376

That puts the library at ~/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice,
which is where the script looks unless `--lib` or `$SKY130_LIB` says otherwise.

`--renesis` is optional. It runs `csrc/renesis` from that checkout with
`--tech-dir tech --tech tgate_sky130`, prints the model's own figures, and
checks that `--spice-gen` writes the decks in `decks/`. An unmodified v92.6
works: the technology file in `tech/` is all it needs.

The script prints each measurement next to the value I recorded. Everything it
writes goes to `out/`.

## What is measured

`tools/sky130ize.py` takes a deck exactly as `--spice-gen` wrote it and

- replaces the stub level-1 models with sky130_fd_pr devices at the sizing the
  technology file was extracted at (nfet w=1.0, pfet w=2.0, l=0.15 um),
- puts c_out (1.68 fF) on both rails of every primary output, since the model
  bills it and the generated deck has no output load,
- rescales the power-clock ramp,
- integrates v*i of the four clock sources over the steady cycles:
  `e_diss` is the net energy they deliver (dissipated), `e_up` the energy they
  deliver while ramping up (half C V^2 of what they swing, plus loss).

The primary inputs stay at the fixed values the generated deck gives them.

## 1. Charge the model does not bill

Twice the up-ramp energy at a 10 ns ramp, against the model's `capped` cycle
energy (`--spice-gen` writes the capped map):

| Circuit | Devices | SPICE | v92.6 | ratio | with c_diff_ff | ratio |
|---|---:|---:|---:|---:|---:|---:|
| c17 | 22 | 0.1302 pJ | 0.0109 pJ | 0.08 | 0.1335 pJ | 1.03 |
| c432 | 690 | 6.019 pJ | 2.432 pJ | 0.40 | 6.277 pJ | 1.04 |
| chain, two levels | 40 | 0.2207 pJ | | | 0.2843 pJ | 1.29 |
| chain, as v92.6 maps it | 75 | 0.3318 pJ | 0.0264 pJ | 0.08 | | |

On c17 the part the model does bill is measured correctly: removing the output
loads from the deck drops the up-ramp energy by 5.52 fJ, and half of 3.36 fF
times 1.8 V squared is 5.44 fJ. The rest is charge on the channel terminals of
the pass devices, which sit on nodes the clock drives.

`renesis-c_diff.patch` (the engine part of PR #2) adds a per-terminal term,

    c_cycle += mult * devices_structural * 2 * c_diff

with `c_diff_ff` 0.86 fF extracted in `extract/extract.sp`. It defaults to
zero, so the shipped technology files give the same numbers as before.

Two things to know about that term:

- A correction to the PR text. It compares c432 at 6.10 pJ against 6.02 pJ in
  SPICE, ratio 1.01. 6.10 is the uncapped figure. The deck is the capped map
  (690 devices), whose figure is 6.277 pJ, so the ratio is 1.04.
- It is a first-order estimate, not an exact count. It bills two terminals
  for every device, every cycle. With the input values in the deck, 28 of
  c17's 44 terminals sit on nodes that swing, so the close agreement there
  also covers charge the term does not model, probably the channel charge of
  conducting devices. On the two-level chain the same term is 29 percent
  high.

With a non-zero `c_diff_ff` the mapper's choice can change, because the term
enters its cost: for `decks/chain.v` an unmodified v92.6 writes
`decks/chain_v926.sp` (three levels, 75 devices) and the patched build writes
`decks/chain.sp` (two levels, 40 devices). c17 and c432 map the same either
way.

## 2. Stranded charge past the first level

Dissipated energy per cycle as the ramp slows. If the loss is adiabatic it
falls with the ramp until leakage takes over.

| Circuit | Levels | 1 ns | 3 ns | 10 ns | 30 ns | 40 ns | 100 ns |
|---|---:|---:|---:|---:|---:|---:|---:|
| c17 | 1 | 3.68 fJ | 1.54 fJ | 1.11 fJ | 1.55 fJ | | 3.00 fJ |
| chain, two levels | 2 | | 12.54 fJ | 8.18 fJ | | 8.02 fJ | |
| the same, retractile clocks | 2 | | 5.92 fJ | 3.11 fJ | | 3.71 fJ | |
| chain, as v92.6 maps it | 3 | | 33.82 fJ | 17.67 fJ | | 14.08 fJ | |
| c432 | 4 | | | 1713 fJ | | 1507 fJ | |

c17 falls and then leaks. Everything deeper stops falling. c432 stops at about
a quarter of what its clocks circulate.

The chain is `decks/chain.v`: y = ((a^b)&(c^d)) ^ ((e^f)|(g^h)). In the
two-level map the first-level gates are on PHI0 and y is on PHI1. PHI0 falls
while PHI1 is still high, so y's transmission gates turn off with y's rail at
1.8 V and no path back to the clock; PHI1 then falls into an open switch, and
the next cycle the charge goes at once when the devices turn on with PHI1 at
0 V.

`tools/make_retractile.py` changes nothing but the clock order (PHI0 up, PHI1
up, PHI1 down, PHI0 down). The difference at 10 ns is 5.07 fJ; half C V^2 of
the stranded rail (c_out plus two terminals of diffusion, 3.40 fF) is 5.51 fJ.

So a term the model can compute from what it has: for every gate whose inputs
come from an earlier phase, half the capacitance of its output rail times V
squared, per cycle. The other option is to change the timing the generated
deck uses.

## Regenerating the decks from RENESIS

From a v92.6 checkout, with `T` the `tech/` directory here:

    csrc/renesis --tech-dir T --tech tgate_sky130 --spice-gen c17   bench/isc/c17.isc
    csrc/renesis --tech-dir T --tech tgate_sky130 --spice-gen c432  bench/c432.v
    csrc/renesis --tech-dir T --tech tgate_sky130 --spice-gen chain decks/chain.v

The first two come out identical to `decks/c17.sp` and `decks/c432.sp`. The
third is `decks/chain_v926.sp` unmodified and `decks/chain.sp` with the patch.

Then, for any of them:

    python3 tools/sky130ize.py c17.sp c17_10ns.sp 10 4 1.68
    ngspice -b c17_10ns.sp

The arguments are the ramp in ns, the number of steady cycles to measure, and
the output load in fF. The last line of the log is the result.

## Files

    run_all.py                 runs everything and prints the tables
    decks/                     decks as --spice-gen wrote them, and chain.v
    tech/tgate_sky130.json     the technology file (same as PR #2)
    renesis-c_diff.patch       the c_diff_ff term, C and Python (same as PR #2)
    tools/sky130ize.py         a --spice-gen deck to a sky130 measurement deck
    tools/make_retractile.py   the same chain deck with the clock order changed
    extract/                   the decks behind c_dev_ff, c_diff_ff and r_on_ohm
    reference/results.txt      the output of run_all.py --full on my side

## Versions

RENESIS v92.6 at 9ff5161 (C engine, CUDD 3.0.0). ngspice 42. sky130A from ciel
at 354ca965, sky130_fd_pr, tt corner, 27 C. Ubuntu 24.04.

Kaito
