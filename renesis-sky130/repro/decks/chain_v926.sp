* chain_v926.sp -- Renesis --spice-gen deck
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
.model NSTUB NMOS (LEVEL=1 VTO=0.3  KP=200u LAMBDA=0.01 CGSO=0.5n CGDO=0.5n)
.model PSTUB PMOS (LEVEL=1 VTO=-0.3 KP=100u LAMBDA=0.01 CGSO=0.5n CGDO=0.5n)
* --------------------------------------------------------------------

* transmission gate: conducts a<->b when t=1 (dual rail: f = NOT t)
.subckt RNS_TG a b t f
MN a t b 0    NSTUB W=2u  L=0.18u
MP a f b VDDB PSTUB W=4u  L=0.18u
.ends

VPHI0 PHI0 0 PWL(0n 0 10n 1.8 20n 1.8 30n 0 40n 0 50n 1.8 60n 1.8 70n 0)
VPHI1 PHI1 0 PWL(0n 0 10n 0 20n 1.8 30n 1.8 40n 0 50n 0 60n 1.8 70n 1.8 80n 0)
VPHI2 PHI2 0 PWL(0n 0 20n 0 30n 1.8 40n 1.8 50n 0 60n 0 70n 1.8 80n 1.8 90n 0)
VPHI3 PHI3 0 PWL(0n 0 30n 0 40n 1.8 50n 1.8 60n 0 70n 0 80n 1.8 90n 1.8 100n 0)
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

* ---- node __cap1 (phase 0)
X1 PHI0 n___cap1_p_s_2 a_T a_F RNS_TG
X2 n___cap1_p_s_2 n___cap1_p_s_1 b_F b_T RNS_TG
X3 PHI0 n___cap1_p_s_3 a_F a_T RNS_TG
X4 n___cap1_p_s_3 n___cap1_p_s_1 b_T b_F RNS_TG
X5 n___cap1_p_s_1 n___cap1_p_s_4 c_T c_F RNS_TG
X6 n___cap1_p_s_4 __cap1_T d_F d_T RNS_TG
X7 n___cap1_p_s_1 n___cap1_p_s_5 c_F c_T RNS_TG
X8 n___cap1_p_s_5 __cap1_T d_T d_F RNS_TG
X9 PHI0 n___cap1_n_s_6 a_F a_T RNS_TG
X10 PHI0 n___cap1_n_s_6 b_T b_F RNS_TG
X11 n___cap1_n_s_6 __cap1_F a_T a_F RNS_TG
X12 n___cap1_n_s_6 __cap1_F b_F b_T RNS_TG
X13 PHI0 n___cap1_n_s_7 c_F c_T RNS_TG
X14 PHI0 n___cap1_n_s_7 d_T d_F RNS_TG
X15 n___cap1_n_s_7 __cap1_F c_T c_F RNS_TG
X16 n___cap1_n_s_7 __cap1_F d_F d_T RNS_TG
* ---- node y__s0 (phase 1)
X17 PHI1 n_y__s0_p_s_8 __cap1_T __cap1_F RNS_TG
X18 n_y__s0_p_s_8 n_y__s0_p_s_10 e_T e_F RNS_TG
X19 n_y__s0_p_s_10 n_y__s0_p_s_9 f_T f_F RNS_TG
X20 n_y__s0_p_s_8 n_y__s0_p_s_11 e_F e_T RNS_TG
X21 n_y__s0_p_s_11 n_y__s0_p_s_9 f_F f_T RNS_TG
X22 n_y__s0_p_s_9 n_y__s0_p_s_12 g_T g_F RNS_TG
X23 n_y__s0_p_s_12 y__s0_T h_T h_F RNS_TG
X24 n_y__s0_p_s_9 n_y__s0_p_s_13 g_F g_T RNS_TG
X25 n_y__s0_p_s_13 y__s0_T h_F h_T RNS_TG
X26 PHI1 n_y__s0_p_s_15 a_T a_F RNS_TG
X27 n_y__s0_p_s_15 n_y__s0_p_s_14 b_T b_F RNS_TG
X28 PHI1 n_y__s0_p_s_16 a_F a_T RNS_TG
X29 n_y__s0_p_s_16 n_y__s0_p_s_14 b_F b_T RNS_TG
X30 PHI1 n_y__s0_p_s_17 c_T c_F RNS_TG
X31 n_y__s0_p_s_17 n_y__s0_p_s_14 d_T d_F RNS_TG
X32 PHI1 n_y__s0_p_s_18 c_F c_T RNS_TG
X33 n_y__s0_p_s_18 n_y__s0_p_s_14 d_F d_T RNS_TG
X34 n_y__s0_p_s_14 n_y__s0_p_s_19 e_T e_F RNS_TG
X35 n_y__s0_p_s_19 y__s0_T f_F f_T RNS_TG
X36 n_y__s0_p_s_14 n_y__s0_p_s_20 e_F e_T RNS_TG
X37 n_y__s0_p_s_20 y__s0_T f_T f_F RNS_TG
X38 n_y__s0_p_s_14 n_y__s0_p_s_21 g_T g_F RNS_TG
X39 n_y__s0_p_s_21 y__s0_T h_F h_T RNS_TG
X40 n_y__s0_p_s_14 n_y__s0_p_s_22 g_F g_T RNS_TG
X41 n_y__s0_p_s_22 y__s0_T h_T h_F RNS_TG
X42 PHI1 n_y__s0_n_s_24 a_T a_F RNS_TG
X43 n_y__s0_n_s_24 n_y__s0_n_s_23 b_F b_T RNS_TG
X44 PHI1 n_y__s0_n_s_25 a_F a_T RNS_TG
X45 n_y__s0_n_s_25 n_y__s0_n_s_23 b_T b_F RNS_TG
X46 n_y__s0_n_s_23 n_y__s0_n_s_27 c_T c_F RNS_TG
X47 n_y__s0_n_s_27 n_y__s0_n_s_26 d_F d_T RNS_TG
X48 n_y__s0_n_s_23 n_y__s0_n_s_28 c_F c_T RNS_TG
X49 n_y__s0_n_s_28 n_y__s0_n_s_26 d_T d_F RNS_TG
X50 n_y__s0_n_s_26 n_y__s0_n_s_29 e_T e_F RNS_TG
X51 n_y__s0_n_s_29 y__s0_F f_F f_T RNS_TG
X52 n_y__s0_n_s_26 n_y__s0_n_s_30 e_F e_T RNS_TG
X53 n_y__s0_n_s_30 y__s0_F f_T f_F RNS_TG
X54 n_y__s0_n_s_26 n_y__s0_n_s_31 g_T g_F RNS_TG
X55 n_y__s0_n_s_31 y__s0_F h_F h_T RNS_TG
X56 n_y__s0_n_s_26 n_y__s0_n_s_32 g_F g_T RNS_TG
X57 n_y__s0_n_s_32 y__s0_F h_T h_F RNS_TG
X58 PHI1 n_y__s0_n_s_34 a_T a_F RNS_TG
X59 n_y__s0_n_s_34 n_y__s0_n_s_33 b_T b_F RNS_TG
X60 PHI1 n_y__s0_n_s_35 a_F a_T RNS_TG
X61 n_y__s0_n_s_35 n_y__s0_n_s_33 b_F b_T RNS_TG
X62 PHI1 n_y__s0_n_s_36 c_T c_F RNS_TG
X63 n_y__s0_n_s_36 n_y__s0_n_s_33 d_T d_F RNS_TG
X64 PHI1 n_y__s0_n_s_37 c_F c_T RNS_TG
X65 n_y__s0_n_s_37 n_y__s0_n_s_33 d_F d_T RNS_TG
X66 n_y__s0_n_s_33 n_y__s0_n_s_39 e_T e_F RNS_TG
X67 n_y__s0_n_s_39 n_y__s0_n_s_38 f_T f_F RNS_TG
X68 n_y__s0_n_s_33 n_y__s0_n_s_40 e_F e_T RNS_TG
X69 n_y__s0_n_s_40 n_y__s0_n_s_38 f_F f_T RNS_TG
X70 n_y__s0_n_s_38 n_y__s0_n_s_41 g_T g_F RNS_TG
X71 n_y__s0_n_s_41 y__s0_F h_T h_F RNS_TG
X72 n_y__s0_n_s_38 n_y__s0_n_s_42 g_F g_T RNS_TG
X73 n_y__s0_n_s_42 y__s0_F h_F h_T RNS_TG
* ---- node y (phase 2)
X74 PHI2 y_T y__s0_T y__s0_F RNS_TG
X75 PHI2 y_F y__s0_F y__s0_T RNS_TG

RB1 __cap1_T 0 1G
RB2 __cap1_F 0 1G
RB3 y__s0_T 0 1G
RB4 y__s0_F 0 1G
RB5 y_T 0 1G
RB6 y_F 0 1G

* primary outputs: y_T/y_F
.tran 0.05n 320n
.control
run
set wr_vecnames
wrdata chain_v926_po.txt v(y_T) v(y_F)
quit
.endc
.end
