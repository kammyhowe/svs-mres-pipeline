#!/bin/bash
#SBATCH --job-name=merge_fastq_files
#SBATCH --output=merge_fastq_files_%j.out
#SBATCH --error=merge_fastq_files_%j.err
#SBATCH --time=24:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=4
#SBATCH --partition=biosoc2

set -euo pipefail

# Usage:
#   sbatch 02_merge_fastq.slurm /path/to/fastq_dir
#
# This will create:
#   /path/to/fastq_dir/merged.fastq.gz

if [ "$#" -ne 1 ]; then
    echo "Usage: sbatch 02_merge_fastq.slurm <fastq_dir>" >&2
    exit 1
fi

FASTQ_DIR="$1"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_merge_fastq

OUTPUT_FILE="${FASTQ_DIR}/merged.fastq.gz"
FASTQ_FILES=(${FASTQ_DIR}/*.fastq.gz)

echo "Merging ${#FASTQ_FILES[@]} FASTQ files into ${OUTPUT_FILE}..."
cat "${FASTQ_FILES[@]}" | gzip > "${OUTPUT_FILE}"

echo "Done."