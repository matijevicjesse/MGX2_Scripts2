#!/bin/bash

# --- Paths ---

SIF="/programs/bakta-1.9.3/bakta.sif" # Singularity container holding Bakta v1.9.3 (cluster install)

DB="/local/workdir/MGX2/Databases/bakta_db/bakta_db/db"  # Bakta full database, version 5.1 (must match Bakta 1.9.x)

INPUT="/local/workdir/MGX2/ncbi_datasets/BorelliaBurgdorferi/297_GCA_024733995.1_ASM2473399v1_genomic.fna"

OUTDIR="/local/workdir/MGX2/initial_test_data/QUIP_Bb_Assembly/Bakta/Assi_BC13/297_Reference_Annotations"

# --- Run Bakta ---

singularity run --bind /local/workdir "$SIF" \ #Runs Bakta in path using singularity (as deemed by server)
    --db "$DB" \ # database to annotate against, full database, less hypotheticals 
    --output "$OUTDIR" \ # output directory
    --prefix Reference_297 \ # name of each output directory
    --genus Borrelia \ # organism genus written into the output file headers
    --species burgdorferi \ # written into output file headers
    --threads 16 \ # CPUs
    --verbose \ # print progress onto command line at each step/checkpoint
    --force \ # overwrite the output folder if it already exists
    "$INPUT" # fasta, fna, etc