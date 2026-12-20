# A SKY130 technology file for RENESIS, and what SPICE says about the model

## Extraction

All on sky130_fd_pr, tt corner, 1.8 V, the sizing the tgate cell uses
(nfet w=1.0 um, pfet w=2.0 um, l=0.15 um). Decks in extract/.

| Parameter | tgate_sl6 (shipped) | tgate_sky130 (extracted) | How |
|---|---:|---:|---|
| c_dev_ff | 1.70 | 2.16 | gate charge of one TG control pair, S/D at mid-rail, gates ramped 0 to 1.8 V, Q/V |
| r_on_ohm | 10,000 | 3,200 | mean of the DC on-resistance over the 0.1 to 1.7 V swing; 0.74 kohm at the rails, 10.3 kohm at mid-rail |
| c_out_ff | 3.40 | 1.68 | liberty D-pin capacitance of sky130_fd_sc_hd__dfxtp_1 (a PO feeding a register) |
| v | 1.1 | 1.8 | sky130 core supply |
| c_diff_ff | (not modelled) | 0.86 | off TG, one channel terminal ramped 0 to 1.8 V, Q/V |

The shipped 10 kohm happens to match the mid-rail worst case closely; the
mean over a full adiabatic swing is about a third of it.

## The decks, with real models

The decks --spice-gen writes carry stub level-1 models and say so. With the
stubs replaced by sky130_fd_pr devices at the extraction sizing, c_out put
on both rails of every primary output (the model bills it; the deck as
written has no output load), and the four power clocks measured over the
steady cycles:

c17 (22 pass devices, 2 gates, both gates are POs):

| Ramp (ns) | Dissipated per cycle (fJ) | Delivered on the up-ramps (fJ) |
|---:|---:|---:|
| 1 | 3.68 | 66.4 |
| 3 | 1.54 | 65.3 |
| 10 | 1.11 | 65.1 |
| 30 | 1.55 | 65.4 |
| 100 | 3.00 | 66.5 |

The up-ramp energy is what the clock has to charge, i.e. half the
capacitance it swings times V squared. 65.1 fJ at 10 ns means about 40 fF
swung per cycle.

The model, with the extracted c_dev and c_out and nothing else, bills
10.9 fJ of CV2 for c17, which is the two PO loads (3.36 fF). Removing the
PO loads from the deck drops the up-ramp energy by 5.5 fJ, which is exactly
half of 3.36 fF times 1.8 squared, so the part the model bills is measured
correctly. The rest, 59.6 fJ, is charge the model does not bill: 36.8 fF.

22 devices times 2 channel terminals times the extracted 0.86 fF is
37.8 fF, within 3 percent. The missing term is diffusion on the channel
terminals, which sit on nodes the power clock drives (the clock rail,
series-internal nodes, the gate outputs) and are charged every cycle
whether or not the device conducts.

## The term, added

A per-terminal diffusion term, c_diff_ff, in both energy_report
implementations:

    c_cycle += mult * devices_structural * 2 * c_diff

It defaults to zero. Every shipped technology file is unchanged:
tgate_sl6 gives 0.707608 pJ on c432 and 1.57978 pJ on c1355, as before.
With tgate_sky130 the C engine and the Python driver agree to the last
printed digit (c17 0.133488 pJ; c432 6.10364 pJ uncapped, 6.27679 pJ
capped).

The model figures are the capped ones, since `--spice-gen` writes the capped
map (690 devices for c432).

| Circuit | Model, no diffusion | Model, with c_diff | SPICE (2 x up-ramp) | Model / SPICE |
|---|---:|---:|---:|---:|
| c17 | 0.0109 pJ | 0.1335 pJ | 0.1302 pJ | 1.03 |
| c432 | 2.43 pJ | 6.28 pJ | 6.02 pJ | 1.04 |
| chain, two levels | | 0.2843 pJ | 0.2207 pJ | 1.29 |

c432 SPICE: up-ramp energy 3.010 pJ per cycle at a 10 ns ramp, 2.992 pJ at
40 ns. With the diffusion term the model is within 3 to 4 percent of SPICE
on c17 and c432; without it, it sees 8 percent of c17's circulating charge
and 40 percent of c432's.

Correction, 2026-12-20: an earlier version of this table gave c432 as
6.10 pJ, ratio 1.01. That was the uncapped figure; the deck is the capped
map, and the right comparison is 6.28 pJ, ratio 1.04.

Correction, 2026-12-20, later the same day: every figure in this table was
measured on the decks as generated, and in those decks the pMOS bulk floats.
The generator writes it as `VDDB` inside the `RNS_TG` subcircuit, which is not
a port and is not declared `.global`, so ngspice gives every instance its own
unconnected bulk node. The technology file's constants were extracted with the
bulk tied, so the fair comparison ties it too (`.global VDDB`):

| Circuit | SPICE, bulk floating | SPICE, bulk tied | Model, with c_diff | Model / tied |
|---|---:|---:|---:|---:|
| c17 | 0.130 pJ | 0.150 pJ | 0.1335 pJ | 0.89 |
| c432 | 6.02 pJ | 7.09 pJ | 6.28 pJ | 0.89 |
| chain, two levels | 0.221 pJ | 0.272 pJ | 0.284 pJ | 1.04 |

With the bulk tied the model is about 11 percent low on c17 and c432 and
4 percent high on the chain: a narrower spread than the floating figures
gave. The stranded-charge floor below is still there with the bulk tied, and
larger (c432: 2.49 pJ at 10 ns, 2.07 pJ at 40 ns). A per-gate breakdown, with
the bulk tied, is in https://github.com/kaito-zero/renesis-ledger

The term is a first-order estimate, not an exact count. It bills two
terminals for every device, every cycle, but with the input values in the
deck only 28 of c17's 44 terminals sit on nodes that swing, so the close
agreement on c17 and c432 also covers charge the term does not model,
probably the channel charge of conducting devices. On the two-level chain
it is 29 percent high. Treat it as a starting point.

## Why it matters

For the logic's own dissipation the omission is mild, since the clock
rail drives many of those terminals directly through no series
resistance. For the clock generator it is the whole story: what a
resonant power clock loses is a fraction of what it circulates, and on
c17 the model sees one twelfth of that. On c432 it sees two fifths. Any
recovery-efficiency analysis built on cv2_cycle_pJ is optimistic by that
factor.

## A second finding: the 4-phase tgate pipeline is not adiabatic past its first level

The same decks also give the energy actually dissipated, which the model
puts at cv2_cycle times a ramp factor, with nonadiabatic_residue 0 for the
tgate families. If the dissipation is adiabatic it falls as the ramp slows,
until leakage takes over.

| Circuit | Levels | 1 ns | 3 ns | 10 ns | 30 ns | 40 ns | 100 ns |
|---|---:|---:|---:|---:|---:|---:|---:|
| c17 | 1 | 3.68 fJ | 1.54 fJ | 1.11 fJ | 1.55 fJ | | 3.00 fJ |
| chain (below) | 2 | | 12.5 fJ | 8.18 fJ | | 8.02 fJ | |
| c432 | many | | | 1.713 pJ | | 1.507 pJ | |

c17 behaves: four times slower, about three times less, then leakage. The
two-level circuit stops falling at about 8 fJ. c432 stops falling at about
1.5 pJ, a quarter of the energy it circulates, and that floor is not in the
model.

The circuit used to find out why is decks/chain.v: y = ((a^b)&(c^d)) ^
((e^f)|(g^h)). The mapper builds it in two levels: two gates on PHI0 reading
the primary inputs, and y on PHI1 reading their outputs.

The cause is the clock order. Under the 4-phase scheme the decks use, PHI0
falls (20 to 30 in units of the ramp) while PHI1 is still high. The PHI0
outputs are the gate voltages of y's transmission gates, so those devices
turn off with y's rail charged to 1.8 V and no path back to the clock. PHI1
then falls into an open switch. The charge on y stays there until the next
cycle turns the same devices on with PHI1 at 0 V, and then goes all at
once, non-adiabatically. Every gate past the first level does this every
cycle.

The check is to change nothing but the clock order. Retractile ordering
(Hall, 1992): phases rise in level order and fall in reverse, so each gate
recovers before its inputs go away. For the chain, PHI0 rises, PHI1 rises,
PHI1 falls, then PHI0 falls; same devices, same loads, same decks
otherwise (retractile/).

| Ramp | 4-phase (as generated) | Retractile | Circulating, both |
|---:|---:|---:|---:|
| 3 ns | 12.5 fJ | 5.9 fJ | 110 fJ |
| 10 ns | 8.18 fJ | 3.10 fJ | 109 fJ |
| 40 ns | 8.02 fJ | 3.71 fJ (leakage) | 109 fJ |

At 10 ns, 62 percent of what the as-generated deck dissipates is stranded
charge. The size is predictable: the stranded node is y's charged rail,
c_out 1.68 fF plus the diffusion of the two transmission-gate terminals on
it, 1.72 fF, so about 3.4 fF, and half CV squared at 1.8 V is 5.5 fJ. The
measured difference is 5.1 fJ.

So a cost term exists that the model can compute from what it already
has: for every gate whose inputs are produced on an earlier phase, half the
capacitance of its output rail times V squared, per cycle. Or the deck
generator can emit retractile timing for circuits shallow enough to afford
it, at the cost of one evaluation per two-times-depth ramps instead of one
per period. Either way, the tgate figures for anything deeper than one
level are currently optimistic on dissipation, and on c432 by about the
whole adiabatic budget.

## Reproduce

`repro/` re-creates every figure here on a clean machine with one command:

    cd repro && python3 run_all.py            c17, chain, extraction: about 4 minutes
    python3 run_all.py --full                 adds c432: about 25 minutes more

It needs python3, ngspice and the sky130 models, and prints each measurement
next to the recorded value; `repro/README.md` has the setup and
`repro/reference/results.txt` the full output on my side. An unmodified v92.6
writes the same c17 and c432 decks given only the technology file. It maps the
chain to three levels rather than two, because the patched mapper counts
diffusion in its cost, and that three-level map shows the same floor
(33.8, 17.7 and 14.1 fJ at 3, 10 and 40 ns).

The files the results above came from:

    extract/extract.sp, extract/ron_dc.sp     the five parameters
    tools/sky130ize.py                        a --spice-gen deck to a sky130 measurement deck;
                                              the model library is an argument or $SKY130_LIB
    decks/                                    c17, chain and c432 at several ramps, with logs
    retractile/make_retractile.py             the same chain deck, clock order changed
    tgate_sky130.json                         the technology file
    renesis-c_diff.patch                      the c_diff_ff term, C and Python, default off

ngspice 42, sky130A from ciel, RENESIS v92.6 at 9ff5161.
