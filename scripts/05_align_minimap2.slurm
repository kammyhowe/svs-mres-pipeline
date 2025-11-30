#!/bin/bash
#SBATCH --nodes=1
#SBATCH --job-name=minimap2_align
#SBATCH --output=minimap2_align_%j.out
#SBATCH --error=minimap2_align_%j.err
#SBATCH --time=72:00:00
#SBATCH --cpus-per-task=30
#SBATCH --mem=400G
#SBATCH -p biosoc2

set -euo pipefail

# Usage:
#   sbatch 05_align_minimap2.slurm <reference.fa> <reads.fastq.gz> <output.bam>

if [ "$#" -ne 3 ]; then
    echo "Usage: sbatch 05_align_minimap2.slurm <reference.fa> <reads.fastq.gz> <output.bam>" >&2
    exit 1
fi

REF="$1"
READS="$2"
OUT="$3"
OUT_PREFIX="${OUT%.bam}"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_align_minimap2

echo "Reference:   ${REF}"
echo "Reads:       ${READS}"
echo "Output BAM:  ${OUT}"

minimap2 -t "${SLURM_CPUS_PER_TASK:-30}" -ax map-ont "${REF}" "${READS}" | \
  samtools view -@ "${SLURM_CPUS_PER_TASK:-30}" -S -b | \
  samtools sort -@ "${SLURM_CPUS_PER_TASK:-30}" -o "${OUT}"

samtools index "${OUT}"
samtools flagstat "${OUT}" > "${OUT_PREFIX}_flagstat.txt"

echo "Done."