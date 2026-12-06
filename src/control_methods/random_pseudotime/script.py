import anndata as ad
import numpy as np

## VIASH START
par = {
  'input': 'resources_test/task_spatial_trajectory_inference/test_dlpfc_151673_subset/dataset.h5ad',
  'input_solution': 'resources_test/task_spatial_trajectory_inference/test_dlpfc_151673_subset/solution.h5ad',
  'output': 'output.h5ad',
  'seed': 1
}
meta = {
  'name': 'random_pseudotime'
}
## VIASH END

print('Reading input files', flush=True)
input_dataset = ad.read_h5ad(par['input'])

print('Generate random pseudotime', flush=True)
rng = np.random.default_rng(par['seed'])
pseudotime = rng.uniform(0, 1, size=input_dataset.n_obs)

print('Write output AnnData to file', flush=True)
output = ad.AnnData(
  uns={
    'dataset_id': input_dataset.uns['dataset_id'],
    'normalization_id': input_dataset.uns['normalization_id'],
    'method_id': meta['name']
  },
  obs={
    'pseudotime_inferred': pseudotime
  }
)
output.obs_names = input_dataset.obs_names

output.write_h5ad(par['output'], compression='gzip')
