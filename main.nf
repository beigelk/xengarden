
// Set custom work directory
workDir = "${params.project_name}/work"

// // Declare input channel
// ch_ingest_xenium = Channel.of(file(params.scripts.ingest_xenium))
// ch_ingest_utils = Channel.of(file(params.scripts.utils))

// Construct full output dir based on project name
def project_out_dir = "${params.project_name}/${params.output_dir}"
def project_log_dir = "${params.project_name}/logs"

ch_scripts = Channel.of([file(params.scripts.ingest_xenium), file(params.scripts.utils)])

// Process definition
process ingest_xenium {
    publishDir "${project_out_dir}/ingest_xenium", mode: 'copy'

    input:
    tuple path(script_file), path(utils_file)

    output:
    path "${project_out_dir}/ingest_xenium/xenium_object.qs2"

    script:
    """
    Rscript ${script_file} \
        --input_dir ${params.input_dir} \
        --output_file ${project_out_dir}/ingest_xenium/xenium_object.qs2 \
        > ../../../logs/ingest_xenium.log 2>&1
    """
}

// Workflow block
workflow {
    new File("${project_log_dir}").mkdirs()
    ingest_xenium(ch_scripts)
}
