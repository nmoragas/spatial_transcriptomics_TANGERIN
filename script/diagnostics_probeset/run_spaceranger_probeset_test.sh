#!/bin/bash
#SBATCH --job-name=spaceranger_probeset_test
#SBATCH --output=logs/probeset_test_%a_%A.out
#SBATCH --error=logs/probeset_test_%a_%A.err
#SBATCH --array=1-2
#SBATCH --cpus-per-task=16
#SBATCH --mem=128G
#SBATCH --time=12:00:00
#SBATCH --nodelist=compute-03

set -euo pipefail

PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
export PATH="${PROJECT_DIR}/programs/spaceranger-4.1.0:${PATH}"

FASTQS_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
SAMPLE="V362_Area1"
IMAGE="${PROJECT_DIR}/results/1_preprocessing/split_capture_areas/V13L17-362_A1.tif"   # AJUSTA la ruta real
SLIDE="V13L17-362"
AREA="A1"
TRANSCRIPTOME="${PROJECT_DIR}/references/refdata-gex-GRCh38-2020-A"
OUTPUT_ROOT="${PROJECT_DIR}/results/1_preprocessing/3_spaceranger_probeset_test"

mkdir -p logs "${OUTPUT_ROOT}"

# --- Task 1 = v1.0, Task 2 = v2.0 ---
if [[ "${SLURM_ARRAY_TASK_ID}" -eq 1 ]]; then
    PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v1.0_GRCh38-2020-A.csv"
    RUN_ID="test_${SAMPLE}_probeset_v1"
else
    PROBE_SET="${PROJECT_DIR}/references/Visium_Human_Transcriptome_Probe_Set_v2.0_GRCh38-2020-A.csv"
    RUN_ID="test_${SAMPLE}_probeset_v20"
fi

echo "[$(date)] Task ${SLURM_ARRAY_TASK_ID}: provant ${PROBE_SET}"

for f in "${IMAGE}" "${TRANSCRIPTOME}" "${PROBE_SET}"; do
    if [[ ! -e "${f}" ]]; then
        echo "ERROR: no existeix ${f}"
        exit 1
    fi
done

RUN_OUTPUT_DIR="${OUTPUT_ROOT}/${RUN_ID}"
if [[ -d "${RUN_OUTPUT_DIR}" ]]; then
    echo "ERROR: ${RUN_OUTPUT_DIR} ja existeix"
    exit 1
fi

spaceranger count \
    --id="${RUN_ID}" \
    --output-dir="${RUN_OUTPUT_DIR}" \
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

echo "[$(date)] Fet. Revisa: ${RUN_OUTPUT_DIR}/outs/web_summary.html"
