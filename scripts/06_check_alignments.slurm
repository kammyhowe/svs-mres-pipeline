#!/bin/bash
#SBATCH --nodes=1
#SBATCH --job-name=check_alignments
#SBATCH --output=check_alignments_%j.out
#SBATCH --error=check_alignments_%j.err
#SBATCH --cpus-per-task=8
#SBATCH --mem=16G
#SBATCH --time=24:00:00
#SBATCH -p biosoc2

set -euo pipefail

# Usage:
#   sbatch 06_check_alignments.slurm /path/to/bam_dir
#
# For each *.bam in bam_dir, this script:
#   - runs samtools flagstat
#   - runs bedtools genomecov (bedgraph)
#   - computes average coverage with samtools depth

if [ "$#" -ne 1 ]; then
    echo "Usage: sbatch 06_check_alignments.slurm <bam_dir>" >&2
    exit 1
fi

BAM_DIR="$1"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_qc_coverage

for BAM in "${BAM_DIR}"/*.bam; do
    [ -e "$BAM" ] || continue

    SAMPLE_NAME=$(basename "${BAM}" .bam)
    echo "Processing ${SAMPLE_NAME}"

    samtools flagstat "${BAM}" > "${BAM_DIR}/${SAMPLE_NAME}_flagstat.txt"

    bedtools genomecov -ibam "${BAM}" -bg > "${BAM_DIR}/${SAMPLE_NAME}_coverage.bedgraph"

    samtools depth "${BAM}" | awk '{sum+=$3} END {if (NR>0) print "Average_coverage", sum/NR; else print "Average_coverage 0"}' \
        > "${BAM_DIR}/${SAMPLE_NAME}_average_coverage.txt"
done

echo "QC complete."