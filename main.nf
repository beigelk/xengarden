// Declare input channel
ch_script = Channel.of(file(params.scripts.ingest_xenium))

// Process definition
process ingest_xenium {
    input:
    path script_file  // This comes from the named channel

    output:
    path 'xenium_object.qs2'

    script:
    """
    Rscript ${script_file} \
        --input_dir ${params.input_dir} \
        --output_file xenium_object.qs2
    """
}

// Workflow block
workflow {
    ingest_xenium(ch_script)
}
