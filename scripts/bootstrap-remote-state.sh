#!/usr/bin/env bash
set -euo pipefail

# Usage: ./scripts/bootstrap-remote-state.sh <rg> <location> <storage> <container>
RG_NAME=${1:-finserve-tfstate-rg}
LOCATION=${2:-westeurope}
STG_NAME=${3:-finservetfstate$RANDOM}
CONTAINER=${4:-tfstate}

az group create -n "$RG_NAME" -l "$LOCATION"
az storage account create -g "$RG_NAME" -n "$STG_NAME" \
--sku Standard_LRS --encryption-services blob

ACCOUNT_KEY=$(az storage account keys list -g "$RG_NAME" -n "$STG_NAME" \
--query "[0].value" -o tsv)

az storage container create --name "$CONTAINER" \
--account-name "$STG_NAME" --account-key "$ACCOUNT_KEY"

echo "Export these for local runs:" >&2
cat <<EOF
export TF_BACKEND_RG=$RG_NAME
export TF_BACKEND_STORAGE=$STG_NAME
export TF_BACKEND_CONTAINER=$CONTAINER
EOF