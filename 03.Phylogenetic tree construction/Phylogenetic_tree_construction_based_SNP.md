# SNP-based phylogenetic tree construction pipeline

## Overview
Tools used in SNP calling and tree construction:

- GATK4 (version 4.6.1)
- vcftools (version 0.1.16)
- iqtree2 (version 2.0.7)
- astral (version 5.7.8)
- paup (version 4.0)

---

## Variants calling

```shell
reference=Fragaria_vesca_v4.0.a1.fasta
gatk --java-options -Xmx16G HaplotypeCaller \
	--emit-ref-confidence GVCF \
	-R $reference \
	-I sample.realn.bam \
	-O sample.g.vcf.gz
gatk --java-options -Xmx16G CombineGVCFs \
	--reference $reference \
	${sample_gvcfs} \
	--output population.g.vcf.gz
gatk --java-options -Xmx16G GenotypeGVCFs \
	--reference $reference \
	--variant population.g.vcf.gz \
	--output population.vcf.gz
gatk --java-options -Xmx16G SelectVariants \
	--select-type-to-include SNP \
	--reference $reference \
	--variant population.vcf.gz \
	--output population.raw.snp.vcf.gz
gatk --java-options -Xmx16G VariantFiltration \
	--variant population.raw.snp.vcf.gz \
	--filter-expression "QD < 2.0 || FS > 60.0 || MQ < 40.0 || SOR > 3.0 || MQRankSum < -12.5 || ReadPosRankSum < -8.0" \
	--filter-name "snp_filter" \
	--genotype-filter-expression "DP < 2 || DP > 50" \
	--genotype-filter-name "dp_fail" \
	--output population.flag.snp.vcf.gz
gatk --java-options -Xmx16G SelectVariants \
	--exclude-filtered true \
	--restrict-alleles-to BIALLELIC \
	--reference $reference \
	--variant population.flag.snp.vcf.gz \
	--output population.hardfiltered.snp.vcf.gz
vcftools --gzvcf population.hardfiltered.snp.vcf.gz \
	--max-missing 0.9 \
	--maf 0.05 \
	--recode \
	--recode-INFO-all \
	--stdout | bgzip -c \
	>  population.maffiltered.snp.vcf.gz
python vcf2phylip.py \
	-i ./SNP/population.maffiltered.snp.vcf.gz \
	-o population.maffiltered.snp.phy
```

## ASTRAL tree construction

```shell
iqtree2 -s population.maffiltered.snp.phy \
	-S partition.txt \
	--prefix Genetree/loci \
	-T AUTO
java -jar astral.5.7.8.jar \
	-i ./Genetree/loci.treefile \
	-o species_tree.tre > astral.log
```

## Concatenated tree construction

```shell
iqtree2 -s population.maffiltered.snp.phy \
	-B 1000 \
	-T AUTO \
	--prefix population \
	-alrt 1000 \
	-m MFP
```

## SVD Quartets tree construction

```shell
paup4a169_ubuntu64 species.nex
```

