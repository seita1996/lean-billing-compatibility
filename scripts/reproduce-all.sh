#!/bin/sh
set -eu
cd "$(dirname "$0")"
for script in reproduce.sh reproduce-grandfathering.sh reproduce-compensation.sh \
    reproduce-usage-change.sh reproduce-contract-preservation.sh reproduce-addition.sh; do
  "./$script"
done
