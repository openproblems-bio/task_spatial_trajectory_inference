# task_spatial_trajectory_inference 1.0.0

## BREAKING CHANGES

<!-- * Restructured `src` directory (PR #3). -->

## NEW FUNCTIONALITY

* Added `spaTrack` method (PR #4).
* Added `Spearman's correlation` metric (PR #5).
* Added `Moran's I` metric (PR #6).
* Added `kendall_tau` and `geodesic distance` metric (PR #8)
* Added `stlearn`method (PR #9).
* Added `true_pseudotime` and `random_pseudotime` control methods (PR #10).

## MAJOR CHANGES

* Updated `api` files and set the data processor (PR #1).
* Set up the `process_datasets` and `run_benchmark` workflows and scripts on the `test_dlpfc_151673_subset` dataset, and removed template components (PR #10).

## MINOR CHANGES

* Added package versions to the spearman config file. (PR #7)
* Added package versions to the moran's I config (PR #6).

## BUGFIXES

* Updated `file_prediction.yaml` in `api` (PR #3).
