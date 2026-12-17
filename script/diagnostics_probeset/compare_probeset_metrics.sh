#!/bin/bash
# Compara metriques clau de totes les capture areas ja processades

SPACERANGER_DIR="/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics/results/1_preprocessing/4_spaceranger"

echo "sample,reads_mapped_confidently_to_probe_set,reads_mapped_to_probe_set,split_mapped_pct,fraction_reads_in_spots,estimated_spots"

for dir in "${SPACERANGER_DIR}"/*/outs; do
    sample=$(basename $(dirname "${dir}"))
    metrics="${dir}/metrics_summary.csv"
    if [[ -f "${metrics}" ]]; then
        # Ajusta els noms de columna exactes segons el CSV real (poden variar lleugerament)
        echo -n "${sample},"
        python3 -c "
import csv
with open('${metrics}') as f:
    reader = csv.DictReader(f)
    row = next(reader)
    keys = row.keys()
    for k in keys:
        if 'Probe Set' in k or 'probe' in k.lower():
            print(f'{k}: {row[k]}', end='  ')
    print()
"
    fi
done
