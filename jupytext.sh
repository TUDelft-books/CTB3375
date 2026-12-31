#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Only these Markdown files have generated notebook counterparts.
notebooks=(
  book/plasticity/incremental_analysis.ipynb
)

jupytext --update --to ipynb "${notebooks[@]}"