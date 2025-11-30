#!/usr/bin/env bash
set -euo pipefail

# 01_download_reference.sh
#
# Download susScr11 from UCSC as a .2bit file and convert to FASTA.
#
# Usage:
#   bash 01_download_reference.sh /path/to/output_dir
#
# This will create:
#   /path/to/output_dir/susScr11.2bit
#   /path/to/output_dir/susScr11.fa

if [ "$#" -ne 1 ]; then
    echo "Usage: bash 01_download_reference.sh <output_dir>" >&2
    exit 1
fi

OUTDIR="$1"
mkdir -p "${OUTDIR}"
cd "${OUTDIR}"

# Conda env
source ~/miniconda3/etc/profile.d/conda.sh
conda activate sv_ref_download

echo "Downloading susScr11.2bit from UCSC..."
wget -O susScr11.2bit \
  "https://hgdownload.soe.ucsc.edu/goldenPath/susScr11/bigZips/susScr11.2bit"

echo "Converting 2bit to FASTA..."
twoBitToFa susScr11.2bit susScr11.fa

echo "Done. Files in ${OUTDIR}:"
ls -lh susScr11.*