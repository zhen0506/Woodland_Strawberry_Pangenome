#!/usr/bin/env python3
"""
提取直系同源基因序列
"""

import sys
import os
from Bio import SeqIO

def main():
    if len(sys.argv) != 5:
        print("用法: python extract_orthologs.py <orthologs.txt> <cds.fa> <pep.fa> <output_dir>")
        sys.exit(1)
    
    orthologs_file, cds_file, pep_file, out_dir = sys.argv[1:]
    os.makedirs(out_dir, exist_ok=True)
    
    # 读取序列
    cds = {r.id: str(r.seq) for r in SeqIO.parse(cds_file, "fasta")}
    pep = {r.id: str(r.seq) for r in SeqIO.parse(pep_file, "fasta")}
    
    # 解析orthologs
    orthologs = []
    with open(orthologs_file) as f:
        next(f)  # 跳过表头
        for line in f:
            if line.strip():
                parts = line.strip().split('\t')
                orthologs.append((parts[0], parts[1], parts[2]))
    
    # 提取序列
    for query, t1, t2 in orthologs:
        name = query.split('.')[0]
        
        # 写入CDS
        with open(f"{out_dir}/{name}_cds.fasta", 'w') as f:
            f.write(f">{t1}\n{cds[t1]}\n")
            f.write(f">{t2}\n{cds[t2]}\n")
        
        # 写入蛋白质
        with open(f"{out_dir}/{name}_pep.fasta", 'w') as f:
            f.write(f">{t1}\n{pep[t1]}\n")
            f.write(f">{t2}\n{pep[t2]}\n")
        
        # 同时添加到合并文件
        #with open(f"{out_dir}/all_cds.fasta", 'a') as f:
        #    f.write(f">{query}|{t1}\n{cds[t1]}\n")
        #    f.write(f">{query}|{t2}\n{cds[t2]}\n")
        
        #with open(f"{out_dir}/all_pep.fasta", 'a') as f:
        #    f.write(f">{query}|{t1}\n{pep[t1]}\n")
        #    f.write(f">{query}|{t2}\n{pep[t2]}\n")
    
    print(f"完成! 提取了 {len(orthologs)} 个基因对到 {out_dir}/")

if __name__ == "__main__":
    main()
