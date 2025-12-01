#!/usr/bin/env bash
set -euo pipefail

###############################################################################
# launch_pipeline.sh
#
# Submit the SV pipeline steps to SLURM with proper dependencies.
#
# This assumes the following scripts exist and are working:
#   scripts/01_prepare_reference.sh
#   scripts/02b_fasize_fafilter_ref.slurm
#   scripts/02_merge_fastq.slurm
#   scripts/03_fastq_qc.slurm
#   scripts/04_cs_cleanup_nextflow.slurm
#   scripts/05_align_minimap2.slurm
#   scripts/06_check_alignments.slurm
#   scripts/07_sniffles2.slurm
#
# Usage:
#   bash scripts/launch_pipeline.sh
#
# Edit the CONFIG section below to match your paths and filenames.
###############################################################################

#########################
# CONFIG: EDIT THIS PART
#########################

# Reference files / dirs on the HPC
TWO_BIT="/path/to/reference/susScr11.2bit"       # uploaded .2bit
REF_DIR="/path/to/reference"                     # directory to hold susScr11.fa
REF_FA="${REF_DIR}/susScr11.fa"                  # output of 01_prepare_reference.sh
FILTERED_REF_FA="${REF_DIR}/susScr11_fafilter_4Mb.fa"

# Raw FASTQ directory (per-sample merged input directory)
FASTQ_DIR="/path/to/fastq_directory"            # contains raw *.fastq.gz for one sample
MERGED_FASTQ="${FASTQ_DIR}/merged.fastq.gz"

# Output for CS-cleaned reads
CLEANED_DIR="/path/to/cleaned_fastq"
CLEANED_FASTQ="${CLEANED_DIR}/cleaned.fastq.gz" # adjust if your Nextflow script uses a different name

# Alignment output
ALIGN_BAM_DIR="/path/to/alignment_output"
ALIGN_BAM="${ALIGN_BAM_DIR}/sample.bam"

# Directory containing BAMs for QC
BAM_QC_DIR="${ALIGN_BAM_DIR}"                   # can reuse ALIGN_BAM_DIR if only one sample

# Sniffles2 output
SNIFFLES_VCF_DIR="/path/to/sv_calls"
SNIFFLES_VCF="${SNIFFLES_VCF_DIR}/sample_sniffles.vcf"

#########################
# END CONFIG
#########################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Using configuration:"
echo "  TWO_BIT        = ${TWO_BIT}"
echo "  REF_DIR        = ${REF_DIR}"
echo "  REF_FA         = ${REF_FA}"
echo "  FILTERED_REF   = ${FILTERED_REF_FA}"
echo "  FASTQ_DIR      = ${FASTQ_DIR}"
echo "  MERGED_FASTQ   = ${MERGED_FASTQ}"
echo "  CLEANED_DIR    = ${CLEANED_DIR}"
echo "  CLEANED_FASTQ  = ${CLEANED_FASTQ}"
echo "  ALIGN_BAM      = ${ALIGN_BAM}"
echo "  BAM_QC_DIR     = ${BAM_QC_DIR}"
echo "  SNIFFLES_VCF   = ${SNIFFLES_VCF}"
echo

###############################################################################
# STEP 0: Prepare reference (01_prepare_reference.sh) – local bash, no sbatch
###############################################################################
if [ ! -f "${REF_FA}" ]; then
    echo "Reference FASTA not found at ${REF_FA}."
    echo "Running 01_prepare_reference.sh to generate it..."
    bash "${SCRIPT_DIR}/01_prepare_reference.sh" "${TWO_BIT}" "${REF_DIR}"
else
    echo "Reference FASTA already exists at ${REF_FA}, skipping 01_prepare_reference.sh"
fi

###############################################################################
# STEP 1: Filter reference (02b_fasize_fafilter_ref.slurm)
###############################################################################
echo "Submitting 02b_fasize_fafilter_ref.slurm..."
jid_ref_filter=$(sbatch "${SCRIPT_DIR}/02b_fasize_fafilter_ref.slurm" "${REF_FA}" | awk '{print $4}')
echo "  Job ID (ref filter): ${jid_ref_filter}"

###############################################################################
# STEP 2: Merge FASTQs (02_merge_fastq.slurm)
###############################################################################
echo "Submitting 02_merge_fastq.slurm..."
jid_merge=$(sbatch "${SCRIPT_DIR}/02_merge_fastq.slurm" "${FASTQ_DIR}" | awk '{print $4}')
echo "  Job ID (merge fastq): ${jid_merge}"

###############################################################################
# STEP 3: FASTQ QC (03_fastq_qc.slurm) – depends on merge
###############################################################################
echo "Submitting 03_fastq_qc.slurm (after merge)..."
jid_qc_fastq=$(sbatch --dependency=afterok:${jid_merge} \
    "${SCRIPT_DIR}/03_fastq_qc.slurm" "${FASTQ_DIR}" | awk '{print $4}')
echo "  Job ID (fastq qc): ${jid_qc_fastq}"

###############################################################################
# STEP 4: DNA CS cleanup (04_cs_cleanup_nextflow.slurm) – depends on merge
###############################################################################
echo "Submitting 04_cs_cleanup_nextflow.slurm (after merge)..."
jid_clean=$(sbatch --dependency=afterok:${jid_merge} \
    "${SCRIPT_DIR}/04_cs_cleanup_nextflow.slurm" "${MERGED_FASTQ}" "${CLEANED_DIR}" | awk '{print $4}')
echo "  Job ID (cs cleanup): ${jid_clean}"

###############################################################################
# STEP 5: Alignment (05_align_minimap2.slurm)
# Depends on:
#   - filtered reference
#   - cleaned fastq
###############################################################################
echo "Submitting 05_align_minimap2.slurm (after ref_filter + cs_cleanup)..."
jid_align=$(sbatch --dependency=afterok:${jid_ref_filter}:${jid_clean} \
    "${SCRIPT_DIR}/05_align_minimap2.slurm" "${FILTERED_REF_FA}" "${CLEANED_FASTQ}" "${ALIGN_BAM}" | awk '{print $4}')
echo "  Job ID (alignment): ${jid_align}"

###############################################################################
# STEP 6: Alignment QC (06_check_alignments.slurm) – depends on alignment
###############################################################################
echo "Submitting 06_check_alignments.slurm (after alignment)..."
jid_qc_align=$(sbatch --dependency=afterok:${jid_align} \
    "${SCRIPT_DIR}/06_check_alignments.slurm" "${BAM_QC_DIR}" | awk '{print $4}')
echo "  Job ID (alignment qc): ${jid_qc_align}"

###############################################################################
# STEP 7: Sniffles2 (07_sniffles2.slurm) – depends on alignment
###############################################################################
echo "Submitting 07_sniffles2.slurm (after alignment)..."
mkdir -p "${SNIFFLES_VCF_DIR}"
jid_sniffles=$(sbatch --dependency=afterok:${jid_align} \
    "${SCRIPT_DIR}/07_sniffles2.slurm" "${ALIGN_BAM}" "${SNIFFLES_VCF}" | awk '{print $4}')
echo "  Job ID (sniffles2): ${jid_sniffles}"

###############################################################################
# Summary
###############################################################################
echo
echo "Submitted jobs with dependencies:"
echo "  Ref filter:   ${jid_ref_filter}"
echo "  Merge fastq:  ${jid_merge}"
echo "  Fastq QC:     ${jid_qc_fastq} (afterok:${jid_merge})"
echo "  CS cleanup:   ${jid_clean} (afterok:${jid_merge})"
echo "  Alignment:    ${jid_align} (afterok:${jid_ref_filter},${jid_clean})"
echo "  Align QC:     ${jid_qc_align} (afterok:${jid_align})"
echo "  Sniffles2:    ${jid_sniffles} (afterok:${jid_align})"

echo
echo "Pipeline submitted. Check job status with:"
echo "  squeue -u \$USER"