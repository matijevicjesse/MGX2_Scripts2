#!/usr/bin/env bash
# metagenome_pipeline.sh
# Pipeline for MinION Q20+ metagenome assembly, polishing (Racon), and Borrelia extraction

# ---- Tool paths
export PATH=/programs/racon-1.5.0/bin:$PATH
export PATH=/programs/minimap2-2.30:$PATH
export PATH=/programs/samtools/bin:$PATH

# ========================
# PARAMETERS
# ========================
THREADS=12
READS="/local/workdir/MGX2/sandbox/tick_test_data/tick_test_Safia/SRR23199465_1.fastq"
REFS="/local/workdir/MGX2/ncbi_datasets/BorelliaBurgdorferi/637000110.fna"
ROUNDS=3
OUTDIR="/local/workdir/MGX2/sandbox/tick_test_data/tick_test_Safia/script_test_02012026"

# ========================
# 1) Assemble metagenome
# ========================
echo ">>> Running MetaFlye"
FLYE_OUT="${OUTDIR}/metaflye_out"
mkdir -p "${FLYE_OUT}"

# Run Flye assembler - FIXED: removed backslashes
flye --nano-raw "${READS}" --meta -t "${THREADS}" -o "${FLYE_OUT}"

CURRENT_ASM="${FLYE_OUT}/assembly.fasta"
[[ -s "${CURRENT_ASM}" ]] || { echo "ERROR: Flye assembly missing: ${CURRENT_ASM}"; exit 1; }

# ========================
# 2) Polish assembly (Racon)
# ========================
echo ">>> Racon polishing (${ROUNDS} rounds)"
RACON_OUT="${OUTDIR}/racon_out"
mkdir -p "${RACON_OUT}"

for ROUND in $(seq 1 "${ROUNDS}"); do
  echo "===== RACON ROUND ${ROUND}/${ROUNDS} ====="
  
  PAF="${RACON_OUT}/round${ROUND}.paf"
  POLISHED="${RACON_OUT}/assembly.racon.round${ROUND}.fasta"
  
  # FIXED: removed backslashes
  minimap2 -x map-ont -t "${THREADS}" "${CURRENT_ASM}" "${READS}" > "${PAF}"
  
  racon -t "${THREADS}" "${READS}" "${PAF}" "${CURRENT_ASM}" > "${POLISHED}"
  
  CURRENT_ASM="${POLISHED}"
done

FINAL_ASM="${RACON_OUT}/polished_genome.racon.fasta"
cp "${CURRENT_ASM}" "${FINAL_ASM}"
echo ">>> Final polished assembly: ${FINAL_ASM}"

# ========================
# 3) Pull out pathogen of interest contigs
# ========================
echo ">>> Mapping Pathogen reference to contigs"
MAP_OUT="${OUTDIR}/borrelia_map"
mkdir -p "${MAP_OUT}"

# FIXED: removed backslashes and put on one line with pipe
minimap2 -a -x asm20 -t "${THREADS}" "${FINAL_ASM}" "${REFS}" | samtools view -b -o "${MAP_OUT}/bbref_vs_contigs.bam"

samtools sort -@ "${THREADS}" -o "${MAP_OUT}/bbref_vs_contigs.sorted.bam" "${MAP_OUT}/bbref_vs_contigs.bam"

samtools index "${MAP_OUT}/bbref_vs_contigs.sorted.bam"

echo ">>> Top contigs aligned to Borrelia (by mapped bases):"
samtools idxstats "${MAP_OUT}/bbref_vs_contigs.sorted.bam" | sort -k3,3nr | head

# ========================
# 4) Extract Pathogen reads and reassemble
# ========================
TOPN=5

samtools idxstats "${MAP_OUT}/bbref_vs_contigs.sorted.bam" | sort -k3,3nr | head -n "${TOPN}" | cut -f1 > "${MAP_OUT}/bb.contigs.txt"

echo ">>> Mapping reads to assembly to extract reads hitting Borrelia-like contigs"

minimap2 -a -x map-ont -t "${THREADS}" "${FINAL_ASM}" "${READS}" | samtools view -b -o "${MAP_OUT}/reads_vs_assembly.bam"

samtools sort -@ "${THREADS}" -o "${MAP_OUT}/reads_vs_assembly.sorted.bam" "${MAP_OUT}/reads_vs_assembly.bam"

samtools index "${MAP_OUT}/reads_vs_assembly.sorted.bam"

samtools view -b "${MAP_OUT}/reads_vs_assembly.sorted.bam" $(cat "${MAP_OUT}/bb.contigs.txt") | samtools fastq - > "${MAP_OUT}/reads.bb.fastq"

echo ">>> Extracted Borrelia-enriched reads:"
awk 'END{print "Reads:", NR/4}' "${MAP_OUT}/reads.bb.fastq"

echo ">>> Reassembling Borrelia-enriched reads with Flye"
flye --nano-raw "${MAP_OUT}/reads.bb.fastq" -o "${OUTDIR}/flye_bb_only" -t "${THREADS}"

echo ">>> DONE"