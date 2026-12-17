# Reversible SHA-256 on an Open 130 nm Process: Where Adiabatic Logic Wins, and What the Power Clock Has to Return

Kaito (kaito-zero), December 2026. Draft.

## Abstract

Adiabatic logic recovers the energy that static CMOS dissipates on every switch, and reversible embeddings are the way to run it without erasing bits. Whether that helps a proof-of-work hash is a question with a long history of hopeful answers and few measurements. This paper measures it. One SHA-256 round is implemented twice on the SkyWater 130 nm open process: as static CMOS on the sky130_fd_sc_hd library, and as a dual-rail transmission-gate adiabatic circuit produced by an energy-aware reversible synthesis tool. Both are characterised in SPICE with the same transistor models and the same loads. The static round costs 7.3 to 8.5 pJ per evaluation. The adiabatic round's logic dissipates 1.0 pJ at its best power-clock ramp, a seven-fold reduction. Three effects stand between that figure and a working miner. The reversible embedding leaves 884 garbage lines beside the 256 outputs, and a pipeline that discards them every cycle pays 8.6 pJ to do so, more than the whole static round, so a discarding adiabatic pipeline never wins. Uncomputing the garbage instead costs 2.1 to 3.2 times the logic and wins only at pipeline rates of 125 MHz and below, by 2 to 3.6 times at 25 MHz. And the energy the logic circulates through its power clock is three times what static CMOS spends, so the gain reaches the supply only if the clock generator returns 85 to 94 percent of it; below that, static CMOS wins at every ramp. The one reversible chip whose recovery has been reported returned about half. The method is validated against full-circuit SPICE on a 32-bit adder, its sensitivity to load and device sizing is given, and everything needed to reproduce it is released.

## 1. Introduction

A proof-of-work miner is a machine for turning energy into SHA-256 evaluations, and its economics reduce to joules per hash. Static CMOS pays at least half CV squared for every node it switches, and that cost does not fall with cleverness, only with smaller capacitance and lower voltage. Adiabatic logic offers something different: it charges and discharges nodes slowly, through a ramped supply, so that the energy stored on a node is returned to the supply rather than dumped to ground. Done perfectly, dissipation per switch falls as the ramp gets slower, with no floor but leakage and the Landauer cost of whatever information the circuit erases.

That last clause is where the difficulty lives. Adiabatic charge recovery only works if the circuit does not erase: a gate that overwrites its output without knowing the old value has nowhere to return the old charge to except ground. So a fully adiabatic circuit has to be logically reversible, and making an irreversible function such as a hash round reversible means carrying extra outputs, the garbage, that preserve what the function would have thrown away. A hash is, by design, the most information-destroying function in common use. It is therefore the natural hard case for the approach, and the natural place to ask whether the promise survives contact with a real process.

Vaire Computing's Ice River test chip, reported in 2025, showed adiabatic logic with on-chip energy recovery working in silicon, with about 30 percent less energy than a conventional implementation of the same function and about half of the circulated energy recovered. A hybrid adiabatic SHA-256 core, in which the 64 choice and majority cells of the compression run in ECRL while the adders and registers stay conventional, was reported on SKY130 in November 2026 with a 31 percent advantage falling to 16 percent once power-clock interconnect was included. Neither measured a fully adiabatic round, neither accounted for garbage, and neither put a number on what the power clock has to return. This paper does those three things, on the same open process, with both sides measured rather than modelled.

The contributions are: a static CMOS SHA-256 round characterised cell by cell in SPICE on sky130_fd_sc_hd with loads taken from the netlist; a complete adiabatic round, adders included, mapped by reversible synthesis and characterised with the same transistor models across power-clock ramps from 0.2 to 100 ns; an accounting of the garbage a reversible embedding creates, its disposal cost in a pipeline, and the cost of uncomputing it instead; an analysis of the power-clock recovery efficiency the design needs, with the break-even point; a validation of the cell-sum method against full-circuit SPICE; and a release of every netlist, script and deck.

## 2. Background

### 2.1 Adiabatic switching

Charging a capacitance C to voltage V through a resistance R from a fixed supply dissipates half CV squared regardless of R. Charging it from a supply that ramps from 0 to V over a time T dissipates approximately (RC/T) CV squared, which goes to zero as T grows. The energy stored on the node, half CV squared, is returned to the supply when the ramp comes back down, provided the switch between node and supply is still on and the supply is still there to receive it. Two things limit the gain in practice: leakage, which grows with T and sets an optimum ramp; and the supply itself, which has to be a resonant or otherwise energy-recovering source, since a linear regulator would simply dissipate the returned charge.

### 2.2 Reversibility and garbage

A gate can return charge adiabatically only along a path it can still identify, which in logic terms means it must not have erased the information that determined the node's state. Bennett showed in 1973 that any computation can be made reversible by keeping intermediate results, and that the extra storage can be recovered by running the computation backwards once the answer has been copied out. The extra outputs a reversible embedding of an irreversible function must expose are its garbage. For a combinational block evaluated once, garbage is a space cost. For a pipeline stage evaluated every cycle, garbage is an energy cost: either the lines are reset each cycle, which is an erasure and dissipates their stored charge, or the stage is uncomputed, which costs a second copy of the logic.

### 2.3 SHA-256 in a mining pipeline

A SHA-256 compression is 64 rounds of a fixed function on eight 32-bit words, each round consuming one schedule word. A miner unrolls the rounds into a pipeline, one round per stage, so that one hash completes per clock. The round function consists of two sigma functions (rotates and XORs), a choice and a majority function, and five 32-bit modular additions; the additions dominate the switching. This paper takes the round function as implemented in the QBTC ASIC miner, an open design for a single-SHA-256 proof of work, and treats it as pure combinational logic from 288 input bits to 256 output bits. Nothing in the analysis depends on that chain; the round is the standard one.

## 3. Related work

Frank's work from the 1990s onward set out the theory of adiabatic reversible CMOS and the logic families (2LAL, S2LAL) that realise it with static, fully adiabatic behaviour; his 2020 paper on S2LAL proposed an open cell library on SKY130 as the way to make the approach broadly testable. Vaire Computing's Ice River chip (2025) is the first silicon to combine reversible logic with an on-chip resonant power clock; its reported figures are about 30 percent energy reduction and about 50 percent recovery. Adiabatic cipher rounds have been built for side-channel resistance in low-frequency medical devices (2-SPGAL PRESENT-80; single-rail CCAL), with energy per cycle 30 to 80 percent below CMOS at those frequencies. Reversible SHA-2 circuits exist in the quantum literature, where the garbage question is central: Parent, Roetteler and Svore's Revs compiler (2015) uses pebble-game scheduling to cut the space cost of cleanup well below Bennett's, and the resource estimates for Grover pre-image attacks (Amy et al., 2016) rest on similar constructions. Gazziro and Assumpcao's hybrid adiabatic SHA-256 (2026) is the closest prior work and is discussed above. The synthesis tool used here, RENESIS (Thornton, 2026), performs energy-aware mapping of irreversible netlists into eight energy-recovery logic families; its benchmark set is ISCAS-85 and -89 and contains no cryptographic function, so the round studied here is also its first hash.

## 4. Method

### 4.1 The round

The round function from the miner's SystemVerilog package was wrapped as a combinational module with a 256-bit state input, a 32-bit schedule word input, and a 256-bit state output, and synthesised with Yosys 0.33. For the adiabatic side ABC mapped it to a generic two-input gate library: 1,317 gates (627 NAND, 293 XOR, 206 XNOR, 96 OR, 63 AND, 32 NOT), written as BLIF. For the static side ABC mapped the same logic to sky130_fd_sc_hd at the typical corner, with the low-power isolation cells removed from the liberty so that they would not be used as buffers: 759 cells, 7,501 square microns, dominated by xnor2 (253), maj3 (179) and xor2 (116).

### 4.2 Static CMOS energy

Full-circuit transient simulation of the 759-cell round did not fit the memory available, so energy was obtained per cell type and summed. For each of the 15 cell types in the netlist a SPICE deck instantiates one cell from the foundry's cell netlists with the sky130 transistor models at 1.8 V, drives its inputs with 32 random vectors at a 2 ns period and 50 ps edges, and loads its output with that cell type's average fanout capacitance in the round netlist, computed from the liberty input pin capacitances (2.4 to 10.1 fF; primary outputs carry 5 fF for a pipeline register). Energy per evaluation is the integral of supply current times voltage over the 32 evaluations, divided by 32. The round's energy is the sum over cell types of count times energy per evaluation.

The method was checked on a block that does fit: a 32-bit ripple adder from the same flow, 96 cells. Full-circuit simulation with 16 random vectors gives 1.052 pJ per evaluation; the cell sum gives 0.87 pJ, 17 percent low. The shortfall is attributed to glitching in the carry chain, where a node can switch more than once per evaluation, which clean-input characterisation of single cells cannot capture. Since the round contains four to five such adders, the static CMOS figure is reported as a range from the cell sum to the cell sum plus 17 percent. The correction is one-sided: dual-rail four-phase adiabatic logic has no glitches, because every node swings exactly once per cycle under the clock, so the adiabatic cell sum is not corrected.

### 4.3 Adiabatic energy

RENESIS v92.6 took the 1,317-gate BLIF, re-expressed it as 7,394 two-input gates, built a reversible embedding, and mapped it to its tgate_sl6 family, a dual-rail logic of transmission gates driven by a four-phase power clock: 8,898 pass devices, 884 garbage lines in addition to the 256 outputs, and an equivalence check against the original netlist that passed. The tool's own energy figure is a switched-capacitance budget, CV squared per cycle, with the adiabatic dissipation derived from it by a ramp ratio; it reports 10.04 pJ for the round against 69.14 pJ for its NOR baseline, a ratio of 0.145, in line with the 0.13 to 0.18 the ISCAS-85 circuits c432, c1355 and c7552 give under the same tool.

To replace the tool's capacitance model with transistor physics, its two-input cell, four transmission gates producing one dual-rail output, was simulated in SPICE with sky130 transistors (nfet width 1.0 um, pfet 2.0 um, length 0.15 um) at 1.8 V, with 6 fF on each output rail (the static side's average fanout load), the input toggling every cycle so that the output switches every cycle, and the power clock a trapezoid with equal ramp and hold times. Energy per cycle is the net energy drawn from the power-clock source, integrated over four cycles after two of warm-up and divided by four. The ramp was swept from 0.2 to 100 ns. The round's logic energy is taken as the device count divided by four times the cell figure; this assumes every device sees the cell's conditions, which is the same level of approximation as the tool's own model.

### 4.4 Garbage

Two dispositions of the 884 garbage lines are costed. Discard: each line is a dual-rail node with one rail charged to 1.8 V on 6 fF; resetting it non-adiabatically throws away the half CV squared stored on it, 9.72 fJ, which adiabatic operation would otherwise have returned. Uncompute: the stage computes, copies its 256 outputs forward, and runs the computation backwards. Two factors are used for the uncomputed version. The tool's own garbage-free (Bennett mode) embedding has 5,730 gates against 1,765 for the default, a factor of 3.2. By construction, a compute-copy-uncompute stage needs the forward network, its mirror, and 256 dual-rail copy gates, about 2 x 8,898 + 1,000 devices, a factor of 2.1. Both are reported.

### 4.5 The power clock

The cell measurements give the energy lost inside the logic. The energy that swings out to the rails and back each cycle, half CV squared per switched rail, is lost or saved by the clock generator. A generator with recovery efficiency eta loses (1 minus eta) of it per cycle, and that loss is added to the logic figure. The break-even eta is the value at which the adiabatic total equals the static CMOS round.

### 4.6 Sensitivity

The adiabatic cell was re-characterised at rail loads of 3 and 12 fF and at transistor widths of 0.5/1.0, 2.0/4.0 and 4.0/8.0 um, at the 2 ns and 10 ns ramps.

## 5. Results

### 5.1 Static CMOS

The round sum is 7.27 pJ per evaluation at 1.8 V with random inputs. With the 17 percent glitch correction from the adder validation, 8.5 pJ. Table 1 gives the per-cell figures.

Table 1. Static CMOS cells, sky130_fd_sc_hd tt 1.8 V, random inputs, loaded by average fanout.

| Cell | Count | Load (fF) | Energy per evaluation (fJ) |
|---|---:|---:|---:|
| xnor2_1 | 253 | 5.84 | 6.02 |
| maj3_1 | 179 | 6.87 | 10.27 |
| xor2_1 | 116 | 5.32 | 8.03 |
| xnor3_1 | 68 | 10.09 | 27.61 |
| clkinv_1 | 35 | 6.13 | 5.90 |
| nor2b_1 | 32 | 2.62 | 6.17 |
| mux2i_1 | 32 | 6.41 | 11.13 |
| a21o_1 | 29 | 6.90 | 8.98 |
| others (7 types) | 15 | | |
| Round | 759 | | 7,270 |

### 5.2 Adiabatic cell against ramp

Table 2. The tgate cell with sky130 transistors, 1.8 V, 6 fF per rail, output switching every cycle. A conventional switch of one such rail is 9.72 fJ.

| Ramp (ns) | Cycle (ns) | Energy per cycle (fJ) | Recovered |
|---:|---:|---:|---:|
| 0.2 | 0.8 | 6.05 | 38 % |
| 0.5 | 2 | 2.69 | 72 % |
| 1 | 4 | 1.45 | 85 % |
| 2 | 8 | 0.83 | 92 % |
| 5 | 20 | 0.49 | 95 % |
| 10 | 40 | 0.45 | 95 % |
| 20 | 80 | 0.55 | 94 % |
| 50 | 200 | 0.91 | 91 % |
| 100 | 400 | 1.48 | 85 % |

The curve has the expected shape: dissipation falls with slower ramps until leakage, integrated over a longer cycle, takes over; the minimum is at a 10 ns ramp, a 40 ns cycle, a 25 MHz pipeline.

### 5.3 The round, both sides

Table 3. One round, pJ. The adiabatic logic column is 2,224 cells times Table 2. Discard adds 884 x 9.72 fJ = 8.59 pJ. Bennett multiplies the logic by 3.2. "Gain" is static CMOS at 7.27 pJ divided by the adiabatic total; above 1, adiabatic wins.

| Ramp (ns) | Pipeline (MHz) | Adiabatic logic | With discard | Gain | Bennett x3.2 | Gain |
|---:|---:|---:|---:|---:|---:|---:|
| 0.2 | 1250 | 13.45 | 22.04 | 0.33 | 43.0 | 0.17 |
| 0.5 | 500 | 5.98 | 14.57 | 0.50 | 19.1 | 0.38 |
| 1 | 250 | 3.22 | 11.81 | 0.62 | 10.3 | 0.71 |
| 2 | 125 | 1.83 | 10.43 | 0.70 | 5.9 | 1.24 |
| 5 | 50 | 1.10 | 9.69 | 0.75 | 3.5 | 2.07 |
| 10 | 25 | 1.00 | 9.60 | 0.76 | 3.2 | 2.27 |
| 20 | 12.5 | 1.22 | 9.81 | 0.74 | 3.9 | 1.87 |
| 50 | 5 | 2.03 | 10.62 | 0.68 | 6.5 | 1.12 |
| 100 | 2.5 | 3.29 | 11.88 | 0.61 | 10.5 | 0.69 |

With the Bennett factor of 2.1 the best gain rises to 3.6 at 25 MHz; against the glitch-corrected static figure of 8.5 pJ every gain in the table rises by 17 percent.

### 5.4 The power clock

The circulating energy for the round is 2,224 cells x 9.72 fJ = 21.6 pJ per cycle (43.2 pJ with uncomputation at factor 2.0), against a static round of 7.27 to 8.5 pJ. Table 4 gives the gain of the uncomputed round as a function of ramp and recovery efficiency.

Table 4. Bennett round at factor 2.0, gain over static CMOS at 7.27 pJ, by ramp and power-clock recovery efficiency eta.

| Ramp (ns) | MHz | eta = 1.0 | 0.95 | 0.90 | 0.80 | 0.70 | 0.50 |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 250 | 1.13 | 0.85 | 0.68 | 0.48 | 0.37 | 0.26 |
| 2 | 125 | 1.98 | 1.25 | 0.91 | 0.59 | 0.44 | 0.29 |
| 5 | 50 | 3.31 | 1.67 | 1.11 | 0.67 | 0.48 | 0.31 |
| 10 | 25 | 3.62 | 1.74 | 1.15 | 0.68 | 0.49 | 0.31 |
| 20 | 12.5 | 2.99 | 1.58 | 1.08 | 0.66 | 0.47 | 0.30 |
| 50 | 5 | 1.79 | 1.17 | 0.87 | 0.57 | 0.43 | 0.28 |

Break-even recovery efficiency at the 10 ns ramp: 0.878 at factor 2.0 (0.85 against the corrected static figure), 0.941 at factor 3.2 (0.92). Below these, static CMOS wins at every ramp. At the roughly 50 percent recovery of the first reversible chip, the adiabatic round loses to static CMOS by about three times.

### 5.5 Sensitivity

Rail load 3, 6 and 12 fF give cell dissipation at the 10 ns ramp of 0.37, 0.45 and 0.70 fJ, with 92 to 96 percent recovered. Larger loads raise the circulating energy and the discard cost in proportion and so raise the required eta; the conclusions hold at all three. Transistor widths 0.5/1, 1/2, 2/4 and 4/8 um give 0.42, 0.45, 0.66 and 1.04 fJ at 10 ns; the 1/2 um sizing used throughout is near the optimum, and wider devices add leakage and gate capacitance faster than they reduce channel resistance.

## 6. Discussion

### 6.1 Three conditions

The results reduce to three conditions that must all hold for a reversible SHA-256 round to beat static CMOS on this process.

The garbage must be uncomputed, not discarded. This is not a matter of degree: the discard cost of 8.6 pJ exceeds the entire static round, so no ramp and no recovery efficiency rescues a discarding design. The point is general to any pipelined use of a reversible embedding and is independent of SHA-256; the same tool's embedding of the ISCAS c432 circuit spends 44 percent of its budget on garbage disposal. The uncomputation that avoids it costs between 2.1 and 3.2 times the logic.

The pipeline must run slowly. The adiabatic advantage appears below 125 MHz and peaks at 25 MHz. A static CMOS round on this process clocks at several hundred MHz, so matching its throughput with adiabatic stages takes roughly an order of magnitude more silicon, on top of the uncomputation factor.

The power clock must return almost everything. Because the energy circulating through the clock is three times what static CMOS dissipates, a recovery efficiency below about 88 percent (factor 2.1) or 94 percent (factor 3.2) hands back more in generator loss than the logic saved. On the simplest resonator model, where the fraction lost per cycle is of order 2 pi over Q, these correspond to quality factors of order 50 and 100, beyond on-chip inductors at tens of MHz and in the range of off-chip or MEMS resonators; that model is rough and is offered only for scale.

### 6.2 What it means for mining

Under all three conditions, the gain is 2 to 3.6 times in energy per round, before interconnect, at about ten times the area. The hybrid SHA-256 study on the same process found interconnect alone halved its advantage. For a 130 nm mining chip the practical answer is therefore negative unless an external high-Q resonant power clock is part of the design, and then the reward is a small integer. This is consistent with the hybrid study's 16 to 31 percent and with the first reversible chip's 30 percent, and it explains why those numbers are what they are: the logic can recover 95 percent of its switching energy, but what reaches the supply is set by the clock, and the clock has so far returned about half.

None of this is an argument against adiabatic logic as such. For a circuit that is not a pipeline, that does not destroy information at every stage, or that runs at tens of MHz for other reasons, the garbage and throughput penalties fall away and the power-clock condition is the only one left. A hash in a mining pipeline is the case where all three bite at once.

### 6.3 Limitations

The static CMOS round was not simulated as a whole; the cell-sum method was validated on a 96-cell adder and found 17 percent low, and that correction was applied as a range. The adiabatic round likewise rests on one cell scaled by device count. Both sides exclude interconnect capacitance beyond the pin loads, clock distribution, and the registers between stages. The Bennett factor is bounded between a constructive 2.1 and a synthesised 3.2 rather than mapped exactly, and pebble-game scheduling, which the Revs compiler showed can reduce cleanup space substantially, was not tried. The power-clock model treats recovery as a single efficiency and does not model a resonator. Only the tgate_sl6 family was characterised in SPICE; the tool's 2LAL mapping uses four times the devices and was not pursued. One process corner (tt, 25 C), one supply (1.8 V) and random inputs were used throughout.

## 7. Conclusion

A fully adiabatic SHA-256 round on an open 130 nm process dissipates about one seventh of a static CMOS round in its logic, and that is where the easy part of the story ends. The reversible embedding's garbage costs more to discard each cycle than the static round costs to compute; uncomputing it costs two to three times the logic and confines the advantage to pipelines below 125 MHz; and the energy the logic circulates through its power clock is three times the static budget, so the design only pays off if the clock returns at least 85 to 94 percent of it. Measured recovery in the one reversible chip reported so far is about half. For proof-of-work mining the technology is not a change in kind but, at best, a factor of two or three bought with an order of magnitude in area and a resonator that does not yet exist on chip. The measurements, netlists and scripts are released so that each of these numbers can be checked and, where the limitations above allow, improved.

## Reproducibility

All netlists, synthesis scripts, SPICE decks and analysis scripts are at https://github.com/kaito-zero/sha256-adiabatic. Tools: Yosys 0.33, ngspice 42, the sky130A PDK via ciel, RENESIS v92.6 with CUDD. The round function is from https://github.com/kaito-zero/qbtc-asic-miner.

## References

Bennett, C. H. Logical reversibility of computation. IBM J. Res. Dev. 17, 1973.

Landauer, R. Irreversibility and heat generation in the computing process. IBM J. Res. Dev. 5, 1961.

Frank, M. P. Introduction to reversible computing: motivation, progress, and challenges. Computing Frontiers, 2005.

Frank, M. P. Adiabatic circuits: a tutorial introduction. Sandia National Laboratories, 2018.

Frank, M. P. et al. Reversible computing with fast, fully static, fully adiabatic CMOS. arXiv:2009.00448, 2020.

Thornton, M. A. RENESIS: energy-aware synthesis of adiabatic logic from irreversible netlists. arXiv:2608.17139, 2026.

Gazziro, M. and Assumpcao Jr., J. M. A hybrid adiabatic SHA-256 implementation as a foundation for energy-efficient cryptocurrency mining hardware. Zenodo 10.5281/zenodo.24488704, 2026.

Parent, A., Roetteler, M. and Svore, K. M. Reversible circuit compilation with space constraints. arXiv:1510.00377, 2015.

Amy, M. et al. Estimating the cost of generic quantum pre-image attacks on SHA-2 and SHA-3. arXiv:1603.09383, 2016.

Vaire Computing. Ice River test chip results, 2025, as reported in IEEE Spectrum and Science News.

SkyWater Technology and Google. SKY130 open process design kit.
