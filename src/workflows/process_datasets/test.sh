#!/bin/bash

# Run this prior to executing this script:
# viash ns build --setup cachedbuild --parallel

# get the root of the directory
REPO_ROOT=$(git rev-parse --show-toplevel)

# ensure that the command below is run from the root of the repository
cd "$REPO_ROOT"

set -e

RAW_DIR="resources_test/task_spatial_trajectory_inference/raw"
OUTPUT_DIR="output/process_datasets_test"

if [ ! -d "$OUTPUT_DIR" ]; then
  mkdir -p "$OUTPUT_DIR"
fi

export NXF_VER=24.04.3

nextflow run . \
  -main-script target/nextflow/workflows/process_datasets/main.nf \
  -profile docker \
  -c common/nextflow_helpers/labels_ci.config \
  --id 03_biGRN_2biTr_enhanced_500_05i_seed42 \
  --input "$RAW_DIR/03_biGRN_2biTr_enhanced_500_05i_seed42.h5ad" \
  --output_dataset dataset.h5ad \
  --output_solution solution.h5ad \
  --publish_dir "$OUTPUT_DIR"
