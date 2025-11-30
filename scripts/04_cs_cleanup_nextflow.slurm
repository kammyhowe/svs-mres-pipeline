#!/bin/bash
#SBATCH --job-name=nextflow_clean_fastq
#SBATCH --output=nextflow_clean_fastq_%j.out
#SBATCH --error=nextflow_clean_fastq_%j.err
#SBATCH --time=72:00:00
#SBATCH --cpus-per-task=30
#SBATCH --mem=64G
#SBATCH --partition=biosoc2

set -euo pipefail

# Usage:
#   sbatch 04_cs_cleanup_nextflow.slurm /path/to/merged.fastq.gz /path/to/output_dir
#
# This wraps rki-mf1/clean with nano + dcs control.

if [ "$#" -ne 2 ]; then
    echo "Usage: sbatch 04_cs_cleanup_nextflow.slurm <input_fastq.gz> <output_dir>" >&2
    exit 1
fi

INPUT_FASTQ="$1"
OUTDIR="$2"
mkdir -p "${OUTDIR}"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_nextflow_cs_cleanup

nextflow run rki-mf1/clean -r v1.1.1 \
  --input_type nano \
  --input "${INPUT_FASTQ}" \
  --host eco \
  --control dcs \
  --output "${OUTDIR}" \
  -profile slurm,mamba --cores "${SLURM_CPUS_PER_TASK:-30}"