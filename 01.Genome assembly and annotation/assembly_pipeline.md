# Genome assembly pipeline

## Overview

Tools used in assembling five diploid strawberry genomes:

- bam2fastq (version 3.5.0)
- seqkit (version 2.13.0)
- hifiasm (version 0.24.0)
- juicer (version 1.6)
- juicerbox (version 1.11.08)
- 3D-DNA pipeline (version 201008)
- RagTag (version 2.1.0)

## 1. Sequencing data preparation

### Convert HiFi sequencing data from BAM to FASTQ format

```shell
bam2fastq filename.bam --output filename
```

### Reads length statistics

```shell
seqkit fx2tab --length --name filename.fastq.gz | cut -f 2 > lengths.filename.txt
```

## 2. draft genome assembly

### Running hifiasm

```shell
hifiasm -t 20 filename.fastq.gz -o filename.asm
```

### Extracting primary contigs from GFA file

```shell
awk '/^S/{print ">"$2;print $3}' \
	filename.asm.bp.p_ctg.gfa  \
	> filename.contigs.fa
```

## 3. Scaffolding with Hi-C data

```shell
# dataset preparation:index and generate_site_positions
bwa index filename.contigs.fa
python generate_site_positions.py DpnII filename filename.contigs.fa
awk 'BEGIN{OFS="\t"}{print $1, $NF}' filename_DpnII.txt > filename.chrom.sizes
# run juicer
juicer.sh -t 20 -g filename -d ./work -s DpnII -z references/filename.contigs.fa -p filename.chrom.sizes -y filename_DpnII.txt -D ./ --assembly
# manual correction
juicebox manual correction
# 3D-DNA pipeline
run-asm-pipeline-post-review.sh -r filename.review.assembly references/filename.contigs.fa aligned/merged_nodups.txt
```

## 4. Scaffolding with RagTag for rest genomes

```shell
ragtag.py scaffold \
	-t 20 \
	-C reference.fasta \
	filename.contigs.fa
```

## 5. Assembly quality evaluation

```shell
# quality value (QV)
meryl k=21 count memory=32G threads=20 output genome.read_db_sorted filename.fastq.gz
merqury.sh --hifi genome.read_db_sorted ../genome.Rename.fa output
# LTR Assembly Index (LAI)
perl ~/bin/LTR_retriever/LAI \
    -genome genome.fasta \
    -intact genome.mod.EDTA.TEanno.LTR.pass.list \
    -all your_genome.out.EDTA.TEanno.out \
    -q
```

