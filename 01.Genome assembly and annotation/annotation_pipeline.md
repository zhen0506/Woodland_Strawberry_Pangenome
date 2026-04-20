# Annotation pipeline

## Overview
Tools used in annotation and quality assessment of five genomes:

- EDTA ( version 2.2.2)
- GenoMa (version 1.9)
- braker3 (version 3.0.8)
- hisat2 (version 2.2.1)
- EVidenceModeler (EVM, version 2.1.0)
- BUSCO (version 5.8.3)

---

## 1. Repeats annotation & masking

### TE annotation

```shell
EDTA.pl --genome genome.fa \
		--overwrite 1 \
		--sensitive 1 \
		--anno 1 \
		--evaluate 1
```

### Genome soft-masking 

```shell
perl code/EDTA/bin/make_masked.pl \
	-genome genome.fa \
	-minlen 80 \
    -hardmask 0 \
    -t 10 \
    -rmout genome.fa.mod.EDTA.TEanno.out
```

## 2. Gene annotation using BRAKER3

### RNA-seq evidences 
```shell
hisat2-build genome.fa genome
hisat2 --dta -x genome -1 R1.fq -2 R2.fq | samtools sort > filename.bam
samtools index filename.bam
```

### De novo prediction and transcriptome evidence generation using BRAKER3

```shell
braker.pl \
  --genome=genome_softmask \
  --bam=filename.bams \
  --species=genome \
  --threads=48 \
  --gff3 \
  --softmasking
```

## 3. Gene annotation using GeMoMa

### Homology-based evidences  

- Fragaria_vesca_v4.0.a2 (source: GDR https://www.rosaceae.org/species/fragaria_vesca/genome_v4.0.a2)

```shell
GeMoMa GeMoMaPipeline \
	outdir=./Gemoma \
	GeMoMa.Score=ReAlign \
	AnnotationFinalizer.r=NO \
	AnnotationFinalizer.u=YES \
	o=true \
	a=Fragaria_vesca_v4.0.a2.genes.gff3 \
	g=Fragaria_vesca_v4.0.a1.fasta \
	t=genome.fa
GeMoMa_gff_to_gff3.pl final_annotation.gff > GeMoMa.gff3
```

### UTR prediction

```shell
samtools merge merged.bam filename.bams
java -jar -Xmx200g GeMoMa.jar CLI ERE m=merged.bam outdir=ere_results
java -jar -Xmx200g GeMoMa.jar CLI AnnotationFinalizer \
	g=genome.fa \
	a=GeMoMa.gff3 \
	u=YES \
	i=ere_results/introns.gff \
	r=1 \
	c=UNSTRANDED \
	coverage_unstranded=ere_results/coverage.bedgraph \
	p=filename \
	outdir=output
```

## 4. EVM merge

### Evidence weight file example
```
ABINITIO_PREDICTION GeMoMa 1
ABINITIO_PREDICTION BRAKER3 3
```

### Running EVM
```shell
cat GeMoMa_gff3 Braker3_gff3 > gene_predictions.gff3
EVidenceModeler --sample_id genome \
	--genome genome_fasta \
	--gene_predictions gene_predictions.gff3 \
	--segmentSize 1000000 \
	--overlapSize 200000 \
	--weights weights.txt
```

## 5. BUSCO Completeness

```
busco -i final.proteins.fa -l embryophyta_odb12 -m proteins -o busco_out
```
