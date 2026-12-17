#!/bin/bash
#SBATCH --job-name=SR_FS
#SBATCH --output=logs/spaceranger_test_v2_%j.out
#SBATCH --error=logs/spaceranger_test_v2_%j.err
#SBATCH --cpus-per-task=16
#SBATCH --mem=128G



set -euo pipefail

# --- Paths ---
PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
export PATH="${PROJECT_DIR}/programs/spaceranger-4.1.0:${PATH}"

FASTQS_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
SAMPLE="V362_Area2"

# fitxer TIFF real generat pel split de capture areas
IMAGE="${PROJECT_DIR}/results/1_preprocessing/1_tiff_images/split_visium/V13L17-362-Lame1_Visium_Area_B1.tif"

TRANSCRIPTOME="${PROJECT_DIR}/references/refdata-gex-GRCh38-2020-A"
PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v1.0_GRCh38-2020-A.csv"
#PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v2.0_GRCh38-2020-A.csv"


OUTPUT_DIR="${PROJECT_DIR}/results/1_preprocessing/4_spaceranger"
#mkdir "${OUTPUT_DIR}"

CREATE_BAM="false"

SLIDE="V13L17-362"
AREA="A1"

RUN_ID="test_PS_v10_A1_V362_B1"

mkdir -p logs

echo "[$(date)] Comprovant inputs..."
for f in "${IMAGE}" "${TRANSCRIPTOME}" "${PROBE_SET}"; do
    if [[ ! -e "${f}" ]]; then
        echo "ERROR: no existeix ${f}"
        exit 1
    fi
done

if [[ -d "${RUN_ID}" ]]; then
    echo "ERROR: ja existeix una carpeta ${RUN_ID}/ — elimina-la o canvia --id abans de tornar a córrer"
    exit 1
fi

echo "[$(date)] Llançant spaceranger count (prova probe set v1)..."

spaceranger count \
    --id="${RUN_ID}" \
    --fastqs="${FASTQS_DIR}" \
    --sample="${SAMPLE}" \
    --image="${IMAGE}" \
    --slide="${SLIDE}" \
    --area="${AREA}" \
    --create-bam="${CREATE_BAM}" \
    --transcriptome="${TRANSCRIPTOME}" \
    --probe-set="${PROBE_SET}" \
    --reorient-images=true \
    --localcores=16 \
    --localmem=120 \
    --output-dir="${OUTPUT_DIR}/${RUN_ID}" 

echo "[$(date)] Fet."
echo "Revisa: ${RUN_ID}/outs/web_summary.html"
echo "Busca la metrica: 'Reads Mapped Confidently to Probe Set'"
