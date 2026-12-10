variable "subscription_id" {
  description = "Azure subscription ID to deploy into"
  type        = string
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "centralindia"
}

variable "workload" {
  description = "Short workload name used in resource names"
  type        = string
  default     = "baseline"
}

variable "environment" {
  description = "Environment name (dev, test, prod)"
  type        = string
  default     = "dev"
}

variable "vnet_address_space" {
  description = "Address space of the spoke VNet"
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnet_prefixes" {
  description = "CIDR for each subnet"
  type        = map(string)
  default = {
    appgw             = "10.10.1.0/24"
    app_integration   = "10.10.2.0/24"
    private_endpoints = "10.10.3.0/24"
  }
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default = {
    project     = "azure-baseline-webapp"
    environment = "dev"
    managed_by  = "terraform"
  }
}

locals {
  name_suffix = "${var.workload}-${var.environment}" # e.g. baseline-dev
}

variable "app_service_sku" {
  description = "App Service plan SKU (P0v3 preferred; B1 if trial quota blocks Premium)"
  type        = string
  default     = "P0v3"
}
variable "enable_appgw" {
  description = "Deploy App Gateway WAF_v2 (costly: turn on to test, off to destroy)"
  type        = bool
  default     = false
}

variable "sql_admin_object_id" {
  description = "Entra object ID of the SQL admin (fixed, not whoever runs Terraform)"
  type        = string
}
