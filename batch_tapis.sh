#!/bin/bash

input_folder="/data/LR/TAPIS/1.fq_processed/fasta"
output_folder="/data/LR/TAPIS/2.alignPacBio_batch"
sample_list="/data/LR/TAPIS/1.fq_processed/sampleID.txt"

gmap_index="/data/genome/ENSEMBLE/gmapIndex/hg38_gmapIndex"
genome_fa="/data/genome/ENSEMBLE/Homo_sapiens.GRCh38.dna.primary_assembly.fa"
gtf_file="/data/genome/ENSEMBLE/Homo_sapiens.GRCh38.112.gtf"
threads=10

mkdir -p "${output_folder}"

while read sample; do
    echo "Processing sample: $sample"
    
    input_file="${input_folder}/${sample}_full_length.fasta"
    
    if [[ ! -f "${input_file}" ]]; then
        echo "Error: Input file ${input_file} does not exist. Skipping sample ${sample}."
        continue
    fi

    python2 alignPacBio_correction.py -o "${output_folder}" -p ${threads} \
        ${gmap_index} hg38_gmapIndex ${genome_fa} ${input_file}
    
    if [[ $? -ne 0 ]]; then
        echo "Error: Alignment failed for sample ${sample}."
        continue
    fi

    mv "${output_folder}/aligned.bam" "${output_folder}/${sample}_aligned.bam"
    
    output_bam="${output_folder}/${sample}_aligned.bam"
    
    python2 run_tapis.py -p -o "TAPIS_result_${sample}" ${gtf_file} ${output_bam}
    
    if [[ $? -ne 0 ]]; then
        echo "Error: TAPIS analysis failed for sample ${sample}."
        continue
    fi

    echo "Finished processing sample: $sample"
done < "${sample_list}"

echo "All samples have been processed."
