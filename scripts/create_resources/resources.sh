#!/bin/bash

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

# Processes the raw common-format datasets (one <id>.h5ad per dataset in $raw_s3)
# into $datasets_s3/<id>/{dataset,solution}.h5ad.
raw_s3="s3://openproblems-data/resources/task_spatial_trajectory_inference/raw"
datasets_s3="s3://openproblems-data/resources/task_spatial_trajectory_inference/datasets"

cat > /tmp/params.yaml << 'HERE'
param_list:
HERE
for file in $(aws s3 ls --profile op "$raw_s3/" | awk '$4 ~ /\.h5ad$/ {print $4}'); do
  id="${file%.h5ad}"
  cat >> /tmp/params.yaml << HERE
  - id: $id
    input: $raw_s3/$file
    output_dataset: $id/dataset.h5ad
    output_solution: $id/solution.h5ad
HERE
done
cat >> /tmp/params.yaml << HERE
publish_dir: $datasets_s3/
HERE

tw launch https://github.com/openproblems-bio/task_spatial_trajectory_inference.git \
  --revision build/main \
  --pull-latest \
  --main-script target/nextflow/workflows/process_datasets/main.nf \
  --workspace 53907369739130 \
  --compute-env 6TeIFgV5OY4pJCk8I0bfOh \
  --params-file /tmp/params.yaml \
  --config common/nextflow_helpers/labels_tw.config \
  --labels task_spatial_trajectory_inference,process_datasets
