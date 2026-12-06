#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

# The process_dataset test input is one raw dataset, used unchanged:
# 03_biGRN_2biTr_enhanced_500_05i_seed42.h5ad (500 cells, scMultiSim).
RAW_DIR=resources_test/task_spatial_trajectory_inference/raw
RAW_ID=03_biGRN_2biTr_enhanced_500_05i_seed42

# The method and metric tests use the test_dlpfc_151673_subset dataset.
DATASET_ID=test_dlpfc_151673_subset
DATASET_DIR=resources_test/task_spatial_trajectory_inference/$DATASET_ID

# check that the raw test input processes
viash run src/data_processors/process_dataset/config.vsh.yaml -- \
  --input $RAW_DIR/$RAW_ID.h5ad \
  --output_dataset /tmp/$RAW_ID.dataset.h5ad \
  --output_solution /tmp/$RAW_ID.solution.h5ad

# run one method
viash run src/methods/spatrack/config.vsh.yaml -- \
  --input $DATASET_DIR/dataset.h5ad \
  --output $DATASET_DIR/prediction.h5ad

# run one metric
viash run src/metrics/spearman_corr/config.vsh.yaml -- \
  --input_prediction $DATASET_DIR/prediction.h5ad \
  --input_solution $DATASET_DIR/solution.h5ad \
  --output $DATASET_DIR/score.h5ad

# only run this if you have access to the openproblems-data bucket
aws s3 sync --profile op \
  "$RAW_DIR" s3://openproblems-data/resources_test/task_spatial_trajectory_inference/raw \
  --dryrun
aws s3 sync --profile op \
  "$DATASET_DIR" s3://openproblems-data/resources_test/task_spatial_trajectory_inference/$DATASET_ID \
  --dryrun
