#!/bin/bash
#SBATCH --job-name=sniffles
#SBATCH --output=sniffles_%j.out
#SBATCH --error=sniffles_%j.err
#SBATCH --time=72:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH -p biosoc2

set -euo pipefail

# Usage:
#   sbatch 07_sniffles2.slurm <input.bam> <output.vcf>

if [ "$#" -ne 2 ]; then
    echo "Usage: sbatch 07_sniffles2.slurm <input.bam> <output.vcf>" >&2
    exit 1
fi

BAM_FILE="$1"
VCF_OUT="$2"
OUT_DIR="$(dirname "${VCF_OUT}")"
mkdir -p "${OUT_DIR}"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_sniffles2

sniffles --input "${BAM_FILE}" \
         --vcf "${VCF_OUT}" \
         --threads "${SLURM_CPUS_PER_TASK:-8}"

echo "Sniffles output written to ${VCF_OUT}"