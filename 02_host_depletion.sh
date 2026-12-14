#!/bin/bash

export PATH=/programs/minimap2-2.30:$PATH


# 1. DEFINE INPUTS AND OUTPUTS
READS="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/filtlong_1000bp/ISC_HMW_filtered_1000bpMINIMUM.fastq"
REF_GENOME="/local/workdir/MGX2/ncbi_datasets/IScapularis/GCF_016920785.2_ASM1692078v2_genomic.fna.gz"
OUTDIR="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/filtlong_1000bp/BINNING"

# Define output file names
DEPLETED_FASTQ="${OUTDIR}/pathogen_reads_depleted.fastq"
MAPPING_LOG="${OUTDIR}/minimap2_mapping.log"

# Server resource allocation
THREADS=16


# 2. RUN PIPELINE (Minimap2 aligned piped straight to Samtools)
echo "[STEP 1/2] Mapping reads against Ixodes scapularis genome and filtering..."
echo "          (Extracting only unmapped reads via samtools -f 4)"

# minimap2 natively streams gzipped (.gz) reference files, no need to gunzip first.
minimap2 -ax map-ont -t "$THREADS" "$REF_GENOME" "$READS" 2> "$MAPPING_LOG" | \
samtools view -b -f 4 -@ "$THREADS" | \
samtools fastq -@ "$THREADS" > "$DEPLETED_FASTQ"

# 5. POST-PROCESSING SUMMARY
echo "[STEP 2/2] Pipeline complete. Generating read counts..."
echo "--------------------------------------------------"

INITIAL_COUNT=$(grep -c "^+" "$READS")
FINAL_COUNT=$(grep -c "^+" "$DEPLETED_FASTQ")
REMOVED_COUNT=$((INITIAL_COUNT - FINAL_COUNT))

echo "RESULTS SUMMARY:"
echo "Initial input reads (>=1000bp):  $INITIAL_COUNT"
echo "Retained pathogen reads:         $FINAL_COUNT"
echo "Host tick reads removed:         $REMOVED_COUNT"
echo "--------------------------------------------------"
echo "Cleaned FASTQ saved to: $DEPLETED_FASTQ"
echo "Mapping log saved to:    $MAPPING_LOG"
echo "Pipeline finished successfully at $(date)"