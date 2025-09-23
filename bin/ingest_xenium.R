#!/usr/bin/env Rscript

##############################################################################################################
# Script Name:        ingest_xenium.R
# Description:        Load Xenium data into R via Seurat to create a Seurat object.
#
# Usage:              Rscript ingest_xenium.R --input_dir <input_dir> --output_file <output_file.qs2>
#
# Example:            Rscript ingest_xenium.R \
#                       --input_dir xenium_path/ \
#                       --metadata_file metadata_file.tsv \
#                       --output_file results/xenium_object.qs2 \
#                       
# Requirements:       R packages: optparse, tidyverse, future, qs2, ggplot2, Seurat, arrow
# Inputs:             input_dir: Path to 10x Genomics Xenium output directory
#                     metadata_file: Path to a file of metadata to be added to the Seurat object
# Output:             output_file: R Seurat (v5) object saved as a qs2 file
#
# Notes:              This script is intended to be run inside a Docker container
#                     as part of a Nextflow workflow. It assumes all required R
#                     packages are pre-installed. See the project README or the
#                     Dockerfile for environment setup.
##############################################################################################################

# ─────────────────────────────────────────────────────────────────────────────
# Load libraries
# ─────────────────────────────────────────────────────────────────────────────
suppressPackageStartupMessages({
  library(optparse)
  library(tidyverse)
  library(future)
  library(qs2)
  library(ggplot2)
  library(Seurat)
  library(arrow)
})

# ─────────────────────────────────────────────────────────────────────────────
# Set options for future
# ─────────────────────────────────────────────────────────────────────────────
plan("multisession", workers = 10)
options(future.globals.maxSize = 10 * 1024^3)

# ─────────────────────────────────────────────────────────────────────────────
# Source utility functions
# ─────────────────────────────────────────────────────────────────────────────
source("bin/utils.R")

# ─────────────────────────────────────────────────────────────────────────────
# Get commandline arguments
# ─────────────────────────────────────────────────────────────────────────────
# Define command-line options
option_list = list(
  make_option(c("--input_dir"), type="character", help="Path to 10x Genomics Xenium output directory", metavar="dir"),
  make_option(c("--output_file"), type="character", help="R Seurat (v5) object saved as a qs2 file", metavar="file")
)

# Parse options
opt_parser = OptionParser(option_list=option_list)
opt = parse_args(opt_parser)

# Validate arguments
if (is.null(opt$input) || is.null(opt$output)) {
  print_help(opt_parser)
  stop("Both --input_dir and --output_file must be specified.\n", call.=FALSE)
}

# ─────────────────────────────────────────────────────────────────────────────
# Create output dir
# ─────────────────────────────────────────────────────────────────────────────
# Create output directory if it doesn't exist
if (!dir.exists(dirname(opt$output))) {
  dir.create(dirname(opt$output), recursive=TRUE)
}

# ─────────────────────────────────────────────────────────────────────────────
# Load and prepare data
# ─────────────────────────────────────────────────────────────────────────────
# Load the Xenium data
start_time = Sys.time()
log_message(sprintf("Starting LoadXenium: data.dir=%s", opt$input_dir))

xenium_obj = NULL
tryCatch({
  xenium_obj = LoadXenium(
    data.dir = opt$input_dir,
    fov = 'fov',
    segmentations = 'cell'
  )
  end_time = Sys.time()
  duration = difftime(end_time, start_time, units = "secs")
  
  log_message(sprintf("LoadXenium completed successfully in %.2f seconds", as.numeric(duration)), level = "INFO")
    
  if (!is.null(xenium_obj)) {
    # Replace this with the actual way to get cell count from xenium_obj
    if (!is.null(ncol(xenium_obj))) {
      n_cells = (ncol(xenium_obj))
      n_features = (nrow(xenium_obj))
      log_message(sprintf("Seurat object of Xenium data contains %d cells.", n_cells), level = "INFO")
      log_message(sprintf("Seurat object of Xenium data contains %d features (genes).", n_features), level = "INFO")
    }
  }
  
}, error = function(e) {
  log_message("Error during LoadXenium:", level = "ERROR")
  log_message(e$message, level = "ERROR")
  stop(e)
})

# ─────────────────────────────────────────────────────────────────────────────
# Save the Seurat object
# ─────────────────────────────────────────────────────────────────────────────
tryCatch({
  xenium_obj = qs_save(
    object = xenium_obj,
    file = opt$output_file
  )
  end_time = Sys.time()
  duration = difftime(end_time, start_time, units = "secs")
  
  log_message(sprintf("Xenium SeuratObject saved to file in %.2f seconds", as.numeric(duration)), level = "INFO")
  
}, error = function(e) {
  log_message("Error when saving Xenium SeuratObject:", level = "ERROR")
  log_message(e$message, level = "ERROR")
  stop(e)
})