#!/bin/bash
set -euo pipefail

# Ask for the two variables up front
read -rp "Enter your NSID: " INPUT_1
read -rp "Enter your project folder name (ie. /project/bennett/<name>): " INPUT_2

# Stop if either value is empty or contains characters that would break the sed commands
for v in "$INPUT_1" "$INPUT_2"; do
    if [[ -z "$v" || "$v" =~ [^A-Za-z0-9._-] ]]; then
        echo "Error: '$v' is empty or has invalid characters (use letters, numbers, . _ -)" >&2
        exit 1
    fi
done

# Make directories
mkdir -p "$HOME"/{downloads,nextflow_configs,scripts,local,scratch,tmp}

# Copy database from project storage
# (skipped if you already have it, so re-running setup.sh doesn't nest a second copy inside)
if [[ ! -d "$HOME"/databases ]]; then
    cp -R /project/bennett/databases "$HOME"/databases
fi

# Set up config and script files
cp "$HOME"/downloads/BennettAmpliseq/*.json "$HOME"/nextflow_configs/
cp "$HOME"/downloads/BennettAmpliseq/nextflow_job.sh "$HOME"/scripts/

cp "$HOME"/downloads/BennettAmpliseq/plato_v3.config "$HOME"/plato_v3.config

# Replace 'NSID' with your NSID in the cluster config
sed -i "s/NSID/${INPUT_1}/g" "$HOME"/plato_v3.config
grep runOptions "$HOME"/plato_v3.config    # check it worked

# Replace 'FOLDER' with your project folder (run folder and -work-dir) in the job script
sed -i "s|/project/bennett/FOLDER|/project/bennett/${INPUT_2}|g" "$HOME"/scripts/nextflow_job.sh
grep -E -- "^cd |-work-dir" "$HOME"/scripts/nextflow_job.sh    # check it worked
echo "Setup complete!"
