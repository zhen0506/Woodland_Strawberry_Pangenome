#!/usr/bin/env python3
"""
从两个BLAST结果文件中提取同源基因对
输入: 两个BLAST结果文件（格式相同）
输出: 同源基因对列表
"""

import sys

def parse_blast_file(filename):
    """
    解析BLAST结果文件，提取查询基因和目标基因的对应关系
    返回字典: {query_gene: target_gene}
    """
    mapping = {}
    
    with open(filename, 'r') as f:
        for line in f:
            fields = line.strip().split('\t')
            if len(fields) >= 3:
                query = fields[0]      # 第一列：查询基因
                target = fields[2]     # 第三列：目标基因
                # 如果同一查询基因有多个匹配，保留第一个（最佳匹配）
                if query not in mapping:
                    mapping[query] = target
    
    return mapping

def extract_gene_pairs(file1, file2):
    """
    从两个BLAST文件中提取同源基因对
    返回: 列表，每行为 [query, target1, target2]
    """
    # 解析两个文件
    map1 = parse_blast_file(file1)
    map2 = parse_blast_file(file2)
    
    # 找出共同的查询基因
    common_queries = set(map1.keys()) & set(map2.keys())
    
    # 生成基因对
    pairs = []
    for query in sorted(common_queries):
        pairs.append([query, map1[query], map2[query]])
    
    return pairs

def main():
    # 文件路径
    file1 = "blast_result_1.txt"  # 第一个BLAST结果文件
    file2 = "blast_result_2.txt"  # 第二个BLAST结果文件
    output = "gene_pairs.txt"      # 输出文件
    
    # 如果提供了命令行参数
    if len(sys.argv) >= 3:
        file1 = sys.argv[1]
        file2 = sys.argv[2]
    if len(sys.argv) >= 4:
        output = sys.argv[3]
    
    # 提取基因对
    pairs = extract_gene_pairs(file1, file2)
    
    # 输出结果
    with open(output, 'w') as f:
        f.write("query_gene\ttarget_gene_file1\ttarget_gene_file2\n")
        for pair in pairs:
            f.write('\t'.join(pair) + '\n')
    
    # 打印到屏幕
    print(f"找到 {len(pairs)} 个同源基因对")
    print("\n前10个结果:")
    for pair in pairs[:10]:
        print(f"{pair[0]} -> {pair[1]} | {pair[2]}")
    
    print(f"\n结果已保存到: {output}")

if __name__ == "__main__":
    main()
