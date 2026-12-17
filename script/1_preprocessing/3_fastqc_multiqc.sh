#!/bin/bash
#SBATCH --job-name=fastqc_qc
#SBATCH --output=logs/3_fastqc_%j.out
#SBATCH --error=logs/3_fastqc_%j.err
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G


set -euo pipefail

PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
FASTQ_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
OUTPUT_DIR="${PROJECT_DIR}/results/1_preprocessing/3_fastqc"

mkdir -p logs "${OUTPUT_DIR}"

module load apps/miniconda3/py3.12
source "$(conda info --base)/etc/profile.d/conda.sh"

# Reutilitza Tangerine si ja té fastqc/multiqc, si no crea un entorn dedicat
if conda run -n Tangerine which fastqc multiqc &>/dev/null; then
    conda activate Tangerine
else
    if ! conda env list | awk '{print $1}' | grep -qx "qc_tools"; then
        conda create -n qc_tools -c bioconda -c conda-forge fastqc multiqc -y
    fi
    conda activate qc_tools
fi

echo "[$(date)] Corrent FastQC sobre tots els FASTQ..."

# -P per córrer en paral·lel (xargs), aprofitant els 8 CPUs demanats
find "${FASTQ_DIR}" -name "*.fastq.gz" | xargs -P 8 -I{} fastqc -o "${OUTPUT_DIR}" {}

echo "[$(date)] Agregant resultats amb MultiQC..."
multiqc "${OUTPUT_DIR}" -o "${OUTPUT_DIR}"

echo "[$(date)] Fet. Revisa: ${OUTPUT_DIR}/multiqc_report.html"
