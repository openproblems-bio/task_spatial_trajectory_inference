#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

DATASET_DIR=resources_test/task_spatial_trajectory_inference
S3_DIR=s3://openproblems-data/resources_test/task_spatial_trajectory_inference
DATASET_IDS=(test_dlpfc_151673_subset test_scmultisim_03_topo_param_subset)

# dataset.h5ad/solution.h5ad for each test dataset are already on S3; start from those.
mkdir -p $DATASET_DIR
aws s3 sync --profile op "$S3_DIR" "$DATASET_DIR" --exclude "*" --include "*/dataset.h5ad" --include "*/solution.h5ad"

for id in "${DATASET_IDS[@]}"; do
  echo "== $id =="

  # run one method
  viash run src/methods/spatrack/config.vsh.yaml -- \
    --input $DATASET_DIR/$id/dataset.h5ad \
    --output $DATASET_DIR/$id/prediction.h5ad

  # run one metric
  viash run src/metrics/spearman_corr/config.vsh.yaml -- \
    --input_prediction $DATASET_DIR/$id/prediction.h5ad \
    --input_solution $DATASET_DIR/$id/solution.h5ad \
    --output $DATASET_DIR/$id/score.h5ad
done

# only run this if you have access to the openproblems-data bucket.
# Remove --dryrun to upload. Don't add --delete: it would remove files other people uploaded.
# Only dataset.h5ad, solution.h5ad and prediction.h5ad are uploaded; score stays local.
aws s3 sync --profile op \
  "$DATASET_DIR" "$S3_DIR" \
  --exclude "*" --include "*/dataset.h5ad" --include "*/solution.h5ad" --include "*/prediction.h5ad" \
  --dryrun
