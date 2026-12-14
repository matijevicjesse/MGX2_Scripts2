#!/usr/bin/env bash
# 03_minimap_references.sh
# Step 3: Map Borrelia, Rickettsia, and Ixodes reference genomes to polished assembly

# ========================
# TOOL PATHS
# ========================
export PATH=/programs/minimap2-2.30:$PATH
export PATH=/programs/samtools/bin:$PATH

# ========================
# PARAMETERS
# ========================
THREADS=12
OUTDIR="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/filtlong_1000bp/REFERENCE_ALIGNMENTS"

# Input: polished assembly from script 02
FINAL_ASM="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/filtlong_1000bp/POLISHING/polished_genome.racon.fasta"

# Reference genomes
BB_REF="/local/workdir/MGX2/ncbi_datasets/BorelliaBurgdorferi/637000110.fna"

# Output directories
BB_OUT="${OUTDIR}/borrelia_map"

TOPN=5

mkdir -p "${BB_OUT}" "${RICK_OUT}"

# ========================
# BORRELIA MAPPING
# ========================
echo ">>> Mapping Borrelia burgdorferi reference to polished assembly"

minimap2 -a -x asm5 -t "${THREADS}" "${FINAL_ASM}" "${BB_REF}" \
  | samtools view -b -o "${BB_OUT}/bbref_vs_contigs.bam"
samtools sort -@ "${THREADS}" -o "${BB_OUT}/bbref_vs_contigs.sorted.bam" "${BB_OUT}/bbref_vs_contigs.bam"
samtools index "${BB_OUT}/bbref_vs_contigs.sorted.bam"
rm "${BB_OUT}/bbref_vs_contigs.bam"

echo ">>> Top ${TOPN} contigs aligned to Borrelia (by mapped bases):"
samtools idxstats "${BB_OUT}/bbref_vs_contigs.sorted.bam" \
  | sort -k3,3nr \
  | head -n "${TOPN}"

samtools idxstats "${BB_OUT}/bbref_vs_contigs.sorted.bam" \
  | sort -k3,3nr \
  | head -n "${TOPN}" \
  | cut -f1 > "${BB_OUT}/bb.contigs.txt"
echo ">>> Borrelia contig list saved: ${BB_OUT}/bb.contigs.txt"

# Extract mapped reads only, then convert to FASTQ
echo ">>> Extracting Borrelia-mapped reads to FASTQ"
samtools view -b -F 4 "${BB_OUT}/bbref_vs_contigs.sorted.bam" \
  | samtools fasta -@ "${THREADS}" \
      -0 "${BB_OUT}/bb_mapped_reads.fasta" -
echo ">>> Borrelia FASTA saved: ${BB_OUT}/bb_mapped_reads.fastq"
echo ">>> Borrelia mapped read count: $(awk 'END{print NR/4}' ${BB_OUT}/bb_mapped_reads.fastq) reads"
echo ""
echo ">>> All reference mappings complete"
echo ">>> Output FASTQs:"
echo "    ${BB_OUT}/bb_mapped_reads.fastq"
echo "    ${RICK_OUT}/rick_mapped_reads.fastq"
echo "    ${IX_OUT}/ix_mapped_reads.fastq"