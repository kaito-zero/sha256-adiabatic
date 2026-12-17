* tgate and2, sky130, ramp 0.2 ns
.lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.subckt RNS_TG a b t f
XMN a t b VGND sky130_fd_pr__nfet_01v8 w=1.0 l=0.15
XMP a f b VPWR sky130_fd_pr__pfet_01v8 w=2.0 l=0.15
.ends
VPHI0 PHI0 0 PWL(0 0 2.0000e-10 1.8 4.0000e-10 1.8 6.0000e-10 0 8.0000e-10 0 1.0000e-09 1.8 1.2000e-09 1.8 1.4000e-09 0 1.6000e-09 0 1.8000e-09 1.8 2.0000e-09 1.8 2.2000e-09 0 2.4000e-09 0 2.6000e-09 1.8 2.8000e-09 1.8 3.0000e-09 0 3.2000e-09 0 3.4000e-09 1.8 3.6000e-09 1.8 3.8000e-09 0 4.0000e-09 0 4.2000e-09 1.8 4.4000e-09 1.8 4.6000e-09 0 4.8000e-09 0)
VDDB VPWR 0 1.8
VSSB VGND 0 0
Va_T a_T 0 PWL(0 0.0 7.0000e-10 0.0 7.5000e-10 1.8 1.5000e-09 1.8 1.5500e-09 0.0 2.3000e-09 0.0 2.3500e-09 1.8 3.1000e-09 1.8 3.1500e-09 0.0 3.9000e-09 0.0 3.9500e-09 1.8)
Va_F a_F 0 PWL(0 1.8 7.0000e-10 1.8 7.5000e-10 0.0 1.5000e-09 0.0 1.5500e-09 1.8 2.3000e-09 1.8 2.3500e-09 0.0 3.1000e-09 0.0 3.1500e-09 1.8 3.9000e-09 1.8 3.9500e-09 0.0)
Vb_T b_T 0 1.8
Vb_F b_F 0 0
X1 PHI0 n1 a_T a_F RNS_TG
X2 n1 y_T b_T b_F RNS_TG
X3 PHI0 y_F a_F a_T RNS_TG
X4 PHI0 y_F b_F b_T RNS_TG
CyT y_T 0 6e-15
CyF y_F 0 6e-15
RB1 y_T 0 1G
RB2 y_F 0 1G
.tran 4.000e-12 4.8000e-09
.control
run
let pclk = v(PHI0)*i(VPHI0)
meas tran eclk integ pclk from=1.6000e-09 to=4.8000e-09
let ecyc = -eclk/4
echo RESULT $&ecyc
quit
.endc
.end
