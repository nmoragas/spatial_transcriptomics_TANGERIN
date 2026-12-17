#!/bin/bash
#SBATCH --job-name=bcl_convert
#SBATCH --output=logs/bcl_convert_%j.out
#SBATCH --error=logs/bcl_convert_%j.err
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --nodelist=compute-03

set -euo pipefail

# --- Paths (resolts amb readlink -f) ---
BCL_INPUT_DIR="/mnt/nas-0/typhon/data/tangerine/spatial/Visium-Exp24/241002_VH00587_432_AACFCWLHV"
OUTPUT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics/results/1_preprocessing/2_bcl_tofastq"
SAMPLE_SHEET="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics/data/SampleSheet.csv"
BCL_CONVERT_BIN="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics/programs/bcl_convert/usr/bin/bcl-convert"

echo "[$(date)] Iniciant bcl-convert"
echo "  BCL input:     ${BCL_INPUT_DIR}"
echo "  Output:        ${OUTPUT_DIR}"
echo "  Sample sheet:  ${SAMPLE_SHEET}"

# --- Comprovacions prèvies ---
if [[ ! -d "${BCL_INPUT_DIR}" ]]; then
    echo "ERROR: no existeix la carpeta de BCL: ${BCL_INPUT_DIR}"
    exit 1
fi

if [[ ! -f "${SAMPLE_SHEET}" ]]; then
    echo "ERROR: no existeix el SampleSheet: ${SAMPLE_SHEET}"
    exit 1
fi

# bcl-convert exigeix que el directori de sortida NO existeixi prèviament
if [[ -d "${OUTPUT_DIR}" ]]; then
    echo "ERROR: ${OUTPUT_DIR} ja existeix. bcl-convert requereix que el directori de sortida no existeixi."
    echo "Elimina'l manualment si vols tornar a córrer (rm -r ${OUTPUT_DIR}), o canvia el nom de sortida."
    exit 1
fi

if [[ ! -x "${BCL_CONVERT_BIN}" ]]; then
    echo "ERROR: no es troba l'executable de bcl-convert a ${BCL_CONVERT_BIN}"
    exit 1
fi

# --- Execució ---
"${BCL_CONVERT_BIN}" \
    --bcl-input-directory "${BCL_INPUT_DIR}" \
    --output-directory "${OUTPUT_DIR}" \
    --sample-sheet "${SAMPLE_SHEET}" \
    --bcl-num-conversion-threads 4 \
    --bcl-num-compression-threads 2 \
    --bcl-num-decompression-threads 2 \
    --bcl-num-parallel-tiles 4 \
    --strict-mode true

echo "[$(date)] bcl-convert completat."
echo "Fitxers FASTQ generats a: ${OUTPUT_DIR}"
ls -lh "${OUTPUT_DIR}"
