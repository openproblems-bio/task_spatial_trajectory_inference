#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

# generate a unique id
RUN_ID="run_$(date +%Y-%m-%d_%H-%M-%S)"
publish_dir="s3://openproblems-data/resources/task_spatial_trajectory_inference/results/${RUN_ID}"

datasets_s3="s3://openproblems-data/resources/task_spatial_trajectory_inference/datasets"

# write the parameters to file: one entry per dataset folder in $datasets_s3
# (each folder holds dataset.h5ad + solution.h5ad, no state.yaml needed)
cat > /tmp/params.yaml << HERE
param_list:
HERE
for id in $(aws s3 ls --profile op "$datasets_s3/" | awk '$1 == "PRE" {print $2}' | tr -d /); do
  cat >> /tmp/params.yaml << HERE
  - id: $id
    input_dataset: $datasets_s3/$id/dataset.h5ad
    input_solution: $datasets_s3/$id/solution.h5ad
HERE
done
cat >> /tmp/params.yaml << HERE
output_state: "state.yaml"
publish_dir: "$publish_dir"
HERE

tw launch https://github.com/openproblems-bio/task_spatial_trajectory_inference.git \
  --revision build/main \
  --pull-latest \
  --main-script target/nextflow/workflows/run_benchmark/main.nf \
  --workspace 53907369739130 \
  --compute-env 6TeIFgV5OY4pJCk8I0bfOh \
  --params-file /tmp/params.yaml \
  --config common/nextflow_helpers/labels_tw.config \
  --labels task_spatial_trajectory_inference,full