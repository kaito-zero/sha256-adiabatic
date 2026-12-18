* chain.sp -- Renesis --spice-gen deck
* circuit: chain   technology: tgate_sky130   gates: 3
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

VPHI0 PHI0 0 PWL(0 0 40n 1.8 80n 1.8 120n 0 160n 0 200n 1.8 240n 1.8 280n 0 320n 0 360n 1.8 400n 1.8 440n 0 480n 0 520n 1.8 560n 1.8 600n 0 640n 0 680n 1.8 720n 1.8 760n 0)
VPHI1 PHI1 0 PWL(0 0 40n 0 80n 1.8 120n 1.8 160n 0 200n 0 240n 1.8 280n 1.8 320n 0 360n 0 400n 1.8 440n 1.8 480n 0 520n 0 560n 1.8 600n 1.8 640n 0 680n 0 720n 1.8 760n 1.8 800n 0)
VPHI2 PHI2 0 PWL(0 0 80n 0 120n 1.8 160n 1.8 200n 0 240n 0 280n 1.8 320n 1.8 360n 0 400n 0 440n 1.8 480n 1.8 520n 0 560n 0 600n 1.8 640n 1.8 680n 0 720n 0 760n 1.8 800n 1.8 840n 0)
VPHI3 PHI3 0 PWL(0 0 120n 0 160n 1.8 200n 1.8 240n 0 280n 0 320n 1.8 360n 1.8 400n 0 440n 0 480n 1.8 520n 1.8 560n 0 600n 0 640n 1.8 680n 1.8 720n 0 760n 0 800n 1.8 840n 1.8 880n 0)
VDDB VDDB 0 1.8   ; pMOS bulk
Va_T a_T 0 0
Va_F a_F 0 1.8
Vb_T b_T 0 1.8
Vb_F b_F 0 0
Vc_T c_T 0 0
Vc_F c_F 0 1.8
Vd_T d_T 0 1.8
Vd_F d_F 0 0
Ve_T e_T 0 0
Ve_F e_F 0 1.8
Vf_T f_T 0 1.8
Vf_F f_F 0 0
Vg_T g_T 0 0
Vg_F g_F 0 1.8
Vh_T h_T 0 1.8
Vh_F h_F 0 0

* ---- node __t5 (phase 0)
X1 PHI0 n___t5_p_s_2 a_T a_F RNS_TG
X2 n___t5_p_s_2 n___t5_p_s_1 b_F b_T RNS_TG
X3 PHI0 n___t5_p_s_3 a_F a_T RNS_TG
X4 n___t5_p_s_3 n___t5_p_s_1 b_T b_F RNS_TG
X5 n___t5_p_s_1 n___t5_p_s_4 c_T c_F RNS_TG
X6 n___t5_p_s_4 __t5_T d_F d_T RNS_TG
X7 n___t5_p_s_1 n___t5_p_s_5 c_F c_T RNS_TG
X8 n___t5_p_s_5 __t5_T d_T d_F RNS_TG
X9 PHI0 n___t5_n_s_6 a_T a_F RNS_TG
X10 n___t5_n_s_6 __t5_F b_T b_F RNS_TG
X11 PHI0 n___t5_n_s_7 a_F a_T RNS_TG
X12 n___t5_n_s_7 __t5_F b_F b_T RNS_TG
X13 PHI0 n___t5_n_s_8 c_T c_F RNS_TG
X14 n___t5_n_s_8 __t5_F d_T d_F RNS_TG
X15 PHI0 n___t5_n_s_9 c_F c_T RNS_TG
X16 n___t5_n_s_9 __t5_F d_F d_T RNS_TG
* ---- node __t6 (phase 0)
X17 PHI0 n___t6_p_s_10 e_T e_F RNS_TG
X18 n___t6_p_s_10 __t6_T f_F f_T RNS_TG
X19 PHI0 n___t6_p_s_11 e_F e_T RNS_TG
X20 n___t6_p_s_11 __t6_T f_T f_F RNS_TG
X21 PHI0 n___t6_p_s_12 g_T g_F RNS_TG
X22 n___t6_p_s_12 __t6_T h_F h_T RNS_TG
X23 PHI0 n___t6_p_s_13 g_F g_T RNS_TG
X24 n___t6_p_s_13 __t6_T h_T h_F RNS_TG
X25 PHI0 n___t6_n_s_15 e_T e_F RNS_TG
X26 n___t6_n_s_15 n___t6_n_s_14 f_T f_F RNS_TG
X27 PHI0 n___t6_n_s_16 e_F e_T RNS_TG
X28 n___t6_n_s_16 n___t6_n_s_14 f_F f_T RNS_TG
X29 n___t6_n_s_14 n___t6_n_s_17 g_T g_F RNS_TG
X30 n___t6_n_s_17 __t6_F h_T h_F RNS_TG
X31 n___t6_n_s_14 n___t6_n_s_18 g_F g_T RNS_TG
X32 n___t6_n_s_18 __t6_F h_F h_T RNS_TG
* ---- node y (phase 1)
X33 PHI1 n_y_p_s_19 __t5_T __t5_F RNS_TG
X34 n_y_p_s_19 y_T __t6_F __t6_T RNS_TG
X35 PHI1 n_y_p_s_20 __t5_F __t5_T RNS_TG
X36 n_y_p_s_20 y_T __t6_T __t6_F RNS_TG
X37 PHI1 n_y_n_s_21 __t5_T __t5_F RNS_TG
X38 n_y_n_s_21 y_F __t6_T __t6_F RNS_TG
X39 PHI1 n_y_n_s_22 __t5_F __t5_T RNS_TG
X40 n_y_n_s_22 y_F __t6_F __t6_T RNS_TG

RB1 __t5_T 0 1G
RB2 __t5_F 0 1G
RB3 __t6_T 0 1G
RB4 __t6_F 0 1G
RB5 y_T 0 1G
RB6 y_F 0 1G

* primary outputs: y_T/y_F
CL_y_T y_T 0 1.68f
CL_y_F y_F 0 1.68f
.option rshunt=1e12 method=gear reltol=0.003
.tran 0.4n 800n
.control
run
let p = v(PHI0)*i(VPHI0) + v(PHI1)*i(VPHI1) + v(PHI2)*i(VPHI2) + v(PHI3)*i(VPHI3)
meas tran ediss integ p from=320n to=800n
let pin = (p lt 0) * p
meas tran eup integ pin from=320n to=800n
let ed = -ediss/3
let eu = -eup/3
echo RESULT e_diss_per_cycle $&ed e_up_per_cycle $&eu
quit
.endc
.end
