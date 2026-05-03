#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: bash bash_scripts/render_saved_iters.sh <model_path> <source_path> [extra render.py args...]"
  echo "Example:"
  echo "  bash bash_scripts/render_saved_iters.sh ./output/95d76fca-9 ../dataset/colmap_tandt_db/tandt/train/ --render_upsample_cap 2"
  exit 1
fi

MODEL_PATH="$1"
SOURCE_PATH="$2"
shift 2
EXTRA_ARGS=("$@")

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

POINT_CLOUD_DIR="$MODEL_PATH/point_cloud"
if [[ ! -d "$POINT_CLOUD_DIR" ]]; then
  echo "Point cloud directory not found: $POINT_CLOUD_DIR"
  exit 1
fi

mapfile -t ITER_DIRS < <(find "$POINT_CLOUD_DIR" -maxdepth 1 -mindepth 1 -type d -name 'iteration_*' | sort -V)

if [[ ${#ITER_DIRS[@]} -eq 0 ]]; then
  echo "No saved iterations found under: $POINT_CLOUD_DIR"
  exit 1
fi

cd "$REPO_DIR"

for iter_dir in "${ITER_DIRS[@]}"; do
  iter="${iter_dir##*_}"
  echo "==> Rendering iteration $iter"
  python render.py \
    -m "$MODEL_PATH" \
    -s "$SOURCE_PATH" \
    --iteration "$iter" \
    --skip_train \
    "${EXTRA_ARGS[@]}"
done

