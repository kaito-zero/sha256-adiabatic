# Testbench for the static CMOS round: N random vectors, period T, energy from
# the supply integral. Same vectors are reused for the adiabatic deck.
import random, sys
N=int(sys.argv[1]) if len(sys.argv)>1 else 32
T=10e-9; EDGE=50e-12; VDD=1.8; CLOAD=5e-15
random.seed(20261218)
vecs=[[random.getrandbits(1) for _ in range(288)] for _ in range(N+1)]  # +1 warmup
names=[f"s_{i}" for i in range(256)]+[f"kw_{i}" for i in range(32)]
open('vectors.txt','w').write("\n".join("".join(map(str,v)) for v in vecs)+"\n")
L=[]
L.append("* static CMOS SHA-256 round on sky130_fd_sc_hd, energy per evaluation")
L.append(".lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt")
L.append(".include /root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice")
L.append(".include round_cells.sp")
L.append(f"VDD VPWR 0 {VDD}")
L.append("VSS VGND 0 0")
# inputs as PWL
for k,n in enumerate(names):
    pts=[]
    for i,v in enumerate(vecs):
        t=i*T
        val=VDD*v[k]
        if i==0: pts.append(f"0 {val}")
        else:
            prev=VDD*vecs[i-1][k]
            pts.append(f"{t:.3e} {prev}"); pts.append(f"{t+EDGE:.3e} {val}")
    L.append(f"V{n} {n} 0 PWL({' '.join(pts)})")
outs=" ".join(f"o_{i}" for i in range(256))
ins=" ".join(names)
L.append(f"XDUT {ins} {outs} VPWR VGND sha256_round_comb")
for i in range(256): L.append(f"Co{i} o_{i} 0 {CLOAD}")
t0=T; t1=(N+1)*T
L.append(f".tran 20p {t1:.3e}")
L.append(f".meas tran qsup integ i(VDD) from={t0:.3e} to={t1:.3e}")
L.append(".control"); L.append("run")
L.append(f"let e_total = -qsup*{VDD}")
L.append(f"let e_per = e_total/{N}")
L.append("echo RESULT e_total_J $&e_total e_per_eval_J $&e_per")
L.append("quit"); L.append(".endc"); L.append(".end")
open('tb_cmos.sp','w').write("\n".join(L)+"\n")
print("wrote tb_cmos.sp with",N,"vectors")
