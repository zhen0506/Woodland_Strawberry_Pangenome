# Genome-wide selection analysis pipeline

## Overview
Tools used in KaKs analysis:

- bwa (v0.7.17)
- SAMtools (v1.15)
- Sambamba (v0.8.2)
- FreeBayes (v1.3.6)
- BCFtools (v1.15)
- Piawka (v0.8.1)

## Reads mapping for diploids (n=10) and tetraploids (n=10)

```bash
# for diploids:
cat 2x_AA_srr.list | while read id; do echo "bwa mem -t 40 -R \"@RG\tID:$id\tPL:illumina\tPU:illumina\tLB:$id\tSM:$id\" zs11.genome.AA.fa ${id}_1.fastq ${id}_2.fastq | samtools sort -@10 -O bam -o $id.sort.bam" ;done > s2.bwa_alignment_2x.sh
sh s2.bwa_alignment_2x.sh

#for tetraploids:
cat 4x_AACC_srr.list | while read id; do echo "bwa mem -t 40 -R \"@RG\tID:$id\tPL:illumina\tPU:illumina\tLB:$id\tSM:$id\" zs11.genome.fa ${id}_1.fastq ${id}_2.fastq | samtools sort -@10 -O bam -o $id.sort.bam" ;done > s2.bwa_alignment_4x.sh
sh s2.bwa_alignment_4x.sh
```

## Variants calling and invariant sites including

```bash
# Remove PCR duplicates
for i in *sort.bam ;do echo "sambamba markdup -r -t 30 $i ${i%%.*}.rmdup.bam" ;done > s3.remove_dup.sh
sh s3.remove_dup.sh

# Then we calling genomic varient for these 20 samples chrom by chrom, and also keeping the invariant sties:
cat AA.ids | while read id; do echo "freebayes -f zs11.genome.AA.fa -r $id --ploidy 2 --min-alternate-fraction 0.2 --min-coverage 5 --use-best-n-alleles 4 --report-monomorphic --bam-list all_AA.bam.list | bcftools view -Oz -o rapeseed.$id.2x_4x.vcf.gz" ;done > s4.freebayes_snp_AA.sh
sh s4.freebayes_snp_AA.sh

# Collecting SNP:
for i in rapeseed.*4x.vcf.gz ;do echo "bcftools view --include 'TYPE=\"snp\" || TYPE=\"ref\"' -O z -o ${i%.vcf*}.piawka.vcf.gz $i" ;done > s5.without_indel.sh
sh s5.without_indel.sh
```

## Using piawka for Dxy calculation for gene regions (adding 500 bp upstream of TSS) between diploid and tetraploid.

```bash
for i in *piawka.vcf.gz ; do echo "tabix $i ; piawka -g rapeseed.groups.CC -v $i -b zs11.v0.bed.chr.CC -j 20 > $i.result" ;done > s6.piawka_CC.sh
sh s6.piawka_CC.sh
```

