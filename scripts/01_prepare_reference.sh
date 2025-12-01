#!/usr/bin/env bash
set -euo pipefail

# 01_prepare_reference.sh
#
# Convert a downloaded .2bit reference into FASTA.
#
# Usage:
#   bash 01_prepare_reference.sh /path/to/susScr11.2bit /path/to/output_dir
#
# NOTE: The .2bit file must be downloaded locally and transferred
#       to the HPC BEFORE running this script.

if [ "$#" -ne 2 ]; then
    echo "Usage: bash 01_prepare_reference.sh <susScr11.2bit> <output_dir>" >&2
    exit 1
fi

TWO_BIT="$1"
OUTDIR="$2"

source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_ref_download

mkdir -p "${OUTDIR}"
cd "${OUTDIR}"

echo "Converting ${TWO_BIT} to FASTA..."
twoBitToFa "${TWO_BIT}" susScr11.fa

echo "Done. Output written to ${OUTDIR}/susScr11.fa"