#!/bin/bash
#SBATCH --job-name=fasize_fafilter_ref
#SBATCH --output=fasize_fafilter_ref_%j.out
#SBATCH --error=fasize_fafilter_ref_%j.err
#SBATCH --time=24:00:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH -p biosoc2

set -euo pipefail

# Usage:
#   sbatch 02b_fasize_fafilter_ref.slurm /path/to/susScr11.fa

if [ "$#" -ne 1 ]; then
    echo "Usage: sbatch 02b_fasize_fafilter_ref.slurm <susScr11.fa>" >&2
    exit 1
fi

REF_FA="$1"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_ref_fasize_fafilter

# Step 1: scaffold sizes
faSize -detailed "${REF_FA}" > susScr11_scaffold_sizes.txt

# Step 2: filter scaffolds > 4 Mb
faFilter -minSize=4000000 "${REF_FA}" susScr11_fafilter_4Mb.fa

echo "Filtered reference written to susScr11_fafilter_4Mb.fa"