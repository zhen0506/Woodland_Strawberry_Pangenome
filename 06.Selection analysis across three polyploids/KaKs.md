# KaKs pipeline

## Overview
Tools used in KaKs analysis:

- palign
- python3
- perl
- mafft (v7.490)
- KaKs_Calculator (v3)

## Step 1. Set a reference, like TAIR, then collect two targets, e.g., Oryza officinalis (CC) and Oryza alta (CCDD).

```bash
palign Araport11_pep.fa Oalta.protein.fa blastp -p 40 -outfmt '6 qseqid qlen sseqid slen frames pident nident length mismatch gapopen qstart qend sstart send evalue bitscore' -e 1e-3 -n tair.in.Oalta.protein.fa.bp &> log

palign Araport11_pep.fa Oo.pep1.fasta blastp -p 40 -outfmt '6 qseqid qlen sseqid slen frames pident nident length mismatch gapopen qstart qend sstart send evalue bitscore' -e 1e-3 -n tair.in.Oofficinalis.protein.fa.bp &> log &
```

## Step2. Obatin gene pairs

```bash
grep OalC tair.in.Oalta.protein.fa.bp | awk '!i[$1]++' > tair.in.Oalta.protein.fa.bp.top1 

python get_gene_pairs.py tair.in.Oofficinalis.protein.fa.bp.top1 tair.in.Oalta.protein.fa.bp.top1 rice.C.tair.pairs.txt &> log

cat Oo.cds1.fasta ../Oalta.CDS.fa > all.cds.background.fa &
cat Oo.pep1.fasta ../Oalta.protein.fa > all.pep.background.fa &

python extract_seqs.py rice.C.tair.pairs.txt all.cds.background.fa all.pep.background.fa genome_wide_ortho_seqs &> log
```

## Step3. Sequence alignment and kaks values calculation

```bash
for i in AT*pep.fasta ;do echo "mafft $i > $i.mft ; mafft ${i%_*}_cds.fasta > ${i%_*}_cds.fasta.mft ; perl pal2nal.pl -output fasta $i.mft ${i%_*}_cds.fasta.mft > ${i%_*}.aln ; perl fasta2axt.pl ${i%_*}.aln ; KaKs -i ${i%_*}.aln.axt -m YN -o ${i%_*}.kaks" ;done > run_ortho_kaks.sh
sh run_ortho_kaks.sh

cat genome_wide_ortho_seqs/*kaks |grep -v Method |cut -f-7 > raw_kaks.result

python kaks_filter.py raw_kaks.result raw_kaks.result.filter
```
