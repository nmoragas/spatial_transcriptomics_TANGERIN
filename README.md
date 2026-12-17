# TANGERIN — pipeline Visium FFPE (només codi)

Scripts per processar i analitzar **10x Visium FFPE, Direct Placement v1** (Run-24, slides `V13L17-362` i `V13L17-363`, 4 àrees cadascun). El repositori **no conté dades ni identificadors de pacient**. L'estructura reprodueix la del clúster Hydra; cada carpeta de dades té un `README.md` que diu què hi va i d'on baixar-ho.

```
.
├── script/
│   ├── 1_preprocessing/   # BCL -> FASTQ -> imatges -> Space Ranger (bash/SLURM)
│   ├── 2_downstream/      # AnnData, QC, clustering, Squidpy (Python)
│   └── diagnostics_probeset/
├── references/            # genoma GRCh38-2020-A (README amb la descàrrega)
├── programs/              # Space Ranger 4.1.0, bcl-convert 4.5.4, bftools
├── data/                  # SampleSheet, .ndpi, metadades
├── results/               # sortides (no es pugen)
└── logs/
```

## Configuració confirmada
- Probe set **v1.0** + `refdata-gex-GRCh38-2020-A` (no barrejar amb v2.1 / 2024-A)
- `bcl-convert` 4.5.4 (`index2` en Workflow A, sense `TrimUMI`); Space Ranger 4.1.0 amb `--reorient-images=true`
- Jobs de Space Ranger a `compute-03` (té AVX2; `compute-04` no)
- Anàlisi final només amb les àrees 7 i 8 (1–6 van fallar el QC per qualitat d'ARN)

## Ordre
1. `script/1_preprocessing/` de 0 a 4. 2. `script/2_downstream/` de 00 a 04 (canvi de mostra a la variable `SAMPLE`).


## Requeriments
- scanpy
- squidpy
- anndata
- pandas
- numpy
- matplotlib
- scikit-learn
- leidenalg
- igraph
- openpyxl
- shapely
- tifffile
- opencv-python


Entorn Python: `pip install -r requirements.txt`. Els notebooks no tenen sortides.
