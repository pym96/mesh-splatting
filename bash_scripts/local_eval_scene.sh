#!/bin/bash
set -euo pipefail

if [ "$#" -lt 3 ]; then
  echo "Usage: bash bash_scripts/local_eval_scene.sh <run_name> <scene_name> <source_path> [extra train args...]"
  echo "Example:"
  echo "  CUDA_VISIBLE_DEVICES=2 bash bash_scripts/local_eval_scene.sh bench_mesh train /data/public/wrt/vision/pjx/dataset/colmap_tandt_db/tandt/train"
  exit 1
fi

RUN_NAME="$1"
SCENE_NAME="$2"
SOURCE_PATH="$3"
shift 3

PYTHON_BIN="${PYTHON_BIN:-python}"
MODEL_ROOT="${MODEL_ROOT:-models}"
ITERATION="${ITERATION:-30000}"
MODEL_PATH="${MODEL_ROOT}/${RUN_NAME}/${SCENE_NAME}"

mkdir -p "$(dirname "$MODEL_PATH")"

echo "[mesh-local] scene=${SCENE_NAME}"
echo "[mesh-local] source=${SOURCE_PATH}"
echo "[mesh-local] model=${MODEL_PATH}"
echo "[mesh-local] cuda_visible_devices=${CUDA_VISIBLE_DEVICES:-unset}"

"${PYTHON_BIN}" train.py \
  -s "${SOURCE_PATH}" \
  -m "${MODEL_PATH}" \
  --quiet \
  --eval \
  "$@"

"${PYTHON_BIN}" render.py \
  --iteration "${ITERATION}" \
  -s "${SOURCE_PATH}" \
  -m "${MODEL_PATH}" \
  --skip_train \
  --quiet

"${PYTHON_BIN}" metrics.py -m "${MODEL_PATH}"
