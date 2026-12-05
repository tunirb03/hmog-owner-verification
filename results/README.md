# Results

Copy the final run's output folder here (`results_final/` from Colab, or `results_v2/` from the VM),
leaving out the two large files listed in `.gitignore`. What each file holds:

| File | Contents |
|---|---|
| `results_table.csv`, `results_table.tex` | Test results, mean ± std over owners (Section 8) |
| `per_owner_test_metrics.csv` | AUC, EER, F1, FAR, FRR and confusion counts per owner and model |
| `level_the_field.csv` | MLP vs MLP (raw) vs LSTM comparison with sign tests (Section 8b) |
| `nn_size_and_cost.csv` | Tuning trials, chosen setting, parameters, seconds per owner (Section 8b) |
| `tuning_round3.csv` | Every tuning trial and its validation AUC (Section 5) |
| `run_log.csv` | Settings, run time, epochs and hardware per owner and model (Section 7) |
| `nn_histories.json` | Training and validation loss per epoch (Section 7) |
| `errors_by_posture.csv`, `errors_by_task.csv` | Error by sitting/walking and reading/writing/map (Section 10) |
| `per_owner_best_model.csv` | Hardest owners and possible reasons (Section 11) |
| `feature_group_importance.csv` | Grouped permutation importance (Section 12) |
| `figures/` | All paper figures |
