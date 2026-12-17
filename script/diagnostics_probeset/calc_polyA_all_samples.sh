#!/bin/bash
#SBATCH --job-name=polyA_qc
#SBATCH --output=logs/polyA_qc_%j.out
#SBATCH --error=logs/polyA_qc_%j.err
#SBATCH --cpus-per-task=16
#SBATCH --mem=16G
#SBATCH --time=02:00:00

set -euo pipefail

PROJECT_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
FASTQ_DIR="${PROJECT_DIR}/results/1_preprocessing/2_bcl_tofastq"
OUTPUT_CSV="${PROJECT_DIR}/results/1_preprocessing/polyA_qc_summary.csv"

mkdir -p logs "$(dirname "${OUTPUT_CSV}")"

SAMPLES=(
    "V362_Area1:S1"
    "V362_Area2:S2"
    "V362_Area3:S3"
    "V362_Area4:S4"
    "V363_Area5:S5"
    "V363_Area6:S6"
    "V363_Area7:S7"
    "V363_Area8:S8"
)
LANES=("L001" "L002")

# --- Funcio per processar un sol fitxer (sample,lane) i imprimir una linia CSV ---
process_one() {
    local sample="$1"
    local s_id="$2"
    local lane="$3"

    local fq="${FASTQ_DIR}/${sample}_${s_id}_${lane}_R2_001.fastq.gz"

    if [[ ! -f "${fq}" ]]; then
        echo "${sample},${lane},NA,NA,NA"
        return
    fi

    local total polya
    total=$(zcat "${fq}" | awk 'NR%4==2' | wc -l)
    polya=$(zcat "${fq}" | awk 'NR%4==2' | grep -cE "AAAAAAAA\$" || true)

    local pct
    pct=$(awk -v p="${polya}" -v t="${total}" 'BEGIN{printf "%.2f", (t>0)? (p/t*100) : 0}')

    echo "${sample},${lane},${total},${polya},${pct}"
}
export -f process_one
export FASTQ_DIR

echo "[$(date)] Calculant % poli-A per a totes les mostres (2 lanes cadascuna)..."
echo "sample,lane,total_reads,polya_reads,polya_pct" > "${OUTPUT_CSV}"

# --- Genera totes les combinacions sample x lane i processa en parallel ---
for entry in "${SAMPLES[@]}"; do
    sample="${entry%%:*}"
    s_id="${entry##*:}"
    for lane in "${LANES[@]}"; do
        echo "${sample} ${s_id} ${lane}"
    done
done | xargs -P 8 -n 3 bash -c 'process_one "$0" "$1" "$2"' >> "${OUTPUT_CSV}"

echo "[$(date)] Fet. Resultats a: ${OUTPUT_CSV}"
echo ""
cat "${OUTPUT_CSV}" | column -s, -t
