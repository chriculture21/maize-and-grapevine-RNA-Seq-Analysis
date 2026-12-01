#This script runs through all the fasta files generated from an RNA-Seq Illumina run, 
#and creates html files to assess the quality of the reads, as well as the final filtered and clean files for analysis. 

#!/bin/bash
set -euo pipefail

#Install FastQC and Fastp if not previously installed
#sudo apt install fastqc
#sudo apt install fastp
#if you don't have space in your local computer and you want to save your results in an external disk drive, 
#then you have to specify the path with /mnt/.....otherwise you use -p and you do it in your parent location

INPUT_DIR="/mnt/d/RNA/F25A430001826_ZEArqjyR/72h/Input_files"
OUTPUT_DIR="/mnt/d/RNA/F25A430001826_ZEArqjyR/72h/Preprocessing_results"
THREADS=8

#Create directories for the output
mkdir -p "$OUT_DIR/FastQC_Results" "$OUT_DIR/Preprocessed_FASTQ"

fastqc -t "$THREADS" "$INPUT_DIR"/*.fq.gz --outdir="$OUT_DIR/FastQC_Results"

#Loop through all FASTQ files in the input directory
for r1 in $INPUT_DIR/*_1.fq.gz; do #the star here represents the basename, and the path is the input folder
    #Extract the file name without the path and extension
    filename=$(basename "$r1" _1.fq.gz)
	r2=$INPUT_DIR/${filename}_2.fq.gz
	
	if [[ ! -f "$r2" ]]; then
		echo "Warning: no mate file found!"
		continue
	fi
    
	echo "Processing sample: $filename..."
	
    #Run Fastp to trimm and filter adapters and low-quality sequences
    fastp \
        -i "$r1" -I "$r2" \
        -o "$OUT_DIR/Preprocessed_FASTQ/${filename}_1_trimmed.fq.gz" \
        -O "$OUT_DIR/Preprocessed_FASTQ/${filename}_2_trimmed.fq.gz" \
        --detect_adapter_for_pe \
        -w "$THREADS" \
        -h "$OUT_DIR/Preprocessed_FASTQ/${filename}_fastp.html" \
        -j "$OUT_DIR/Preprocessed_FASTQ/${filename}_fastp.json"

done

echo "Preprocessing complete. fastQC results are in FastQC_Results folder and processed files are stored in the Preprocessed_FASTQ directory." 

multiqc "$OUTPUT_DIR" -o "$OUTPUT_DIR/MultiQC_report"
