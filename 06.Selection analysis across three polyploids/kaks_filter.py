import sys
import re

input_file = sys.argv[1] 
output_file = sys.argv[2]

KS_MIN = 0.001
KS_MAX = 2
KAKS_MAX = 10

with open(input_file) as fin, open(output_file, "w") as fout:

    header = fin.readline().strip()
    fout.write(header + "\n")

    for line in fin:

        cols = re.split(r'\s+', line.strip())

        if len(cols) < 5:
            continue

        pair, method, ka, ks, kaks = cols[:5]

        # 过滤 NA
        if "NA" in (ka, ks, kaks):
            continue

        try:
            ka = float(ka)
            ks = float(ks)
            kaks = float(kaks)
        except ValueError:
            continue

        if KS_MIN < ks < KS_MAX and kaks < KAKS_MAX:
            fout.write(line)
