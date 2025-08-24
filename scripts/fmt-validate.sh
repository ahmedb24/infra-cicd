#!/usr/bin/env bash
set -euo pipefail
pushd infra/envs/${1:-staging} >/dev/null
terraform fmt -recursive
terraform init -upgrade
terraform validate
popd >/dev/null