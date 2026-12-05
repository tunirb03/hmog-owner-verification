# Can phone motion verify its owner?

CS171 (Fall 2026) group project, Team Sewing Machine: Ayush Mahajan, Archi Patel, Tunir Bhattacharya.

**Repository:** https://github.com/tunirb03/hmog-owner-verification

For each phone owner we train a model that looks at two seconds of accelerometer and gyroscope
data and decides: owner or stranger. We compare two dummy baselines, logistic regression, KNN,
a random forest, an MLP, an MLP on the raw window, and an LSTM on the same held-out test windows
of the H-MOG data set.

## What is in this folder

```
notebooks/sewingmachine.ipynb   Main notebook (Google Colab): data, exploration, features, all models, results
notebooks/hmog_vm.ipynb         The same final evaluation, cut down to run headless on a Vertex AI Workbench VM
scripts/download_data.sh        Downloads and unpacks the data set
requirements.txt                Python libraries (replace with the pinned file the run writes, see below)
results/                        Put the final run's output here (see results/README.md)
paper/                          LaTeX source of the paper; make_numbers.py fills its numbers from results/
```

## Data

H-MOG (Yang et al., SenSys 2014; Sitová et al., IEEE TIFS 2016): 100 volunteers, 24 sessions each
(2,398 session folders), reading, writing and map tasks while sitting or walking. We use only the
accelerometer and gyroscope files.

**The data is not included.** Its Terms of Use allow non-commercial research and education only and
forbid redistribution and any attempt to re-identify participants. Get it from the official page
(https://hmog-dataset.github.io/hmog, accept the terms, file `hmog_dataset.zip`), then:

```
bash scripts/download_data.sh hmog_dataset.zip     # or with no argument: team copy in our GCS bucket
```

This leaves a `public_dataset/` folder next to the notebooks.

## Run it end to end on Google Colab

1. Open `notebooks/sewingmachine.ipynb` in Colab. Set **Runtime → Change runtime type → T4 GPU**
   (it also runs on CPU, but the LSTM becomes slow).
2. Run the cells in order. The first cells sign in to Google Cloud and download and unzip the data
   from our bucket; without bucket access, upload `hmog_dataset.zip` from the official page instead.
3. The notebook is laid out in this order:

| Part | What it does |
|---|---|
| Setup and download | Sign-in, download, unzip, read the data description |
| Exploration | Session inventory, which files each task has, empty files, null check |
| Clean-up of event files | Deletes empty or unused touch/keypress files from the local copy (does not affect the motion data used by the models; safe to skip) |
| Session split | Labels each session with person, task, round, train/test |
| Feature extraction | 50 Hz alignment, 8 signals, 2 s windows with 1 s step, 48 statistics per window → `windows_features.parquet` |
| Checkpoint experiments | 100-way identification with KNN and logistic regression; first owner-vs-stranger model; SMOTE vs class weights |
| Network definitions | `OwnerMLP` and `OwnerLSTM` |
| **Final evaluation, Sections 1–12** | The numbers in the paper. Seeds, sampling, raw windows, tuning on round 3, final run on round 4, results table, Section 8b (MLP vs MLP (raw) vs LSTM), figures, error analysis, feature importance |

To reproduce only the paper's numbers, the exploration and checkpoint cells can be skipped; the final
evaluation needs the session split, the feature extraction and the network definitions.

All outputs go to `results_final/` (tables, per-owner metrics, predictions, training histories, figures).

## Run it on a Vertex AI Workbench VM

`notebooks/hmog_vm.ipynb` holds only what the final evaluation needs. With `public_dataset/` next to it:

```
pip install -r requirements.txt
nohup python3 -m papermill hmog_vm.ipynb runs/v2.ipynb -k python3 --log-output > runs/v2.log 2>&1 &
```

Results go to `results_v2/`. Copy them to a bucket with
`gsutil -m rsync -r -x ".*\.npy$" results_v2 gs://<bucket>/final_eval/results_v2`.

## Cloud storage (Google Cloud)

Project `sewingmachine-512700`, bucket `hmog_dataset`:
https://console.cloud.google.com/storage/browser/hmog_dataset?project=sewingmachine-512700

The bucket is private, because the H-MOG terms forbid sharing the raw data, so the link opens only for
accounts with access to the project. The files in `results/` here are the same as in the bucket.

| What | Where |
|---|---|
| Raw data set (not public) | `gs://hmog_dataset/hmog_dataset.zip` |
| Cached raw windows | `gs://hmog_dataset/derived/` |
| Final results (this paper) | `gs://hmog_dataset/final_eval/results_v2/` |
| Executed notebook | `gs://hmog_dataset/final_eval/notebooks/` |

## Reproducibility

- **Seeds:** 42 for Python, NumPy, PyTorch and every model; PyTorch's deterministic GPU mode is on.
- **Settings** are in one place (Section 1 of the final evaluation): number of owners, windows sampled, network training budget.
- **Environment:** Section 1 writes `requirements.txt` with the exact versions of the run. Copy that file over the one in this folder.
- **Split:** by recording round (rounds 1–2 train, round 3 validation, round 4 test), so no session appears in two splits; scalers and SMOTE are fit on training rows only.
- **Hardware and run time** are logged per model and owner in `results/run_log.csv`.

## Rebuilding the paper's numbers

```
python paper/make_numbers.py results/        # writes paper/generated/*.tex and copies figures (already done for the included results)
```

Then compile `paper/main.tex` with the IEEE conference template (for example on Overleaf).

## Contributions

All three authors contributed equally and are joint first authors of the paper.

| # | Contribution | Who |
|---|---|---|
| 1 | Proposed using two motion sensors (accelerometer and gyroscope) | Archi Patel |
| 2 | Refined the approach as the project developed | Tunir Bhattacharya |
| 3 | Implemented the classical models (logistic regression, KNN, random forest) | Archi Patel |
| 4 | Implemented the neural networks (MLP, MLP on raw windows, LSTM) | Tunir Bhattacharya |
| 5 | Set up Google Cloud storage, uploaded the data and created the checkpoints | Ayush Mahajan |
| 6 | Re-ran the checkpoints and cross-checked the results on the VM | Tunir Bhattacharya |
| 7 | Presentation and write-up | Ayush Mahajan |
| 8 | Final checks of the code | Tunir Bhattacharya |
| 9 | GitHub repository | Ayush Mahajan |
| 10 | Paper authoring | Ayush Mahajan |
| 11 | Proofreading of the repository and the paper | Archi Patel |

## Citation

- Q. Yang et al., "A multimodal data set for evaluating continuous authentication performance in smartphones," SenSys 2014, doi: 10.1145/2668332.2668366.
- Z. Sitová et al., "HMOG: New behavioral biometric features for continuous authentication of smartphone users," IEEE TIFS, vol. 11, no. 5, pp. 877–892, 2016, doi: 10.1109/TIFS.2015.2506542.

The College of William & Mary, which provides the H-MOG data set, is not responsible for our analysis or interpretation.
