#!/bin/bash
#SBATCH --job-name=spaceranger_test_v21
#SBATCH --output=logs/spaceranger_test_v21_%j.out
#SBATCH --error=logs/spaceranger_test_v21_%j.err
#SBATCH --cpus-per-task=16
#SBATCH --mem=128G
#SBATCH --time=12:00:00

set -euo pipefail

# --- Paths ---
PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
export PATH="${PROJECT_DIR}/programs/spaceranger-4.1.0:${PATH}"

FASTQS_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
SAMPLE="V362_Area1"

# AJUSTA aquesta ruta al fitxer TIFF real generat pel split de capture areas
IMAGE="${PROJECT_DIR}/results/1_preprocessing/split_capture_areas/V13L17-362_A1.tif"

TRANSCRIPTOME="${PROJECT_DIR}/references/refdata-gex-GRCh38-2024-A"
PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v2.1.0_GRCh38-2024-A.csv"

SLIDE="V13L17-362"
AREA="A1"

RUN_ID="test_V362_Area1_probeset_v21"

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

echo "[$(date)] Llançant spaceranger count (prova probe set v2.1)..."

spaceranger count \
    --id="${RUN_ID}" \
    --create-bam=false \
    --fastqs="${FASTQS_DIR}" \
    --sample="${SAMPLE}" \
    --image="${IMAGE}" \
    --slide="${SLIDE}" \
    --area="${AREA}" \
    --transcriptome="${TRANSCRIPTOME}" \
    --probe-set="${PROBE_SET}" \
    --reorient-images=true \
    --localcores=16 \
    --localmem=120

echo "[$(date)] Fet."
echo "Revisa: ${RUN_ID}/outs/web_summary.html"
echo "Busca la metrica: 'Reads Mapped Confidently to Probe Set'"
