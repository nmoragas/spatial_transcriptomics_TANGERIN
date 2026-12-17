# references/ — genoma de referència (no es pugen al repositori)

Cal una sola referència:

| Fitxer | Versió | On baixar-lo |
|---|---|---|
| `refdata-gex-GRCh38-2020-A/` | GRCh38-2020-A (parella del probe set v1.0) | https://www.10xgenomics.com/support/software/space-ranger/downloads (secció *Human reference (GRCh38) – 2020-A*) |

```bash
cd references
wget <url del tar.gz de la pàgina anterior>
tar -xzf refdata-gex-GRCh38-2020-A.tar.gz     # crea fasta/ genes/ star/ ...
```

**Important:** no barrejar amb la 2024-A. El probe set v1.0 només és compatible amb la 2020-A.
