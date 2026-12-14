# HPC script style guide (MGX2)

How I want scripts written for me, especially on the BioHPC server (cbsuwol).
Based on my finalized scripts in `/local/workdir/MGX2/scripts/final_scripts`.

## Rules

- Keep them short and simple. Write only what the task needs: no extra features, frameworks, config systems or "just in case" options.
- Plain bash or a single Python file. No classes, no argparse unless I ask, no elaborate logging.
- Hardcode paths and settings at the top of the script as simple variables I can edit.
- Short comments explaining each step, written like a lab notebook, not documentation.
- For HPC jobs: a basic scheduler header (job name, time, memory, CPUs, output log), load modules, run the command. Nothing else.
- Don't add error-handling wrappers, retries, colored output, progress bars or functions for one-off steps.
- If something could be done in one line with an existing tool (seqkit, samtools, etc.), do that instead of writing code.
- Ask me before making a script longer than ~50 lines.

## What my finalized scripts look like

The good ones (`flye.sh`, `01_FiltLong.sh`, `03_metaflye.sh`, `bakta.sh`) follow one pattern:

1. Put the tool on PATH (BioHPC installs tools under `/programs`).
2. Variables for inputs, outputs, threads.
3. One command, or a short pipe.

Things that crept in and should be left out going forward:

- Banner/summary `echo` blocks and "pipeline finished at $(date)" lines (`02_host_depletion.sh`).
- `[[ -s file ]] || { echo ERROR; exit 1; }` checks (`04_racon.sh`, `MGX2PipelineWRacon4.sh`).
- Read counting with `grep`/`awk` when `seqkit stats` does it in one line.
- Several pipeline stages crammed into one script (`MGX2PipelineWRacon4.sh`): one step per numbered script instead.

## Template

```bash
#!/bin/bash
#SBATCH --job-name=metaflye
#SBATCH --time=24:00:00
#SBATCH --mem=64G
#SBATCH --cpus-per-task=12
#SBATCH --output=metaflye_%j.log

# tools
export PATH=/programs/minimap2-2.30:$PATH

# settings
THREADS=12
READS=/local/workdir/MGX2/seq_data/.../reads.fastq
OUT=/local/workdir/MGX2/results/.../METAFLYE_OUT

# assemble metagenome
flye --nano-raw $READS --meta -t $THREADS -o $OUT
```

Notes:
- If running directly on the workstation (not through `sbatch`), drop the `#SBATCH` lines.
- Comments go on their own line. A `# comment` after a `\` line continuation breaks the command.
