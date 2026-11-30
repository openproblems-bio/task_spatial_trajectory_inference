#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

# viash's generated nextflow.config uses syntax that Nextflow >= 25.10's strict parser rejects
export NXF_SYNTAX_PARSER=${NXF_SYNTAX_PARSER:-v1}

echo "Running benchmark on test data"
echo "  Make sure to run 'scripts/project/build_all_docker_containers.sh'!"

# generate a unique id
RUN_ID="testrun_$(date +%Y-%m-%d_%H-%M-%S)"
publish_dir="temp/results/${RUN_ID}"
mkdir -p "$publish_dir"

# one entry per test dataset (download them with: scripts/sync_resources.sh)
DATASET_DIR="$REPO_ROOT/resources_test/task_spatial_trajectory_inference"
cat > "$publish_dir/params.yaml" << HERE
param_list:
  - id: test_dlpfc_151673_subset
    input_dataset: $DATASET_DIR/test_dlpfc_151673_subset/dataset.h5ad
    input_solution: $DATASET_DIR/test_dlpfc_151673_subset/solution.h5ad
  - id: test_scmultisim_03_topo_param_subset
    input_dataset: $DATASET_DIR/test_scmultisim_03_topo_param_subset/dataset.h5ad
    input_solution: $DATASET_DIR/test_scmultisim_03_topo_param_subset/solution.h5ad
HERE

nextflow run . \
  -main-script target/nextflow/workflows/run_benchmark/main.nf \
  -profile docker \
  -resume \
  -c common/nextflow_helpers/labels_ci.config \
  -params-file "$publish_dir/params.yaml" \
  --output_state state.yaml \
  --publish_dir "$publish_dir"
