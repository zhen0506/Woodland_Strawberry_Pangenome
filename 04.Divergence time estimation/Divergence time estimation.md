# Species divergence time estimation pipeline

## Overview
Tools used in divergence time estimation:

- orthofinder (version 3.0.1b1)
- mafft (version 7.525)
- iqtree2 (version 2.0.7)
- astral (version 5.7.8)
- trimAl (version 1.5)
- mcmctree (version 4.9j)

---

## ASTRAL tree based on single-copy orthologue sequences

```shell
orthofinder -f ./protein_seqs
mkdir alignments
for gene in Single_Copy_Orthologue_Sequences/*.fa; do
  mafft --auto $gene > alignments/$(basename $gene)
  iqtree2 -s alignments/$(basename $gene) -m MFP -bb 1000
done
cat alignments/*fa.treefile > ./all_gene_trees.tre
java -jar astral.5.7.8.jar \
	-i all_gene_trees.tre \
	-o astral_species_tree.tre > astral.log
trimal -in all_gene_trees.fasta -phylip_paml -out manual_concat_trimal.phy
```

## mcmctree construction

```shell
python concatenate.py ./alignments/*.fasta
trimal -in ../manual_concat.fasta -phylip_paml -out manual_concat_trimal.phy
mcmctree mcmctree.ctl
```

```
# mcmctree.ctl
          seed = -1
       seqfile = manual_concat.phy
      treefile = astral_species_tree.tre
       outfile = out

         ndata = 1
       seqtype = 0  * 0: nucleotides; 1:codons; 2:AAs
       usedata = 1    * 0: no data; 1:seq like; 2:use in.BV; 3: out.BV
         clock = 2    * 1: global clock; 2: independent rates; 3: correlated rates
       RootAge = '<0.4'  * safe constraint on root age, used if no fossil for root.

         model = 4    * 0:JC69, 1:K80, 2:F81, 3:F84, 4:HKY85
         alpha = 0    * alpha for gamma rates at sites
         ncatG = 5    * No. categories in discrete gamma

     cleandata = 0    * remove sites with ambiguity data (1:yes, 0:no)?

       BDparas = 1 0.5 0.3    * birth, death, sampling
   kappa_gamma = 6 2      * gamma prior for kappa
   alpha_gamma = 1 1      * gamma prior for alpha

   rgene_gamma = 2 2   * gamma prior for overall rates for genes
  sigma2_gamma = 1 10    * gamma prior for sigma^2     (for clock=2 or 3)

      finetune = 1: 0.1  0.1  0.1  0.01 .5  * auto (0 or 1) : times, musigma2, rates, mixing, paras, FossilErr

         print = 1
        burnin = 20000
      sampfreq = 10
       nsample = 200000

*** Note: Make your window wider (100 columns) before running the program.
```

