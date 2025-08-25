terraform {
  backend "azurerm" {
    resource_group_name  = env("TF_BACKEND_RG")
    storage_account_name = env("TF_BACKEND_STORAGE")
    container_name       = env("TF_BACKEND_CONTAINER")
    key                  = "production.terraform.tfstate"
  }
}
