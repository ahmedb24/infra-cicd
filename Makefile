.DEFAULT_GOAL := help
ENV ?= staging
help:
@echo "Targets: fmt, validate, plan, apply, destroy"
fmt:
./scripts/fmt-validate.sh $(ENV)
plan:
cd infra/envs/$(ENV) && terraform init -upgrade && \
terraform plan -var-file="terraform.tfvars"
apply:
cd infra/envs/$(ENV) && terraform init -upgrade && \
terraform apply -auto-approve -var-file="terraform.tfvars"
destroy:
cd infra/envs/$(ENV) && terraform destroy -var-file="terraform.tfvars"
