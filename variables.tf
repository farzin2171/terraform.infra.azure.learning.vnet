variable "environment" {
  description = "environment name"
  type        = string
  default     = "staging"
}

variable "allowed_locations" {
  description = "List of allowed locations for the resource group"
  type        = list(string)
  default     = ["East US", "West Europe", "Southeast Asia"]
}


variable "storage_account_name" {
  description = "Name of the storage account"
  type        = string
  default     = "storageaccountname"
}

variable "create_storage_account" {
  description = "Flag to determine whether to create the storage account"
  type        = bool
  default     = true
}