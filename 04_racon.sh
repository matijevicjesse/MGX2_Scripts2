#!/usr/bin/env bash
# 02_racon.sh
# Step 2: Polish MetaFlye assembly with Racon (3 rounds)

# ========================
# TOOL PATHS
# ========================
export PATH=/programs/racon-1.5.0/bin:$PATH
export PATH=/programs/minimap2-2.30:$PATH

# ========================
# PARAMETERS
# ========================
THREADS=12
ROUNDS=3
READS="/local/workdir/MGX2/seq_data/Isc_HMWExtraction_Bb_05_07_2026/basecalling/pass/fastq_File/ISC_HMWExtraction_Bb_05_07_2026.fastq"
OUTDIR="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/Metaflye_Polishing"

# Input: assembly from script 01
CURRENT_ASM="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/METAFLYE_OUT/Isc_HMWExtraction_05_07_2026_metaflye_assembly.fasta"
RACON_OUT="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/Metaflye_Polishing"

# ========================
# RUN
# ========================

echo ">>> Starting Racon polishing (${ROUNDS} rounds)"

for ROUND in $(seq 1 "${ROUNDS}"); do
  echo "===== RACON ROUND ${ROUND}/${ROUNDS} ====="

  PAF="${RACON_OUT}/round${ROUND}.paf"
  POLISHED="${RACON_OUT}/assembly.racon.round${ROUND}.fasta"

  echo "  Mapping reads to current assembly..."
  minimap2 -x map-ont \
           -t "${THREADS}" \
           "${CURRENT_ASM}" \
           "${READS}" > "${PAF}"

  echo "  Running Racon..."
  racon -t "${THREADS}" \
        "${READS}" \
        "${PAF}" \
        "${CURRENT_ASM}" > "${POLISHED}"

  [[ -s "${POLISHED}" ]] || { echo "ERROR: Racon round ${ROUND} produced no output"; exit 1; }

  CURRENT_ASM="${POLISHED}"
  echo "  Round ${ROUND} complete: ${POLISHED}"
done

# ========================
# SAVE FINAL POLISHED ASSEMBLY
# ========================
FINAL_ASM="${RACON_OUT}/polished_genome.racon.fasta"
cp "${CURRENT_ASM}" "${FINAL_ASM}"

echo ">>> Racon polishing complete"
echo ">>> Final polished assembly: ${FINAL_ASM}"
echo ">>> Contig stats:"
grep -c ">" "${FINAL_ASM}" | xargs echo "Total contigs:"
