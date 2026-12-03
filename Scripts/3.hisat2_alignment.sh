#!/bin/bash
set -euo pipefail

#Indicate the directories for the input files (usually the processed, trimmed and filtered files, as well as the reference index)
INPUT="/mnt/d/RNA/F25A430001826_ZEArqjyR/72h/Preprocessing_results/Preprocessed_FASTQ" #set the path to your desire
INDEX="/mnt/d/GenomeIndex/Zea_mays_B73" #set the path to your desire
OUTPUT_DIR="/mnt/d/RNA/F25A430001826_ZEArqjyR/72h/mapped_reads" #indicate the output directory, where you will save the mapped reads
THREADS=8

#Do some sanity checks before starting the alignment
echo "Checking input directory:"
ls "$INPUT" #lists all the files in the INPUT directory

mkdir -p "$OUTPUT_DIR" #create the directory where you will save the mapped reads
mkdir -p "$OUTPUT_DIR/Logs"

for r1 in $INPUT/*_1_trimmed.fq.gz; do
    filename=$(basename "$r1" _1_trimmed.fq.gz)
    r2=$INPUT/${filename}_2_trimmed.fq.gz

    echo "Processing sample: $filename"

    if [[ ! -f "$r2" ]]; then
        echo "ERROR: missing pair for $filename" >&2
        continue
    fi

    hisat2 -p "$THREADS" \
        -x "$INDEX" \
        -1 "$r1" -2 "$r2" \
    | samtools sort -o "$OUTPUT_DIR/${filename}_sorted.bam"\

    #Index BAM files and create the .bai file
    samtools index "$OUTPUT_DIR/${filename}_sorted.bam"
done
