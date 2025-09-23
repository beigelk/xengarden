# Nextflow pipeline for Xenium data analysis

## Building the Docker image
Bulding with `podman` since that is what our system has in place of Docker.
```bash
# podman build docker_files/R/Dockerfile
podman build -t xen-garden:0.0.1 -f docker_files/R/Dockerfile .
```

## Run the pipeline
```bash
nextflow run main.nf -c config/base.config -c config/project.config
```

## Notes
### `arrow` R package
R package `arrow` required for `Seurat::LoadXenium` per this error: 
```R
Error in FUN(X[[i]], ...) : 
  Xenium outputs were incomplete: missing transcripts. Xenium outputs no longer include `transcripts.csv.gz`. Instead, please install `arrow` to read transcripts.parquet
```

