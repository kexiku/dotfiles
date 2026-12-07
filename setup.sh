#!/bin/bash
set -euo pipefail

ROOT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
export ROOT_DIR

for lib in "${ROOT_DIR}"/lib/*.sh; do
  source "$lib"
done

prevent_root
check_package stow

run launcher.sh
