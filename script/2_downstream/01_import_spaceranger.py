#!/usr/bin/env python
"""
01_import_spaceranger.py -- importa les sortides de spaceranger count
a objectes AnnData, i els guarda com .h5ad per al seguent pas (QC/filtratge).

Les mostres i el pacient es llegeixen de l'Excel creat per 00_create_sample_excel.py
(columnes: sample, patient_id). Es processen nomes les files amb patient_id omplert.
"""

import scanpy as sc
import pandas as pd
import os

PROJECT_DIR = "/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
SPACERANGER_DIR = f"{PROJECT_DIR}/results/1_preprocessing/4_spaceranger"
OUTPUT_DIR = f"{PROJECT_DIR}/results/2_downstream/1_AnnData_raw"
EXCEL_PATH = f"{PROJECT_DIR}/data/sample_metadata.xlsx"

os.makedirs(OUTPUT_DIR, exist_ok=True)

# Llegim les mostres de l'Excel (en comptes de definir-les a ma)
meta = pd.read_excel(EXCEL_PATH, dtype=str)
meta = meta.dropna(subset=["sample"])
sense_pacient = meta[meta["patient_id"].isna() | (meta["patient_id"].str.strip() == "")]
if len(sense_pacient):
    print("Aviso: mostres sense patient_id (es salten):", list(sense_pacient["sample"]))
meta = meta.drop(sense_pacient.index)

SAMPLES = dict(zip(meta["sample"].str.strip(), meta["patient_id"].str.strip()))
print(f"Mostres a importar ({len(SAMPLES)}): {list(SAMPLES)}\n")

for sample, patient_id in SAMPLES.items():
    print(f"Important {sample} (pacient {patient_id})...")
    path = f"{SPACERANGER_DIR}/{sample}/outs"

    adata = sc.read_visium(path)
    adata.var_names_make_unique()

    # Metadada basica
    adata.obs["sample"] = sample
    adata.obs["patient_id"] = patient_id

    out_path = f"{OUTPUT_DIR}/{sample}.h5ad"
    adata.write(out_path)
    print(f"  {adata.shape[0]} spots x {adata.shape[1]} gens -> {out_path}")

print("\nFet.")
