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

VPHI0 PHI0 0 PWL(0 0 3n 1.8 6n 1.8 9n 0 12n 0 15n 1.8 18n 1.8 21n 0 24n 0 27n 1.8 30n 1.8 33n 0 36n 0 39n 1.8 42n 1.8 45n 0 48n 0 51n 1.8 54n 1.8 57n 0 60n 0 63n 1.8 66n 1.8 69n 0)
VPHI1 PHI1 0 PWL(0 0 3n 0 6n 1.8 9n 1.8 12n 0 15n 0 18n 1.8 21n 1.8 24n 0 27n 0 30n 1.8 33n 1.8 36n 0 39n 0 42n 1.8 45n 1.8 48n 0 51n 0 54n 1.8 57n 1.8 60n 0 63n 0 66n 1.8 69n 1.8 72n 0)
VPHI2 PHI2 0 PWL(0 0 6n 0 9n 1.8 12n 1.8 15n 0 18n 0 21n 1.8 24n 1.8 27n 0 30n 0 33n 1.8 36n 1.8 39n 0 42n 0 45n 1.8 48n 1.8 51n 0 54n 0 57n 1.8 60n 1.8 63n 0 66n 0 69n 1.8 72n 1.8 75n 0)
VPHI3 PHI3 0 PWL(0 0 9n 0 12n 1.8 15n 1.8 18n 0 21n 0 24n 1.8 27n 1.8 30n 0 33n 0 36n 1.8 39n 1.8 42n 0 45n 0 48n 1.8 51n 1.8 54n 0 57n 0 60n 1.8 63n 1.8 66n 0 69n 0 72n 1.8 75n 1.8 78n 0)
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
.tran 0.03n 72n
.control
run
let p = v(PHI0)*i(VPHI0) + v(PHI1)*i(VPHI1) + v(PHI2)*i(VPHI2) + v(PHI3)*i(VPHI3)
meas tran ediss integ p from=24n to=72n
let pin = (p lt 0) * p
meas tran eup integ pin from=24n to=72n
let ed = -ediss/4
let eu = -eup/4
echo RESULT e_diss_per_cycle $&ed e_up_per_cycle $&eu
quit
.endc
.end
