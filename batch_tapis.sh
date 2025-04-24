#!/bin/bash

# 定义输入文件夹和输出文件夹
input_folder="/data/zhangyu/数据/LR/TAPIS/1.fq_processed/fasta"
output_folder="/data/zhangyu/数据/LR/TAPIS/2.alignPacBio_batch"
sample_list="/data/zhangyu/数据/LR/TAPIS/1.fq_processed/sampleID.txt"

# 定义其他参数
gmap_index="/data/zhangyu/genome/ENSEMBLE/gmapIndex/hg38_gmapIndex"
genome_fa="/data/zhangyu/genome/ENSEMBLE/Homo_sapiens.GRCh38.dna.primary_assembly.fa"
gtf_file="/data/zhangyu/genome/ENSEMBLE/Homo_sapiens.GRCh38.112.gtf"
threads=10

# 确保输出文件夹存在
mkdir -p "${output_folder}"

# 读取样本列表并逐个处理
while read sample; do
    echo "Processing sample: $sample"
    
    # 构建输入文件路径
    input_file="${input_folder}/${sample}_full_length.fasta"
    
    # 检查输入文件是否存在
    if [[ ! -f "${input_file}" ]]; then
        echo "Error: Input file ${input_file} does not exist. Skipping sample ${sample}."
        continue
    fi

    # 执行比对
    python2 alignPacBio_correction.py -o "${output_folder}" -p ${threads} \
        ${gmap_index} hg38_gmapIndex ${genome_fa} ${input_file}
    
    # 检查比对是否成功
    if [[ $? -ne 0 ]]; then
        echo "Error: Alignment failed for sample ${sample}."
        continue
    fi

    # 重命名输出的BAM文件
    mv "${output_folder}/aligned.bam" "${output_folder}/${sample}_aligned.bam"
    
    # 构建输出BAM文件路径
    output_bam="${output_folder}/${sample}_aligned.bam"
    
    # 执行TAPIS分析
    python2 run_tapis.py -p -o "TAPIS_result_${sample}" ${gtf_file} ${output_bam}
    
    # 检查TAPIS分析是否成功
    if [[ $? -ne 0 ]]; then
        echo "Error: TAPIS analysis failed for sample ${sample}."
        continue
    fi

    echo "Finished processing sample: $sample"
done < "${sample_list}"

echo "All samples have been processed."