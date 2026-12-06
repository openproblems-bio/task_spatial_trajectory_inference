import anndata as ad

## VIASH START
par = {
  'input': 'resources_test/task_spatial_trajectory_inference/test_dlpfc_151673_subset/dataset.h5ad',
  'input_solution': 'resources_test/task_spatial_trajectory_inference/test_dlpfc_151673_subset/solution.h5ad',
  'output': 'output.h5ad'
}
meta = {
  'name': 'true_pseudotime'
}
## VIASH END

print('Reading input files', flush=True)
input_dataset = ad.read_h5ad(par['input'])
input_solution = ad.read_h5ad(par['input_solution'])

print('Copy ground-truth pseudotime', flush=True)
pseudotime = input_solution.obs['pseudotime_true'].reindex(input_dataset.obs_names)

print('Write output AnnData to file', flush=True)
output = ad.AnnData(
  uns={
    'dataset_id': input_dataset.uns['dataset_id'],
    'normalization_id': input_dataset.uns['normalization_id'],
    'method_id': meta['name']
  },
  obs={
    'pseudotime_inferred': pseudotime.astype(float).values
  }
)
output.obs_names = input_dataset.obs_names

output.write_h5ad(par['output'], compression='gzip')
