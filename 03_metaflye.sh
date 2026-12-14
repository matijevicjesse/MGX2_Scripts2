
# 01_metaflye.sh
# Step 1: Metagenome assembly with MetaFlye

# ========================
# TOOL PATHS
# ========================
export PATH=/programs/minimap2-2.30:$PATH
export PATH=/programs/samtools/bin:$PATH

# ========================
# PARAMETERS
# ========================
THREADS=12
READS="/local/workdir/MGX2/seq_data/Isc_HMWExtraction_Bb_05_07_2026/basecalling/pass/fastq_File/ISC_HMWExtraction_Bb_05_07_2026.fastq"
METAFLYE_OUT="/local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/METAFLYE_OUT/"

# ========================
# RUN
# ========================


echo ">>> Running MetaFlye assembly"
flye --nano-raw "${READS}" \
     --meta \
     -t "${THREADS}" \
     -o "${METAFLYE_OUT}"

