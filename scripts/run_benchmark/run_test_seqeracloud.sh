#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

resources_test_s3=s3://openproblems-data/resources_test/task_spatial_trajectory_inference
publish_dir_s3="s3://openproblems-nextflow/temp/results/$(date +%Y-%m-%d_%H-%M-%S)"

# write the parameters to file
cat > /tmp/params.yaml << HERE
param_list:
  - id: test_dlpfc_151673_subset
    input_dataset: $resources_test_s3/test_dlpfc_151673_subset/dataset.h5ad
    input_solution: $resources_test_s3/test_dlpfc_151673_subset/solution.h5ad
  - id: test_scmultisim_03_topo_param_subset
    input_dataset: $resources_test_s3/test_scmultisim_03_topo_param_subset/dataset.h5ad
    input_solution: $resources_test_s3/test_scmultisim_03_topo_param_subset/solution.h5ad
output_state: "state.yaml"
publish_dir: $publish_dir_s3
HERE

tw launch https://github.com/openproblems-bio/task_spatial_trajectory_inference.git \
  --revision build/main \
  --pull-latest \
  --main-script target/nextflow/workflows/run_benchmark/main.nf \
  --workspace 53907369739130 \
  --compute-env 6TeIFgV5OY4pJCk8I0bfOh \
  --params-file /tmp/params.yaml \
  --config common/nextflow_helpers/labels_tw.config \
  --labels task_spatial_trajectory_inference,test
