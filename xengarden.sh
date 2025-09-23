#!/bin/bash
export NXF_WORK="default_project/work"
export NXF_LOG_FILE="default_project/nextflow_logs/nextflow.log"
nextflow -log "default_project/nextflow_logs/nextflow.log" run main.nf -c config/base.config -c config/project.config