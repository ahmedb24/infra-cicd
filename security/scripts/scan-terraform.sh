#!/bin/bash
echo "🔎 Running Checkov Terraform scan..."
checkov -d ./terraform || { echo "❌ Terraform scan failed"; exit 1; }
