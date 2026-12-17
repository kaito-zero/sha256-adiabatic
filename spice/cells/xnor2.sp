* sky130_fd_sc_hd__xnor2_1 energy per evaluation, 1.8 V, 5 fF load
.lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include /root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice
VDD VPWR 0 1.8
VSS VGND 0 0
* A and B stepped through random-ish patterns, 50 ps edges, 2 ns period
VA A 0 PWL(0 0 2n 0 2.05n 1.8 4n 1.8 4.05n 0 6n 0 6.05n 1.8 8n 1.8 8.05n 1.8 10n 1.8 10.05n 0 12n 0 12.05n 0 14n 0 14.05n 1.8 16n 1.8 16.05n 0)
VB B 0 PWL(0 0 2n 0 2.05n 0 4n 0 4.05n 1.8 6n 1.8 6.05n 1.8 8n 1.8 8.05n 0 10n 0 10.05n 0 12n 0 12.05n 1.8 14n 1.8 14.05n 1.8 16n 1.8 16.05n 0)
X1 A B VGND VGND VPWR VPWR Y sky130_fd_sc_hd__xnor2_1
CL Y 0 5f
.tran 10p 18n
.control
run
meas tran qq integ i(VDD) from=2n to=18n
let en = -qq*1.8
let eper = en/8
echo RESULT xnor2 e_total $&en e_per_eval $&eper
quit
.endc
.end
