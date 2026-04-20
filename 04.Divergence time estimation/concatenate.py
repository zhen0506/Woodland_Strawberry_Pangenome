from Bio import AlignIO, SeqIO
from collections import defaultdict
import sys

def concatenate_alignments(alignment_files):
    # 收集所有物种的所有序列
    species_sequences = defaultdict(dict)
    gene_lengths = []
    
    for file in alignment_files:
        alignment = AlignIO.read(file, "fasta")
        gene_lengths.append(alignment.get_alignment_length())
        
        for record in alignment:
            seq_id = record.id.split("|")[0]  # 只使用第一个单词作为ID
            species_sequences[seq_id][file] = str(record.seq)
    
    # 创建串联比对
    concatenated = []
    for species, genes in species_sequences.items():
        concatenated_seq = ""
        for i, file in enumerate(alignment_files):
            if file in genes:
                concatenated_seq += genes[file]
            else:
                concatenated_seq += "?" * gene_lengths[i]
        
        concatenated.append(f">{species}\n{concatenated_seq}")
    
    return "\n".join(concatenated)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python concatenate.py file1.fasta file2.fasta ...")
        sys.exit(1)
    
    result = concatenate_alignments(sys.argv[1:])
    with open("manual_concat.fasta", "w") as f:
        f.write(result)