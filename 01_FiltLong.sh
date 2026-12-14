export PATH=/programs/Filtlong-0.2.1/bin:$PATH

filtlong --min_length 9500 \
  /local/workdir/MGX2/seq_data/Isc_HMWExtraction_Bb_05_07_2026/basecalling/pass/fastq_File/ISC_HMWExtraction_Bb_05_07_2026.fastq \
  > /local/workdir/MGX2/results/Isc_HMWExtraction_05_07_2026/filtLong/ISC_HMW_filtered_9500bpMINIMUM.fastq

echo "There are " 
awk 'END{print NR/4, "reads"}' ISC_HMW_filtered_9500bpMINIMUM.fastq 
echo "in this sample."