import random
N=16; T=4e-9; EDGE=50e-12; VDD=1.8; CLOAD=5e-15
random.seed(20261218)
names=[f"a_{i}" for i in range(32)]+[f"b_{i}" for i in range(32)]
vecs=[[random.getrandbits(1) for _ in names] for _ in range(N+1)]
L=["* full-circuit: 32-bit adder on sky130_fd_sc_hd",
   ".lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt",
   ".include /root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice",
   ".include add32_cells.sp","VDD VPWR 0 1.8","VSS VGND 0 0"]
for k,n in enumerate(names):
    pts=[f"0 {VDD*vecs[0][k]}"]
    for i in range(1,N+1):
        t=i*T; pts.append(f"{t:.3e} {VDD*vecs[i-1][k]}"); pts.append(f"{t+EDGE:.3e} {VDD*vecs[i][k]}")
    L.append(f"V{n} {n} 0 PWL({' '.join(pts)})")
outs=" ".join(f"s_{i}" for i in range(32))
L.append(f"XDUT {' '.join(names)} {outs} VPWR VGND add32")
for i in range(32): L.append(f"Cs{i} s_{i} 0 {CLOAD}")
L.append(f".tran 50p {(N+1)*T:.3e}")
L.append(".control"); L.append("run")
L.append(f"meas tran qq integ i(VDD) from={T:.3e} to={(N+1)*T:.3e}")
L.append(f"let en = -qq*{VDD}"); L.append(f"let eper = en/{N}")
L.append("echo RESULT full_circuit_per_eval $&eper"); L.append("quit"); L.append(".endc"); L.append(".end")
open('tb_full.sp','w').write("\n".join(L)+"\n")
