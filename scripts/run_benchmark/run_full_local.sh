#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

# NOTE: depending on the the datasets and components, you may need to launch this workflow
# on a different compute platform (e.g. a HPC, AWS Cloud, Azure Cloud, Google Cloud).
# please refer to the nextflow information for more details:
# https://www.nextflow.io/docs/latest/

set -e

echo "Running benchmark on all datasets in resources/task_spatial_trajectory_inference/datasets"
echo "  Make sure to run 'scripts/project/build_all_docker_containers.sh'!"

# generate a unique id
RUN_ID="run_$(date +%Y-%m-%d_%H-%M-%S)"
publish_dir="resources/results/${RUN_ID}"

datasets_dir="resources/task_spatial_trajectory_inference/datasets"

# write the parameters to file: one entry per dataset folder in $datasets_dir
# (each folder holds dataset.h5ad + solution.h5ad, no state.yaml needed)
cat > /tmp/params.yaml << HERE
param_list:
HERE
for dir in "$datasets_dir"/*/; do
  id=$(basename "$dir")
  cat >> /tmp/params.yaml << HERE
  - id: $id
    input_dataset: $REPO_ROOT/$datasets_dir/$id/dataset.h5ad
    input_solution: $REPO_ROOT/$datasets_dir/$id/solution.h5ad
HERE
done
cat >> /tmp/params.yaml << HERE
output_state: "state.yaml"
publish_dir: "$publish_dir"
HERE

# run the benchmark
nextflow run openproblems-bio/task_spatial_trajectory_inference \
  -r build/main \
  -main-script target/nextflow/workflows/run_benchmark/main.nf \
  -profile docker \
  -resume \
  -c common/nextflow_helpers/labels_ci.config \
  -params-file /tmp/params.yaml
