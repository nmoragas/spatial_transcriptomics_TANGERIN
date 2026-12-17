#!/usr/bin/env python
"""
generate_capture_areas_csv.py -- genera capture_areas.csv automaticament,
buscant els fitxers TIFF reals a la carpeta de split_capture_areas, en
lloc d'escriure les rutes a ma.

Us:
    python generate_capture_areas_csv.py --split-dir /ruta/als/tiffs --out capture_areas.csv
"""

import argparse
import glob
import os
import sys

# Mapa fix: sample -> (slide, area). Ajusta aqui si mai canvien els noms.
SAMPLE_MAP = {
    "V362_Area1": ("V13L17-362", "A1"),
    "V362_Area2": ("V13L17-362", "B1"),
    "V362_Area3": ("V13L17-362", "C1"),
    "V362_Area4": ("V13L17-362", "D1"),
    "V363_Area5": ("V13L17-363", "A1"),
    "V363_Area6": ("V13L17-363", "B1"),
    "V363_Area7": ("V13L17-363", "C1"),
    "V363_Area8": ("V13L17-363", "D1"),
}


def find_image(split_dir, slide, area):
    """Busca un fitxer que contingui tant el nom de la lamina com l'area,
    sigui quin sigui el prefix/sufix exacte que li vas posar."""
    patterns = [
        f"*{slide}*{area}*.tif",
        f"*{slide}*{area}*.tiff",
        f"*{slide}*_{area}.tif",
    ]
    for pattern in patterns:
        matches = glob.glob(os.path.join(split_dir, pattern))
        if matches:
            return os.path.abspath(matches[0])
    return None


def main():
    parser = argparse.ArgumentParser(description="Genera capture_areas.csv automaticament")
    parser.add_argument("--split-dir", required=True, help="Carpeta amb els TIFF ja retallats")
    parser.add_argument("--out", default="capture_areas.csv", help="Fitxer CSV de sortida")
    args = parser.parse_args()

    rows = []
    missing = []

    for sample, (slide, area) in SAMPLE_MAP.items():
        image_path = find_image(args.split_dir, slide, area)
        if image_path is None:
            missing.append((sample, slide, area))
        else:
            rows.append((sample, slide, area, image_path))

    with open(args.out, "w") as f:
        f.write("sample,slide,area,image_path\n")
        for sample, slide, area, image_path in rows:
            f.write(f"{sample},{slide},{area},{image_path}\n")

    print(f"Escrites {len(rows)} files a {args.out}")

    if missing:
        print(f"\nAVIS: no s'ha trobat cap fitxer per a {len(missing)} mostra(es):")
        for sample, slide, area in missing:
            print(f"  - {sample} (lamina {slide}, area {area})")
        print(f"\nRevisa manualment els noms reals dins de: {args.split_dir}")
        sys.exit(1)

    print("\nContingut generat:")
    with open(args.out) as f:
        print(f.read())


if __name__ == "__main__":
    main()
