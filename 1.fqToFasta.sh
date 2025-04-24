#!/bin/bash

input_dir="/data/LR/TAPIS/1.fq_processed"
output_dir="/data/LR/TAPIS/1.fq_processed/fasta"

mkdir -p "$output_dir"

while read sample_id; do
    input_file="${input_dir}/${sample_id}_full_length.fq"
    
    output_file="${output_dir}/${sample_id}_full_length.fasta"
    
    if [ -f "$input_file" ]; then
        awk 'NR%4==1 {print ">" substr($0, 2)} NR%4==2 {print}' "$input_file" > "$output_file"
        echo "Processed $sample_id"
    else
        echo "File $input_file not found. Skipping..."
    fi
done < "${input_dir}/sampleID.txt"
