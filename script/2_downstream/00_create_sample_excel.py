#!/usr/bin/env python
"""
00_create_sample_excel.py -- crea l'Excel de mostres (columnes: sample, patient_id)
a partir del diccionari SAMPLES de sota. Edita'l per afegir/treure mostres.
"""
 
import os
import pandas as pd
 
PROJECT_DIR = "/mnt/nas-0/hydra/ubs/shared/users/Nuria/tangerine_spatial_transcriptomics"
EXCEL_PATH = f"{PROJECT_DIR}/data/sample_metadata.xlsx"
 
# sample : patient_id
SAMPLES = {
    "V363_Area7": "P807872-02",
    "V363_Area8": "P774681-B04",
}
 
os.makedirs(os.path.dirname(EXCEL_PATH), exist_ok=True)
 
df = pd.DataFrame({"sample": list(SAMPLES.keys()), "patient_id": list(SAMPLES.values())})
df.to_excel(EXCEL_PATH, index=False)
 
print(df.to_string(index=False))
print(f"\nExcel creat: {EXCEL_PATH}")
