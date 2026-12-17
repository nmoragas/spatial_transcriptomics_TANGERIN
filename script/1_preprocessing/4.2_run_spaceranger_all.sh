#!/bin/bash
#SBATCH --job-name=SR_all
#SBATCH --output=logs/4_spaceranger_%A_%a.out
#SBATCH --error=logs/4_spaceranger_%A_%a.err
#SBATCH --array=1-8%2
#SBATCH --cpus-per-task=16
#SBATCH --mem=128G
##SBATCH --nodelist=compute-03



set -euo pipefail



# ============================================================
# CONFIGURACIÓ — ajustar aquests valors
# ============================================================
PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
export PATH="${PROJECT_DIR}/programs/spaceranger-4.1.0:${PATH}"

FASTQS_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
CSV_AREAS="${PROJECT_DIR}/script/1_preprocessing/capture_areas.csv"
# Generaar amb: 
# module load apps/python/3.12.3
# python script/1_preprocessing/3.1_generate_capture_areas_csv.py --split-dir results/1_preprocessing/1_tiff_images/split_visium/ --out script/1_preprocessing/capture_areas.csv

OUTPUT_ROOT="${PROJECT_DIR}/results/1_preprocessing/4_spaceranger"

# Probe set confirmat empíricament: v1.0 (51.0% Reads Mapped Confidently to Probe Set,
TRANSCRIPTOME="${PROJECT_DIR}/references/refdata-gex-GRCh38-2020-A"
PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v1.0_GRCh38-2020-A.csv"

# false mentre es fan proves (estalvia espai/temps); true per a la versió definitiva
CREATE_BAM="false"



# ============================================================

mkdir -p logs "${OUTPUT_ROOT}"

# --- Llegeix la fila corresponent a aquesta tasca de l'array (+1 per saltar la capçalera) ---
LINE_NUM=$((SLURM_ARRAY_TASK_ID + 1))
ROW=$(sed -n "${LINE_NUM}p" "${CSV_AREAS}")

if [[ -z "${ROW}" ]]; then
    echo "ERROR: no s'ha trobat cap fila a la línia ${LINE_NUM} de ${CSV_AREAS}"
    exit 1
fi

IFS=',' read -r SAMPLE SLIDE AREA IMAGE <<< "${ROW}"

echo "[$(date)] Task ${SLURM_ARRAY_TASK_ID}: ${SAMPLE} (làmina ${SLIDE}, àrea ${AREA})"
echo "  Imatge: ${IMAGE}"

# --- Comprovacions prèvies ---
for f in "${IMAGE}" "${TRANSCRIPTOME}" "${PROBE_SET}"; do
    if [[ ! -e "${f}" ]]; then
        echo "ERROR: no existeix ${f}"
        exit 1
    fi
done

RUN_ID="${SAMPLE}"
RUN_OUTPUT_DIR="${OUTPUT_ROOT}/${RUN_ID}"

if [[ -d "${RUN_OUTPUT_DIR}" ]]; then
    echo "AVÍS: ${RUN_OUTPUT_DIR} ja existeix — saltant aquesta mostra (elimina-la manualment si vols reprocessar-la)"
    exit 0
fi

# --- Execució ---
spaceranger count \
    --id="${RUN_ID}" \
    --output-dir="${RUN_OUTPUT_DIR}" \
    --create-bam="${CREATE_BAM}" \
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

echo "[$(date)] ${SAMPLE} completat. Resultats a: ${RUN_OUTPUT_DIR}/outs/"
