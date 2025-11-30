# svs-mres-pipeline 
### (for structural variant study)
*A reproducible pipeline for structural variant detection in pigs using Oxford Nanopore long-read sequencing*

This repository contains the full set of scripts used in my MRes project on detecting and characterising structural variants (SVs) in *Sus scrofa* using Oxford Nanopore long-read sequencing.  

The pipeline is organised as a series of Bash/SLURM scripts, each paired with its own **Conda environment YAML file**, ensuring full reproducibility even for beginners with no existing bioinformatics tools installed.

---

# 🛠️ Prerequisites

This workflow requires:

- A working **Linux environment**  
- A HPC scheduler (e.g., SLURM) if running on a cluster  
- **Miniconda** or **Anaconda** installed for environment management  

If you do not already have conda installed, you can install **Miniconda** using:

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
bash Miniconda3-latest-Linux-x86_64.sh
```
Restart your terminal and check conda is working:
```bash
conda --version
```
All scripts in this repository assume conda is installed in:
```bash
~/miniconda3
```
If your installation is elsewhere (e.g. ~/anaconda3 or a module on your cluster),
change this line inside each script:
```
source ~/miniconda3/etc/profile.d/conda.sh
```
Update it to match the correct path for your system.

___
# 📁 Repository structure

```
svs-mres-pipeline/
├─ README.md
├─ envs/                    # One Conda environment YAML per pipeline step
├─ scripts/                 # Clean, generic SLURM/Bash scripts
│   ├─ 01_download_reference.sh
│   ├─ 02_merge_fastq.slurm
│   ├─ 02b_fasize_fafilter_ref.slurm
│   ├─ 03_fastq_qc.py
│   ├─ 03_fastq_qc.slurm
│   ├─ 04_cs_cleanup_nextflow.slurm
│   ├─ 05_align_minimap2.slurm
│   ├─ 06_check_alignments.slurm
│   └─ 07_sniffles2.slurm
├─ data/example/            # Very small toy FASTQ/FASTA files
├─ results/example_output/  # Output from demo test
└─ tests/run_demo.sh        # Example pipeline run (for beginners)
```
___
# 🧬 Conda environments

Each major step uses its own environment to guarantee reproducibility.

You must create the environments once, before running any pipeline scripts.

Run these from the project root:

### 1. Reference download:
```bash
conda env create -f envs/ref_download.yaml
```
### 2. Reference filtering (faSize & faFilter)
```bash
conda env create -f envs/ref_fasize_fafilter.yaml
```
### 3. FASTQ merging
```bash
conda env create -f envs/merge_fastq.yaml
```
### 4. FASTQ QC (read lengths & histogram)
```bash
conda env create -f envs/fastq_qc.yaml
```
### 5. DNA CS cleanup (Nextflow)
```bash
conda env create -f envs/nextflow_cs_cleanup.yaml
```

### 6. Alignment (minimap2 + samtools)
```bash
conda env create -f envs/align_minimap2.yaml
```

### 7. Alignment QC (flagstat / coverage / depth)
```bash
conda env create -f envs/qc_coverage.yaml
```

### 8. Sniffles2 SV calling
```bash
conda env create -f envs/sniffles2.yaml
```

___
# 🟦 Activating an environment

Inside a script or interactively:
```bash
# Adjust path if your conda installation is not in ~/miniconda3
source ~/miniconda3/etc/profile.d/conda.sh
conda activate <env_name>
```
Replace <env_name> with the name defined in the YAML file (e.g. sv_align_minimap2).

___
# ▶️ Pipeline steps

Each script validates its input arguments and prints a helpful message if used incorrectly.


### 1️⃣ Download & convert the susScr11 reference genome
```bash
bash scripts/01_download_reference.sh reference/
```
Produces:
* reference/susScr11.2bit
* reference/susScr11.fa

### 2️⃣ Filter the reference (faSize + faFilter)
```bash
sbatch scripts/02b_fasize_fafilter_ref.slurm reference/susScr11.fa
```
Produces:
* susScr11_scaffold_sizes.txt 
* Scr11_fafilter_4Mb.fa ← used for alignment

### 3️⃣ Merge FASTQ files per sample
```bash
sbatch scripts/02_merge_fastq.slurm path/to/fastq_directory/
```
Produces:
* merged.fastq.gz

### 4️⃣ FASTQ QC (read lengths + histogram)
```bash
sbatch scripts/03_fastq_qc.slurm path/to/sample_dir/
```
Produces:
* read_length_histogram.png
* Printed summary of reads under 1 kb

### 5️⃣ DNA CS control cleanup (Nextflow)
```bash
sbatch scripts/04_cs_cleanup_nextflow.slurm merged.fastq.gz cleaned_output/
```
Produces:
* Clean FASTQ free of DNA CS control sequence
* Nextflow logs


### 6️⃣ Alignment with minimap2
```bash
sbatch scripts/05_align_minimap2.slurm \
    susScr11_fafilter_4Mb.fa \
    cleaned.fastq.gz \
    sample.bam
```
Produces:
* sample.bam (sorted)
* sample.bam.bai (index)
* sample_flagstat.txt

### 7️⃣ Alignment QC (flagstat, coverage, depth)
```bash
sbatch scripts/06_check_alignments.slurm bam_folder/
```
Produces:
* <sample>_flagstat.txt
* <sample>_coverage.bedgraph
* <sample>_average_coverage.txt

### 8️⃣ Sniffles2 SV calling
```bash
sbatch scripts/07_sniffles2.slurm sample.bam output/sample_sniffles.vcf
```
Produces:
* sample_sniffles.vcf

___
# 📄 Citation

If you use this pipeline, please cite:

Howe, K. (2025). MRes Structural Variant Analysis Pipeline. University of Kent.

___
# 🙋 Support

If you encounter an issue, open an Issue on GitHub or contact me directly.