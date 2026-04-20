# Interspecific genome SV identification pipeline

## Overview
Tools used in SV identification:

- minimap2 (version 2.28)
- samtools (version 1.15)
- svim-asm (version 1.03)
- SURVIVOR (version 1.0.7)

---

## Pairwise genome alignment

```shell
minimap2 -ax asm5 \
	--cs \
	--eqx \
	-t 20 \
	refenence \
	genome | \
	samtools sort -O BAM -o sample.sorted.bam
samtools index sample.sorted.bam
```

## SV calling

```shell
svim-asm haploid \
	--min_sv_size 50 \
	--max_sv_size 1000000 \
	--types INS,DEL,INV \
	--sample sample sample sample.sorted.bam $refenence
```

## SV merging

```shell
find . -name "*.vcf" > vcf.list
SURVIVOR merge vcf.list 50 1 1 0 0 50 variants.vcf
```
