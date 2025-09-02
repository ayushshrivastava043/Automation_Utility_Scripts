#!/bin/bash
source /opt/conda/etc/profile.d/conda.sh  # Adjust the path to `conda.sh` as necessary
conda activate app
exec "$@"
