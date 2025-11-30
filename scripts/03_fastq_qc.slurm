#!/bin/bash
#SBATCH --nodes=1
#SBATCH --job-name=multi_fastq_analysis
#SBATCH --output=fastq_qc_%j.out
#SBATCH --error=fastq_qc_%j.err
#SBATCH --time=24:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=8
#SBATCH --partition=biosoc2

set -euo pipefail

# Usage:
#   sbatch 03_fastq_qc.slurm /path/to/sample_dir1 /path/to/sample_dir2 ...

if [ "$#" -lt 1 ]; then
    echo "Usage: sbatch 03_fastq_qc.slurm <fastq_dir1> [<fastq_dir2> ...]" >&2
    exit 1
fi

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_fastq_qc

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON_SCRIPT="${SCRIPT_DIR}/03_fastq_qc.py"

for DIR in "$@"; do
    echo "Processing directory: ${DIR}"
    fastq_files=("${DIR}"/*.fastq.gz)

    if [ ${#fastq_files[@]} -gt 0 ]; then
        python "${PYTHON_SCRIPT}" "${DIR}" "${fastq_files[@]}"
    else
        echo "No FASTQ files found in ${DIR}"
    fi
done