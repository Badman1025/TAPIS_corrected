#!/bin/bash

# 定义输入和输出目录
input_dir="/data/zhangyu/数据/LR/TAPIS/1.fq_processed"
output_dir="/data/zhangyu/数据/LR/TAPIS/1.fq_processed/fasta"

# 确保输出目录存在
mkdir -p "$output_dir"

# 读取sampleID.txt中的每个样本编号
while read sample_id; do
    # 构造输入文件路径
    input_file="${input_dir}/${sample_id}_full_length.fq"
    
    # 构造输出文件路径
    output_file="${output_dir}/${sample_id}_full_length.fasta"
    
    # 检查输入文件是否存在
    if [ -f "$input_file" ]; then
        # 使用awk处理文件并输出为FASTA格式
        awk 'NR%4==1 {print ">" substr($0, 2)} NR%4==2 {print}' "$input_file" > "$output_file"
        echo "Processed $sample_id"
    else
        echo "File $input_file not found. Skipping..."
    fi
done < "${input_dir}/sampleID.txt"
