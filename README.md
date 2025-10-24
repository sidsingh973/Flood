# Flood Project

This repository contains the analysis and data used for the accompanying manuscript. The main analysis is in the Jupyter notebook `GEV_Final_2.ipynb`, and supporting datasets are included under `FFA/` and `gev/`.

## Contents

- `GEV_Final_2.ipynb` — Main analysis notebook
- `FFA/` — Flood frequency analysis inputs/outputs
- `gev/` — Geospatial layers (rasters, shapefiles)

## Requirements

- Git LFS handles large rasters/geodata
- Either Conda (recommended) or Python 3.11+ with venv

Install Git LFS (macOS):

```bash
brew install git-lfs
git lfs install
```

## Quick Start

Clone and fetch LFS objects:

```bash
git clone https://github.com/sidsingh973/Flood.git
cd Flood
git lfs install
git lfs pull
```

### Option A: Conda (recommended)
```bash
conda env create -f environment.yml
conda activate flood
jupyter lab
```

### Option B: Python venv
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
jupyter lab
```

Open `GEV_Final_2.ipynb` or run the dummy to build figures:

```bash
make run-dummy
```

## Notes

- Large binary data (e.g., `.tif`, `.png`, shapefiles) are tracked with Git LFS as configured in `.gitattributes`.
- If you cloned without Git LFS, run `git lfs pull` to fetch binary objects after installing LFS.
- Paths in `GEV_Final_2.ipynb` are repo-relative (e.g., `FFA/...`, `gev/...`).

## Reproducibility checklist

- [x] Repo-relative data paths
- [x] Conda `environment.yml` and pip `requirements.txt`
- [x] Makefile targets for setup and execution
- [x] Dummy notebook `dummy_figs.ipynb` with generated figures in `figs/`


