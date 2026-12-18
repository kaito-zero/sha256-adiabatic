* c17.sp -- Renesis --spice-gen deck
* circuit: c17   technology: tgate_sky130   gates: 2
* STRUCTURE is exact: one instance per pass device, mirroring the
* Verilog writer and the energy model's device count.  ENERGY from
* this deck is NOT the tool's figure until you replace the stub
* models below with characterized PDK models.
*
* ---------------------------------------------------------------- STUB
* DEVICE MODELS ARE STUBS.  Level-1 MOSFETs sized so that R_on and the
* per-device capacitance are of the family's order; REPLACE with your
* characterized PDK models before drawing any energy conclusion from
* this deck.  The tool's own energy figures do not come from SPICE.
* --------------------------------------------------------------------

.lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt
* transmission gate: conducts a<->b when t=1 (dual rail: f = NOT t)
.subckt RNS_TG a b t f
XMN a t b 0 sky130_fd_pr__nfet_01v8 w=1.0 l=0.15
XMP a f b VDDB sky130_fd_pr__pfet_01v8 w=2.0 l=0.15
.ends

VPHI0 PHI0 0 PWL(0 0 100n 1.8 200n 1.8 300n 0 400n 0 500n 1.8 600n 1.8 700n 0 800n 0 900n 1.8 1000n 1.8 1100n 0 1200n 0 1300n 1.8 1400n 1.8 1500n 0 1600n 0 1700n 1.8 1800n 1.8 1900n 0 2000n 0 2100n 1.8 2200n 1.8 2300n 0)
VPHI1 PHI1 0 PWL(0 0 100n 0 200n 1.8 300n 1.8 400n 0 500n 0 600n 1.8 700n 1.8 800n 0 900n 0 1000n 1.8 1100n 1.8 1200n 0 1300n 0 1400n 1.8 1500n 1.8 1600n 0 1700n 0 1800n 1.8 1900n 1.8 2000n 0 2100n 0 2200n 1.8 2300n 1.8 2400n 0)
VPHI2 PHI2 0 PWL(0 0 200n 0 300n 1.8 400n 1.8 500n 0 600n 0 700n 1.8 800n 1.8 900n 0 1000n 0 1100n 1.8 1200n 1.8 1300n 0 1400n 0 1500n 1.8 1600n 1.8 1700n 0 1800n 0 1900n 1.8 2000n 1.8 2100n 0 2200n 0 2300n 1.8 2400n 1.8 2500n 0)
VPHI3 PHI3 0 PWL(0 0 300n 0 400n 1.8 500n 1.8 600n 0 700n 0 800n 1.8 900n 1.8 1000n 0 1100n 0 1200n 1.8 1300n 1.8 1400n 0 1500n 0 1600n 1.8 1700n 1.8 1800n 0 1900n 0 2000n 1.8 2100n 1.8 2200n 0 2300n 0 2400n 1.8 2500n 1.8 2600n 0)
VDDB VDDB 0 1.8   ; pMOS bulk
V1gat_T 1gat_T 0 0
V1gat_F 1gat_F 0 1.8
V2gat_T 2gat_T 0 1.8
V2gat_F 2gat_F 0 0
V3gat_T 3gat_T 0 0
V3gat_F 3gat_F 0 1.8
V6gat_T 6gat_T 0 1.8
V6gat_F 6gat_F 0 0
V7gat_T 7gat_T 0 0
V7gat_F 7gat_F 0 1.8

* ---- node 22gat (phase 0)
X1 PHI0 n_22gat_p_s_1 1gat_T 1gat_F RNS_TG
X2 n_22gat_p_s_1 22gat_T 3gat_T 3gat_F RNS_TG
X3 PHI0 n_22gat_p_s_2 2gat_T 2gat_F RNS_TG
X4 n_22gat_p_s_2 22gat_T 3gat_F 3gat_T RNS_TG
X5 n_22gat_p_s_2 22gat_T 6gat_F 6gat_T RNS_TG
X6 PHI0 n_22gat_n_s_3 1gat_F 1gat_T RNS_TG
X7 PHI0 n_22gat_n_s_3 3gat_F 3gat_T RNS_TG
X8 n_22gat_n_s_3 22gat_F 2gat_F 2gat_T RNS_TG
X9 n_22gat_n_s_3 n_22gat_n_s_4 3gat_T 3gat_F RNS_TG
X10 n_22gat_n_s_4 22gat_F 6gat_T 6gat_F RNS_TG
* ---- node 23gat (phase 0)
X11 PHI0 n_23gat_p_s_5 2gat_T 2gat_F RNS_TG
X12 n_23gat_p_s_5 23gat_T 3gat_F 3gat_T RNS_TG
X13 n_23gat_p_s_5 23gat_T 6gat_F 6gat_T RNS_TG
X14 PHI0 n_23gat_p_s_6 3gat_F 3gat_T RNS_TG
X15 PHI0 n_23gat_p_s_6 6gat_F 6gat_T RNS_TG
X16 n_23gat_p_s_6 23gat_T 7gat_T 7gat_F RNS_TG
X17 PHI0 n_23gat_n_s_7 2gat_F 2gat_T RNS_TG
X18 PHI0 n_23gat_n_s_8 3gat_T 3gat_F RNS_TG
X19 n_23gat_n_s_8 n_23gat_n_s_7 6gat_T 6gat_F RNS_TG
X20 n_23gat_n_s_7 n_23gat_n_s_9 3gat_T 3gat_F RNS_TG
X21 n_23gat_n_s_9 23gat_F 6gat_T 6gat_F RNS_TG
X22 n_23gat_n_s_7 23gat_F 7gat_F 7gat_T RNS_TG

RB1 22gat_T 0 1G
RB2 22gat_F 0 1G
RB3 23gat_T 0 1G
RB4 23gat_F 0 1G

* primary outputs: 22gat_T/22gat_F 23gat_T/23gat_F
CL_22gat_T 22gat_T 0 1.68f
CL_22gat_F 22gat_F 0 1.68f
CL_23gat_T 23gat_T 0 1.68f
CL_23gat_F 23gat_F 0 1.68f
.option rshunt=1e12 method=gear
.tran 1n 2400n
.control
run
let p = v(PHI0)*i(VPHI0) + v(PHI1)*i(VPHI1) + v(PHI2)*i(VPHI2) + v(PHI3)*i(VPHI3)
meas tran ediss integ p from=800n to=2400n
let pin = (p lt 0) * p
meas tran eup integ pin from=800n to=2400n
let ed = -ediss/4
let eu = -eup/4
echo RESULT e_diss_per_cycle $&ed e_up_per_cycle $&eu
quit
.endc
.end
