#!/bin/bash
#SBATCH --job-name=head_job  # Job name
#SBATCH --time=120:00:00  # Max time limit
#SBATCH --nodes=1  # Number of nodes
#SBATCH --ntasks=1  # Number of tasks
#SBATCH --cpus-per-task=4  # Number of CPU cores per task
#SBATCH --mem=16G  # Memory allocation


primer=""

echo "Chosen primer is: "$primer""


# Nextflow setup
module purge
module load StdEnv/2023 nextflow/26.04.4 apptainer
export NXF_SINGULARITY_CACHEDIR=/project/bennett/NXF_SINGULARITY_CACHEDIR

cd /project/bennett/FOLDER


#Run nextflow

nextflow run \
	"$HOME"/nf-core-ampliseq_3.0.0/main.nf \
	-profile singularity \
	-c "$HOME"/plato_v3.config \
	-params-file "$HOME"/nextflow_configs/nextflow_"$primer".json \
	-work-dir /project/bennett/FOLDER/work \
	-resume \
	--skip_tse \
	--skip_phyloseq \
	--skip_fastqc \
	--skip_multiqc
