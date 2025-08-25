#!/bin/bash
VM_NAME=$1
RESOURCE_GROUP="finserve-rg"

echo "Running updates on VM $VM_NAME..."
az vm run-command invoke \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --command-id RunShellScript \
  --scripts "sudo apt-get update && sudo apt-get upgrade -y"