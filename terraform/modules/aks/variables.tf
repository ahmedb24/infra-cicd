variable "prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_aks_id" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "private_cluster_enabled" {
  type    = bool
  default = true
}

variable "api_server_authorized_ip_ranges" {
  type    = list(string)
  default = []
}

variable "aad_admin_group_object_ids" {
  type    = list(string)
  default = []
}

variable "dns_service_ip" {
  type    = string
  default = "10.0.0.10"
}

variable "service_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "docker_bridge_cidr" {
  type    = string
  default = "172.17.0.1/16"
}

variable "outbound_type" {
  type    = string
  default = "loadBalancer"
}

variable "system_node_vm_size" {
  type    = string
  default = "Standard_DS2_v2"
}

variable "system_node_count" {
  type    = number
  default = 1
}

variable "user_node_vm_size" {
  type    = string
  default = "Standard_DS3_v2"
}

variable "user_node_count" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
