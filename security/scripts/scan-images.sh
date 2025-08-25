#!/bin/bash
IMAGE=$1
echo "Scanning Docker image $IMAGE..."
trivy image --exit-code 1 --severity HIGH,CRITICAL $IMAGE || { echo "Image scan failed!"; exit 1; }