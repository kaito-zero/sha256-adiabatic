# Same chain deck, same devices, same loads; only the clock ORDER changes.
# Retractile (Hall 1992): phases rise in level order and fall in reverse, so a
# gate's inputs stay valid until it has recovered.  Period 5R.
#   PHI0  rise [0,R]   high [R,3R]   fall [3R,4R]   low [4R,5R]
#   PHI1  low [0,R]    rise [R,2R]   fall [2R,3R]   low [3R,5R]
import re, sys
src, dst, R = sys.argv[1], sys.argv[2], float(sys.argv[3])
s = open(src).read()
ncyc = 5
def pwl(edges):
    pts = ['0 0']
    for c in range(ncyc):
        b = c * 5 * R
        for t, v in edges:
            pts.append(f'{b + t*R:.5g}n {v}')
    return 'PWL(' + ' '.join(pts) + ')'
phi0 = pwl([(1, 1.8), (3, 1.8), (4, 0), (5, 0)])
phi1 = pwl([(1, 0), (2, 1.8), (3, 0), (5, 0)])
s = re.sub(r'^VPHI0 PHI0 0 PWL\(.*\)$', f'VPHI0 PHI0 0 {phi0}', s, flags=re.M)
s = re.sub(r'^VPHI1 PHI1 0 PWL\(.*\)$', f'VPHI1 PHI1 0 {phi1}', s, flags=re.M)
s = re.sub(r'^VPHI2 PHI2 0 PWL\(.*\)$', 'VPHI2 PHI2 0 0', s, flags=re.M)
s = re.sub(r'^VPHI3 PHI3 0 PWL\(.*\)$', 'VPHI3 PHI3 0 0', s, flags=re.M)
P = 5 * R; ta, tb = 2 * P, 5 * P
s = re.sub(r'^\.tran .*$', f'.tran {R/100:.4g}n {tb:.5g}n', s, flags=re.M)
s = re.sub(r'from=\S+ to=\S+', f'from={ta:.5g}n to={tb:.5g}n', s)
s = s.replace('-ediss/3', '-ediss/3').replace('-eup/3', '-eup/3')
open(dst, 'w').write(s)
