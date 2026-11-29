# Builds figures/duplication.dat: session 1 vs its copy (session 2), one point per minute.
# Usage: python code/make_duplication_figure_data.py data/smoke_detection_iot.csv figures/duplication.dat
import csv, sys

src, dst = sys.argv[1], sys.argv[2]
rows = list(csv.DictReader(open(src)))
sessions, cur = [], None
for r in rows:                      # CNT restarts at 0 at the start of each session
    if r["CNT"] == "0":
        cur = []
        sessions.append(cur)
    cur.append(r)
s1, s2 = sessions[0], sessions[1]
assert len(s1) == len(s2)

with open(dst, "w") as f:
    f.write("t_min h2_s1 h2_s2 temp_s1 temp_s2 fire\n")
    for a, b in list(zip(s1, s2))[::60]:   # 1 Hz -> one point per minute
        f.write(f"{int(a['CNT'])/60:.2f} {a['Raw H2']} {b['Raw H2']} "
                f"{a['Temperature[C]']} {b['Temperature[C]']} {a['Fire Alarm']}\n")
print("wrote", dst)
