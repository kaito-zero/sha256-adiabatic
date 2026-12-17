* tgate and2, sky130, ramp 100 ns
.lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.subckt RNS_TG a b t f
XMN a t b VGND sky130_fd_pr__nfet_01v8 w=1.0 l=0.15
XMP a f b VPWR sky130_fd_pr__pfet_01v8 w=2.0 l=0.15
.ends
VPHI0 PHI0 0 PWL(0 0 1.0000e-07 1.8 2.0000e-07 1.8 3.0000e-07 0 4.0000e-07 0 5.0000e-07 1.8 6.0000e-07 1.8 7.0000e-07 0 8.0000e-07 0 9.0000e-07 1.8 1.0000e-06 1.8 1.1000e-06 0 1.2000e-06 0 1.3000e-06 1.8 1.4000e-06 1.8 1.5000e-06 0 1.6000e-06 0 1.7000e-06 1.8 1.8000e-06 1.8 1.9000e-06 0 2.0000e-06 0 2.1000e-06 1.8 2.2000e-06 1.8 2.3000e-06 0 2.4000e-06 0)
VDDB VPWR 0 1.8
VSSB VGND 0 0
Va_T a_T 0 PWL(0 0.0 3.5000e-07 0.0 3.5005e-07 1.8 7.5000e-07 1.8 7.5005e-07 0.0 1.1500e-06 0.0 1.1500e-06 1.8 1.5500e-06 1.8 1.5500e-06 0.0 1.9500e-06 0.0 1.9501e-06 1.8)
Va_F a_F 0 PWL(0 1.8 3.5000e-07 1.8 3.5005e-07 0.0 7.5000e-07 0.0 7.5005e-07 1.8 1.1500e-06 1.8 1.1500e-06 0.0 1.5500e-06 0.0 1.5500e-06 1.8 1.9500e-06 1.8 1.9501e-06 0.0)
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
.tran 2.000e-09 2.4000e-06
.control
run
let pclk = v(PHI0)*i(VPHI0)
meas tran eclk integ pclk from=8.0000e-07 to=2.4000e-06
let ecyc = -eclk/4
echo RESULT $&ecyc
quit
.endc
.end
