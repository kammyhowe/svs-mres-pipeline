# svs-mres-pipeline 
### (for structural variant study)
*A reproducible pipeline for structural variant detection in pigs using Oxford Nanopore long-read sequencing*

This repository is written for beginners in bioinformatics and contains the full set of scripts used in my MRes project on detecting and characterising structural variants (SVs) in *Sus scrofa* using Oxford Nanopore long-read sequencing.  

The pipeline is organised as a series of Bash/SLURM scripts, each paired with its own **Conda environment YAML file**, ensuring full reproducibility even for beginners with no existing bioinformatics tools installed.

---

# 🛠️ Prerequisites

This workflow requires:

- A working **Linux environment**  
- A HPC scheduler (e.g., SLURM) if running on a cluster  
- **Miniconda** or **Anaconda** installed for environment management  
- Access to the pig reference genome `susScr11.2bit` (downloaded on a machine with internet)


If your HPC already provides conda as a module (this is very common), load it using:
```bash
module load anaconda3    # or: module load miniconda3
```

Check that conda is available:
```bash
conda --version
```

If your HPC does not provide conda as a module, you will need to install your own Miniconda.
Because most HPC systems cannot download files directly, you must:

### 🔹 1. Download the Linux Miniconda installer on your local machine (Mac)
```bash
curl -O https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.s
```
### 🔹 2. Upload the installer to the HPC
```bash
scp Miniconda3-latest-Linux-x86_64.sh username@hpc-address:/home/username/
```
### 🔹 3. Install Miniconda on the HPC
```bash
bash Miniconda3-latest-Linux-x86_64.sh
```

After installation, restart your terminal and confirm:
```bash
conda --version
```

This pipeline assumes conda is installed in:
```bash
~/miniconda3
```

### If your installation differs (e.g. ~/anaconda3 or a module), update this line inside each script:
```bash
source ~/miniconda3/etc/profile.d/conda.sh
```
Replace with the correct path for your system.
___
# 📁 Repository structure

```
svs-mres-pipeline/
├─ README.md
├─ envs/
│   ├─ ref_download.yaml
│   ├─ ref_fasize_fafilter.yaml
│   ├─ merge_fastq.yaml
│   ├─ fastq_qc.yaml
│   ├─ nextflow_cs_cleanup.yaml
│   ├─ align_minimap2.yaml
│   ├─ qc_coverage.yaml
│   └─ sniffles2.yaml
├─ scripts/
│   ├─ 01_prepare_reference.sh          # run with bash
│   ├─ 02_merge_fastq.slurm             # run with sbatch
│   ├─ 02b_fasize_fafilter_ref.slurm    # run with sbatch
│   ├─ 03_fastq_qc.py
│   ├─ 03_fastq_qc.slurm                # run with sbatch
│   ├─ 04_cs_cleanup_nextflow.slurm     # run with sbatch
│   ├─ 05_align_minimap2.slurm          # run with sbatch
│   ├─ 06_check_alignments.slurm        # run with sbatch
│   ├─ 07_sniffles2.slurm               # run with sbatch
│   └─ launch_pipeline.sh               # run with bash
```
### 📌 Important:
Only SLURM job scripts (*.slurm) contain #SBATCH headers and are submitted with sbatch.
Scripts ending in .sh are not SLURM jobs and must be run using bash.
___

# 📥 Cloning this repository on the HPC

To use the pipeline on an HPC cluster, you must first clone the GitHub repository into your working directory. Most HPC systems do not provide GUI access, so you will use the terminal.

### 1. Log in to the HPC

Use SSH from your local machine:
```bash
ssh username@hpc-address
```
Replace username and hpc-address with your actual account details.

### 2. Ensure Git is available on the HPC
Check if Git is installed:
```bash
git --version
```
If Git is not available, your cluster may provide it as a module:
```bash
module load git
```
If neither works, contact your HPC admin — Git is usually available on all login nodes.

### 3. Clone the repository
Choose or create a working directory:
```bash
mkdir -p ~/projects
cd ~/projects
```

Clone the repo:
```bash
git clone https://github.com/kammyhowe/svs-mres-pipeline.git
```
You should now see the new folder:
```bash
cd svs-mres-pipeline
```

### 4. Updating the repository later
If you have already cloned it once and want to pull any updates:
```bash
git pull
```
If you edited files inside the repo and Git refuses to pull, you can reset or stash changes, but beginners should generally avoid editing inside the cloned repo unless they understand Git.

### 5. If the HPC blocks HTTPS cloning
Some secure clusters require SSH cloning instead.
If HTTPS fails, use:
```bash
git clone git@github.com:kammyhowe/svs-mres-pipeline.git
```
You will need an SSH key installed on the HPC and added to GitHub.

### 6. Recommended directory structure on HPC

To stay organised, users should structure their HPC workspace like:

```bash
~/projects/svs-mres-pipeline/      # cloned repository
~/projects/svs-mres-pipeline/data/ # input files (FASTQ, reference)
~/projects/svs-mres-pipeline/results/
~/projects/svs-mres-pipeline/logs/
```
___
# 🧬 Conda environments

Each major step uses its own environment to guarantee reproducibility.

Create each environment once from the project root:
```bash
conda env create -f envs/ref_download.yaml
conda env create -f envs/ref_fasize_fafilter.yaml
conda env create -f envs/merge_fastq.yaml
conda env create -f envs/fastq_qc.yaml
conda env create -f envs/nextflow_cs_cleanup.yaml
conda env create -f envs/align_minimap2.yaml
conda env create -f envs/qc_coverage.yaml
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


### 1️⃣ Prepare reference (twoBitToFa)

Download reference on your local machine.    
macOS or Linux users use curl:
```bash
curl -O https://hgdownload.soe.ucsc.edu/goldenPath/susScr11/bigZips/susScr11.2bit
```
Upload to HPC:
```bash
scp susScr11.2bit username@hpc-address:/path/to/reference/
```
Convert .2bit to .fa on the HPC:
```bash
bash scripts/01_prepare_reference.sh /path/to/reference/susScr11.2bit reference/
```
Produces:
* reference/susScr11.fa

#### 📌 Note: 01_prepare_reference.sh is a normal bash script. Do NOT run this with sbatch. 

### 2️⃣ Filter the reference (faSize + faFilter)
```bash
sbatch scripts/02b_fasize_fafilter_ref.slurm reference/susScr11.fa
```
Produces:
* susScr11_scaffold_sizes.txt 
* susScr11_fafilter_4Mb.fa ← used for alignment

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
* sample_flagstat.txt
* sample_coverage.bedgraph
* sample_average_coverage.txt

### 8️⃣ Sniffles2 SV calling
```bash
sbatch scripts/07_sniffles2.slurm sample.bam output/sample_sniffles.vcf
```
Produces:
* sample_sniffles.vcf

___
# 📡 Running the Pipeline Automatically (SLURM Launcher)
For users running on an HPC with the SLURM scheduler, this repository includes a dependency-aware pipeline launcher that automatically submits all jobs in the correct order.
This avoids running each step manually and ensures later steps only start once earlier steps have finished successfully.

The launcher script is:
```bash
scripts/launch_pipeline.sh
```
#### 📌 Note: This is a bash script that internally submits SLURM jobs. Do NOT run sbatch launch_pipeline.sh. Run it with bash.

It chains the following steps using SLURM job dependencies:

1. Prepare the reference (01_prepare_reference.sh)
2. Filter reference (faSize + faFilter)
3. Merge FASTQs 
4. FASTQ QC 
5. DNA CS cleanup (Nextflow)
6. Alignment with minimap2 
7. Alignment QC 
8. Sniffles2 SV calling

### 📝 1. Configure the launcher
Open the launcher script:
```bash
scripts/launch_pipeline.sh
```
At the top of the file you will see a CONFIG section like this:
```bash
# CONFIG: EDIT THIS PART

TWO_BIT="/path/to/reference/susScr11.2bit"
REF_DIR="/path/to/reference"
FASTQ_DIR="/path/to/fastq_directory"
CLEANED_DIR="/path/to/cleaned_fastq"
ALIGN_BAM_DIR="/path/to/alignment_output"
SNIFFLES_VCF_DIR="/path/to/sv_calls"
```
Edit these paths to match your directory structure on the HPC.

Notes:

* TWO_BIT must point to the uploaded susScr11.2bit file
* FASTQ_DIR should contain your raw .fastq.gz files
* CLEANED_DIR, ALIGN_BAM_DIR, and SNIFFLES_VCF_DIR will be created automatically if they do not already exist

You only need to configure this once per sample.

### ▶️ 2. Run the entire pipeline
Once the config paths are updated, run:
```bash
bash scripts/launch_pipeline.sh
```
This will submit all jobs to the SLURM queue and print the job IDs:

This prints SLURM job IDs and ensures:
* QC runs after merge
* Cleanup runs after merge
* Alignment runs after ref filtering + cleanup
* Sniffles and QC wait for alignment

### 📊 3. Monitoring the pipeline
You can check progress at any time:
```bash
squeue -u $USER
```
To cancel everything:
```bash
scancel -u $USER
```

### ❗ Important notes about SLURM dependencies
The launcher uses:
```bash
sbatch --dependency=afterok:<jobid>
```

Which means *only run if the previous step succeeded.*

* If a job fails, the dependent jobs will not run — this prevents corrupt or partial outputs.
* All resource requests (--cpus-per-task, --mem, etc.) are defined inside the individual pipeline scripts.
___
# 📄 Citation

If you use this pipeline, please cite:

Howe, K. (2025). *MRes Structural Variant Analysis Pipeline*. University of Kent.

___
# 🙋 Support

If you encounter an issue, open an Issue on GitHub or contact me directly.
