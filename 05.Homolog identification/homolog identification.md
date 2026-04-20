# Homologs identification pipeline 

## Overview
Tools used in homologs identification:

- blast (version 2.14.1+)
- MCScanX (version 1.0.0)
- perl (version 5.38.2)

---

## MCScanX workflow

```shell
awk '$3 == "gene" {print $1 "\t" $4 "\t" $5 "\t" $9}' genome1.gff3 | sed 's/ID=gene://;s/;.*//' > genome1.position
awk '$3 == "gene" {print $1 "\t" $4 "\t" $5 "\t" $9}' genome2.gff3 | sed 's/ID=gene://;s/;.*//' > genome2.position
cat genome1.position genome2.position > combine.gff
cat genome1.prot.faa genome2.prot.faa > combine.faa
makeblastdb -in combine.faa -dbtype prot -out combine_db
blastp -query combine.faa -db combine_db -outfmt 6 -out combine.blast -evalue 1e-10
MCScanX combine -b 2
perl 1.collinearity_extract.pl combine.collinearity combine.collinearity.info
perl 2_duplicate.pl
perl 3_duplicate_unique.pl
cat combine.collinearity.Rmduplicate collinearity.duplicate.unique > homolog.txt
```

