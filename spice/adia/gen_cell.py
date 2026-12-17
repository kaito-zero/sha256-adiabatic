# The tool's tgate AND2 cell (4 transmission gates, dual rail) with sky130
# transistors, 1.8 V, measured energy per cycle as a function of the power
# clock ramp time. Inputs toggle every cycle so the output really switches.
import sys, subprocess, re
VDD=1.8; CL=6e-15
def deck(tr):
    hold=tr; T=4*tr   # ramp up, hold, ramp down, hold
    cyc=6; tend=T*cyc
    # power clock PHI0: trapezoid
    pts=["0 0"]
    for c in range(cyc):
        t0=c*T
        pts+= [f"{t0+tr:.4e} {VDD}", f"{t0+2*tr:.4e} {VDD}", f"{t0+3*tr:.4e} 0", f"{t0+4*tr:.4e} 0"]
    phi="PWL("+" ".join(pts)+")"
    # inputs: a toggles each cycle, b fixed 1 (so y = a, output switches every cycle);
    # inputs lead the clock: change during the low hold, settled before the ramp.
    def rail(seq):
        p=[f"0 {seq[0]}"]
        for c in range(1,cyc):
            t=c*T - 0.5*tr
            p+=[f"{t:.4e} {seq[c-1]}", f"{t+0.05e-9:.4e} {seq[c]}"]
        return "PWL("+" ".join(p)+")"
    a=[VDD*(c%2) for c in range(cyc)]; an=[VDD-x for x in a]
    L=[f"* tgate and2, sky130, ramp {tr*1e9:.3g} ns",
       ".lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt",
       ".subckt RNS_TG a b t f",
       "XMN a t b VGND sky130_fd_pr__nfet_01v8 w=1.0 l=0.15",
       "XMP a f b VPWR sky130_fd_pr__pfet_01v8 w=2.0 l=0.15",
       ".ends",
       f"VPHI0 PHI0 0 {phi}", f"VDDB VPWR 0 {VDD}", "VSSB VGND 0 0",
       f"Va_T a_T 0 {rail(a)}", f"Va_F a_F 0 {rail(an)}",
       f"Vb_T b_T 0 {VDD}", "Vb_F b_F 0 0",
       "X1 PHI0 n1 a_T a_F RNS_TG", "X2 n1 y_T b_T b_F RNS_TG",
       "X3 PHI0 y_F a_F a_T RNS_TG", "X4 PHI0 y_F b_F b_T RNS_TG",
       f"CyT y_T 0 {CL}", f"CyF y_F 0 {CL}", "RB1 y_T 0 1G", "RB2 y_F 0 1G",
       f".tran {tr/50:.3e} {tend:.4e}",
       ".control","run",
       # net energy drawn from the power clock over the last four cycles
       "let pclk = v(PHI0)*i(VPHI0)",
       f"meas tran eclk integ pclk from={2*T:.4e} to={6*T:.4e}",
       f"let ecyc = -eclk/4",
       "echo RESULT $&ecyc","quit",".endc",".end"]
    return "\n".join(L)+"\n"
out=[]
for tr in [0.2e-9,0.5e-9,1e-9,2e-9,5e-9,10e-9,20e-9,50e-9,100e-9]:
    fn=f"cell_{tr*1e9:g}ns.sp"; open(fn,'w').write(deck(tr))
    r=subprocess.run(['ngspice','-b',fn],capture_output=True,text=True).stdout
    m=re.search(r'RESULT\s+([-\d.eE+]+)', r)
    e=float(m.group(1)) if m else float('nan')
    out.append((tr,e)); print(f"ramp {tr*1e9:6.2f} ns  cycle {4*tr*1e9:7.2f} ns  E/cycle {e*1e15:8.3f} fJ")
cv2=2*CL*VDD*VDD
print(f"\nreference: full CV2 on the two 6 fF rails at 1.8 V = {cv2*1e15:.2f} fJ; conventional half-CV2 switch of one rail = {0.5*CL*VDD*VDD*1e15:.2f} fJ")
open('cell_vs_ramp.tsv','w').write("ramp_s\tE_cycle_J\n"+"\n".join(f"{t}\t{e}" for t,e in out)+"\n")
